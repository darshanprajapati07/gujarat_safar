import '../../profile/domain/user_profile.dart';
import '../../profile/application/user_profile_providers.dart';

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../auth/application/auth_controller.dart';
import '../../journey/application/journey_controller.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../journey/application/want_to_go_controller.dart';
import '../../journey/application/yatra_diary_controller.dart';
import '../../saved/application/saved_artisan_controller.dart';
import '../../saved/application/saved_culture_controller.dart';
import '../../saved/application/saved_product_controller.dart';
import '../../saved/application/saved_snapshots_controller.dart';
import '../../saved/application/saved_story_controller.dart';
import '../../saved/application/saved_video_controller.dart';
import '../../music/application/music_library.dart';
import '../../trips/application/trip_kit_controller.dart';
import '../../trips/application/trips_controller.dart';
import '../data/library_remote.dart';
import '../domain/library_snapshot.dart';
import '../../suggestions/application/suggestions_providers.dart';

/// The signed-in user's id, or null. Null whenever Firebase is unavailable
/// (tests, or a failed start), so nothing touches the network then.
final syncUserIdProvider = Provider<String?>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) return null;
  return ref.watch(currentUserProvider)?.uid;
});

final libraryRemoteProvider = Provider<LibraryRemote>(
  (ref) => FirestoreLibraryRemote(ref.watch(firestoreProvider)),
);

enum SyncPhase { off, syncing, synced, failed }

enum AccountDeleteResult { deleted, needsRecentLogin, failed }

@immutable
class SyncStatus {
  const SyncStatus(this.phase, [this.at]);
  final SyncPhase phase;

  /// When the library was last backed up or restored.
  final DateTime? at;
}

final librarySyncProvider = NotifierProvider<LibrarySyncController, SyncStatus>(
  LibrarySyncController.new,
);

/// Backs up the library of a signed-in user and restores it on their other
/// phones.
///
/// - First sign-in on a phone: the phone's library and the backup are
///   merged, so nothing collected as a guest or elsewhere is lost.
/// - After that, every change is pushed (after a short pause), and changes
///   from other phones are applied unless this phone has unsent changes.
/// - Signing out keeps the library on the phone; the next sign-in merges.
class LibrarySyncController extends Notifier<SyncStatus> {
  static const String linkedUidKey = 'sync_linked_uid';
  static const String dirtyKey = 'sync_dirty';
  static const Duration pushDelay = Duration(seconds: 2);

  Timer? _pushTimer;
  StreamSubscription<LibrarySnapshot?>? _remoteSub;
  String? _uid;
  String? _lastFingerprint;
  bool _applying = false;

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  static final List<ProviderListenable<Object?>> _libraryProviders =
      <ProviderListenable<Object?>>[
        savedCultureIdsProvider,
        savedArtisanIdsProvider,
        savedProductIdsProvider,
        savedStoryIdsProvider,
        savedVideoIdsProvider,
        savedSnapshotsProvider,
        journeyProvider,
        visitedPlacesProvider,
        wantToGoProvider,
        yatraDiaryProvider,
        tripsProvider,
        tripKitsProvider,
        musicLibraryProvider,
      ];

  @override
  SyncStatus build() {
    ref.onDispose(_stop);
    for (final ProviderListenable<Object?> p in _libraryProviders) {
      ref.listen<Object?>(p, (Object? _, Object? _) => _onLocalChange());
    }
    ref.listen<String?>(
      syncUserIdProvider,
      (String? _, String? uid) => _onUser(uid),
      fireImmediately: true,
    );
    return const SyncStatus(SyncPhase.off);
  }

  void _stop() {
    _pushTimer?.cancel();
    _remoteSub?.cancel();
    _pushTimer = null;
    _remoteSub = null;
  }

  Future<void> _onUser(String? uid) async {
    if (uid == _uid) return;
    _stop();
    _uid = uid;
    if (uid == null) {
      // Signed out: keep the library here; the next sign-in merges.
      await _prefs.remove(linkedUidKey);
      await _prefs.remove(dirtyKey);
      state = const SyncStatus(SyncPhase.off);
      return;
    }
    await _link(uid);
  }

  Future<void> _link(String uid) async {
    state = const SyncStatus(SyncPhase.syncing);
    final LibraryRemote remote = ref.read(libraryRemoteProvider);
    try {
      final LibrarySnapshot? backup = await remote.fetch(uid);
      if (_uid != uid) return;
      final LibrarySnapshot local = LibrarySnapshot.read(_prefs);
      final bool firstTimeHere = _prefs.getString(linkedUidKey) != uid;
      final bool dirty = _prefs.getBool(dirtyKey) ?? false;

      if (backup == null) {
        await _push(uid, local);
      } else if (firstTimeHere) {
        final LibrarySnapshot merged = LibrarySnapshot.merge(local, backup);
        await _apply(merged);
        if (merged.fingerprint != backup.fingerprint) await _push(uid, merged);
      } else if (dirty) {
        await _push(uid, local);
      } else {
        await _apply(backup);
      }
      await _prefs.setString(linkedUidKey, uid);
      if (state.phase != SyncPhase.failed) {
        await _prefs.setBool(dirtyKey, false);
        _lastFingerprint = LibrarySnapshot.read(_prefs).fingerprint;
        state = SyncStatus(SyncPhase.synced, DateTime.now());
      }

      _remoteSub = remote
          .watch(uid)
          .listen(
            _onRemote,
            onError: (Object e) => debugPrint('Library sync watch: $e'),
          );
    } catch (e) {
      debugPrint('Library sync failed: $e');
      if (_uid == uid) state = const SyncStatus(SyncPhase.failed);
    }
  }

  Future<void> _onRemote(LibrarySnapshot? backup) async {
    if (backup == null || _uid == null) return;
    if (_prefs.getBool(dirtyKey) ?? false) return; // ours wins; push pending
    if (backup.fingerprint == _lastFingerprint) return;
    await _apply(backup);
    _lastFingerprint = backup.fingerprint;
    state = SyncStatus(SyncPhase.synced, DateTime.now());
  }

  void _onLocalChange() {
    if (_applying || _uid == null) return;
    // Each feature updates its state first and writes to storage right
    // after, so look at storage once that write has happened. Reading it
    // here would see the old library and miss the change.
    scheduleMicrotask(_checkLocal);
  }

  void _checkLocal() {
    if (_applying || _uid == null) return;
    if (LibrarySnapshot.read(_prefs).fingerprint == _lastFingerprint) return;
    _prefs.setBool(dirtyKey, true);
    _pushTimer?.cancel();
    _pushTimer = Timer(pushDelay, () {
      final String? uid = _uid;
      if (uid == null) return;
      final LibrarySnapshot now = LibrarySnapshot.read(_prefs);
      if (now.fingerprint != _lastFingerprint) _push(uid, now);
    });
  }

  Future<void> _push(String uid, LibrarySnapshot library) async {
    _lastFingerprint = library.fingerprint;
    // Marked sent first; a failure reported later turns this back.
    await _prefs.setBool(dirtyKey, false);
    state = SyncStatus(SyncPhase.synced, DateTime.now());
    try {
      // Offline, Firestore keeps the write and completes it later; don't
      // wait for the server.
      unawaited(
        ref.read(libraryRemoteProvider).push(uid, library).catchError((
          Object e,
        ) {
          // Refused or failed: keep the change marked as unsent so the
          // next start sends it, and say so instead of "backed up".
          debugPrint('Library backup failed: $e');
          _prefs.setBool(dirtyKey, true);
          if (_lastFingerprint == library.fingerprint) {
            _lastFingerprint = null;
          }
          if (_uid == uid) state = const SyncStatus(SyncPhase.failed);
        }),
      );
    } catch (e) {
      debugPrint('Library backup failed: $e');
      await _prefs.setBool(dirtyKey, true);
      state = const SyncStatus(SyncPhase.failed);
    }
  }

  /// Writes [library] to the device and reloads every library provider.
  Future<void> _apply(LibrarySnapshot library) async {
    _applying = true;
    try {
      await library.write(_prefs);
      ref
        ..invalidate(savedCultureIdsProvider)
        ..invalidate(savedArtisanIdsProvider)
        ..invalidate(savedProductIdsProvider)
        ..invalidate(savedStoryIdsProvider)
        ..invalidate(savedVideoIdsProvider)
        ..invalidate(savedSnapshotsProvider)
        ..invalidate(journeyProvider)
        ..invalidate(visitedPlacesProvider)
        ..invalidate(wantToGoProvider)
        ..invalidate(yatraDiaryProvider)
        ..invalidate(tripsProvider)
        ..invalidate(tripKitsProvider)
        ..invalidate(musicLibraryProvider);
      // Let the providers rebuild before listening for local changes again.
      for (final ProviderListenable<Object?> p in _libraryProviders) {
        ref.read(p);
      }
    } finally {
      _applying = false;
    }
  }

  /// Retries after a failure (for example no network at sign-in).
  Future<void> retry() async {
    final String? uid = _uid;
    if (uid != null) await _link(uid);
  }

  /// Deletes the backup and then the account. The library stays on this
  /// phone. Firebase asks for a recent sign-in before deleting an account;
  /// in that case the backup is restored and nothing is lost.
  /// How recent a sign-in Firebase accepts for deleting an account.
  static const Duration recentSignIn = Duration(minutes: 4);

  Future<AccountDeleteResult> deleteAccount() async {
    final User? user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) return AccountDeleteResult.failed;
    final String uid = user.uid;
    final LibraryRemote remote = ref.read(libraryRemoteProvider);
    // Firebase only deletes an account signed into recently. Check first, so
    // nothing is removed from the account when the delete would be refused.
    final DateTime? lastSignIn = user.metadata.lastSignInTime;
    if (lastSignIn != null &&
        DateTime.now().difference(lastSignIn) > recentSignIn) {
      return AccountDeleteResult.needsRecentLogin;
    }
    final UserProfile? profile = ref.read(userProfileProvider).value;
    Future<void> restoreProfile() async {
      if (profile == null) return;
      try {
        await ref.read(profileRepositoryProvider)?.create(uid, profile);
      } catch (e) {
        debugPrint('Profile not restored: $e');
      }
    }

    _stop();
    try {
      await remote.delete(uid);
      // The sign-up profile holds personal details: it must go too.
      await ref.read(profileRepositoryProvider)?.delete(uid);
      // Suggestions carry the user's id: remove them too. Best effort, so a
      // failure here never blocks deleting the account.
      try {
        await ref.read(suggestionsRepositoryProvider)?.deleteAllMine(uid);
      } catch (e) {
        debugPrint('Deleting suggestions failed: $e');
      }
      await user.delete();
      await _prefs.remove(linkedUidKey);
      await _prefs.remove(dirtyKey);
      return AccountDeleteResult.deleted;
    } on FirebaseAuthException catch (e) {
      debugPrint('Account delete: ${e.code}');
      await _link(uid); // put the backup back
      await restoreProfile();
      return e.code == 'requires-recent-login'
          ? AccountDeleteResult.needsRecentLogin
          : AccountDeleteResult.failed;
    } catch (e) {
      debugPrint('Account delete failed: $e');
      await _link(uid);
      await restoreProfile();
      return AccountDeleteResult.failed;
    }
  }
}
