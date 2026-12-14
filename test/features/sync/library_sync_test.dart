import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/journey/application/journey_controller.dart';
import 'package:gujarat_safar/features/saved/application/saved_culture_controller.dart';
import 'package:gujarat_safar/features/sync/application/library_sync_controller.dart';
import 'package:gujarat_safar/features/sync/data/library_remote.dart';
import 'package:gujarat_safar/features/sync/domain/library_snapshot.dart';
import 'package:gujarat_safar/features/trips/application/trips_controller.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only.
class FakeRemote implements LibraryRemote {
  final Map<String, LibrarySnapshot> docs = <String, LibrarySnapshot>{};
  final StreamController<LibrarySnapshot?> changes =
      StreamController<LibrarySnapshot?>.broadcast();
  int pushes = 0;

  @override
  Future<LibrarySnapshot?> fetch(String uid) async => docs[uid];
  @override
  Future<void> push(String uid, LibrarySnapshot library) async {
    pushes++;
    docs[uid] = library;
  }

  @override
  Stream<LibrarySnapshot?> watch(String uid) => changes.stream;
  @override
  Future<void> delete(String uid) async => docs.remove(uid);
}

class RefusingRemote extends FakeRemote {
  bool refuse = false;
  @override
  Future<void> push(String uid, LibrarySnapshot library) async {
    if (refuse) throw StateError('permission-denied');
    return super.push(uid, library);
  }
}

class Uid extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? v) => state = v;
}

final uidProvider = NotifierProvider<Uid, String?>(Uid.new);

Future<ProviderContainer> makeContainer(
  FakeRemote remote, [
  Map<String, Object> prefs = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final SharedPreferences p = await SharedPreferences.getInstance();
  final ProviderContainer c = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(p),
      libraryRemoteProvider.overrideWithValue(remote),
      syncUserIdProvider.overrideWith((ref) => ref.watch(uidProvider)),
    ],
  );
  addTearDown(c.dispose);
  c.listen(librarySyncProvider, (_, _) {});
  return c;
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

String journey(List<Map<String, Object>> entries) => jsonEncode(entries);

void main() {
  group('LibrarySnapshot.merge', () {
    test('unites ids and keeps the newer copy of a record', () {
      final LibrarySnapshot a = LibrarySnapshot(<String, Object>{
        'saved_culture_ids': <String>['c1', 'c2'],
        'journey_log_v1': journey(<Map<String, Object>>[
          <String, Object>{'kind': 'culture', 'id': 'c1', 'at': 100},
        ]),
      });
      final LibrarySnapshot b = LibrarySnapshot(<String, Object>{
        'saved_culture_ids': <String>['c2', 'c3'],
        'saved_video_ids': <String>['v1'],
        'journey_log_v1': journey(<Map<String, Object>>[
          <String, Object>{'kind': 'culture', 'id': 'c1', 'at': 300},
          <String, Object>{'kind': 'artisan', 'id': 'a1', 'at': 200},
        ]),
      });
      final LibrarySnapshot m = LibrarySnapshot.merge(a, b);
      expect(m.values['saved_culture_ids'], <String>['c1', 'c2', 'c3']);
      expect(m.values['saved_video_ids'], <String>['v1']);
      final List<Object?> j =
          jsonDecode(m.values['journey_log_v1']! as String) as List<Object?>;
      expect(j.length, 2);
      expect((j.first! as Map<String, Object?>)['at'], 300); // newest first
    });

    test('fromMap drops unknown and malformed fields', () {
      final LibrarySnapshot s = LibrarySnapshot.fromMap(<String, Object?>{
        'saved_culture_ids': <Object?>['c1', 7],
        'journey_log_v1': 42,
        'evil': 'x',
      });
      expect(s.values.keys, <String>['saved_culture_ids']);
      expect(s.values['saved_culture_ids'], <String>['c1']);
    });
  });

  group('LibrarySyncController', () {
    test('signed out: nothing is sent', () async {
      final FakeRemote remote = FakeRemote();
      final ProviderContainer c = await makeContainer(remote);
      await c.read(savedCultureIdsProvider.notifier).toggle('c1');
      await Future<void>.delayed(LibrarySyncController.pushDelay * 1.5);
      expect(remote.pushes, 0);
      expect(c.read(librarySyncProvider).phase, SyncPhase.off);
    });

    test('first sign-in merges the guest library with the backup', () async {
      final FakeRemote remote = FakeRemote()
        ..docs['u1'] = const LibrarySnapshot(<String, Object>{
          'saved_culture_ids': <String>['from-cloud'],
        });
      final ProviderContainer c = await makeContainer(remote, <String, Object>{
        'saved_culture_ids': <String>['from-phone'],
      });
      c.read(uidProvider.notifier).set('u1');
      await settle();
      expect(c.read(savedCultureIdsProvider), <String>{
        'from-phone',
        'from-cloud',
      });
      expect(remote.docs['u1']!.values['saved_culture_ids'], <String>[
        'from-phone',
        'from-cloud',
      ]);
      expect(c.read(librarySyncProvider).phase, SyncPhase.synced);
    });

    test('a new phone restores the backup', () async {
      final FakeRemote remote = FakeRemote()
        ..docs['u1'] = LibrarySnapshot(<String, Object>{
          'journey_log_v1': journey(<Map<String, Object>>[
            <String, Object>{'kind': 'culture', 'id': 'c9', 'at': 5},
          ]),
        });
      final ProviderContainer c = await makeContainer(remote);
      c.read(uidProvider.notifier).set('u1');
      await settle();
      final List<JourneyEntry> j = c.read(journeyProvider);
      expect(j.single.id, 'c9');
    });

    test('changes are backed up after a short pause', () async {
      final FakeRemote remote = FakeRemote();
      final ProviderContainer c = await makeContainer(remote);
      c.read(uidProvider.notifier).set('u1');
      await settle();
      final int before = remote.pushes;
      await c.read(savedCultureIdsProvider.notifier).toggle('c1');
      await c.read(savedCultureIdsProvider.notifier).toggle('c2');
      await Future<void>.delayed(LibrarySyncController.pushDelay * 1.5);
      expect(remote.pushes, before + 1); // two changes, one write
      expect(
        remote.docs['u1']!.values['saved_culture_ids'],
        unorderedEquals(<String>['c1', 'c2']),
      );
    });

    test('a single change of any kind is backed up', () async {
      final FakeRemote remote = FakeRemote();
      final ProviderContainer c = await makeContainer(remote);
      c.read(uidProvider.notifier).set('u1');
      await settle();

      // One trip, nothing else: must reach the backup.
      await c.read(tripsProvider.notifier).create('Only trip');
      await Future<void>.delayed(LibrarySyncController.pushDelay * 1.5);
      expect(
        remote.docs['u1']?.values['trips_v1'] as String?,
        contains('Only trip'),
      );

      // Then one saved item on its own.
      await c.read(savedCultureIdsProvider.notifier).toggle('c9');
      await Future<void>.delayed(LibrarySyncController.pushDelay * 1.5);
      expect(remote.docs['u1']!.values['saved_culture_ids'], <String>['c9']);
    });

    test(
      'after clearing the phone, signing in brings everything back',
      () async {
        final FakeRemote remote = FakeRemote();
        final ProviderContainer c = await makeContainer(remote);
        c.read(uidProvider.notifier).set('u1');
        await settle();
        await c.read(tripsProvider.notifier).create('Kept trip');
        await Future<void>.delayed(LibrarySyncController.pushDelay * 1.5);

        // "Clear storage": a fresh phone, same account.
        final ProviderContainer fresh = await makeContainer(remote);
        fresh.read(uidProvider.notifier).set('u1');
        await settle();
        expect(fresh.read(tripsProvider).single.title, 'Kept trip');
      },
    );

    test('a refused backup says so and stays marked unsent', () async {
      final RefusingRemote remote = RefusingRemote();
      final ProviderContainer c = await makeContainer(remote);
      c.read(uidProvider.notifier).set('u1');
      await settle();
      remote.refuse = true;
      await c.read(tripsProvider.notifier).create('Unsent');
      await Future<void>.delayed(LibrarySyncController.pushDelay * 1.5);
      expect(c.read(librarySyncProvider).phase, SyncPhase.failed);
      final SharedPreferences prefs = c.read(sharedPreferencesProvider);
      expect(prefs.getBool(LibrarySyncController.dirtyKey), isTrue);
    });

    test('a removal on another phone is applied here', () async {
      final FakeRemote remote = FakeRemote()
        ..docs['u1'] = const LibrarySnapshot(<String, Object>{
          'saved_culture_ids': <String>['c1', 'c2'],
        });
      final ProviderContainer c = await makeContainer(remote);
      c.read(uidProvider.notifier).set('u1');
      await settle();
      remote.changes.add(
        const LibrarySnapshot(<String, Object>{
          'saved_culture_ids': <String>['c2'],
        }),
      );
      await settle();
      expect(c.read(savedCultureIdsProvider), <String>{'c2'});
    });

    test('signing out keeps the library on the phone', () async {
      final FakeRemote remote = FakeRemote()
        ..docs['u1'] = const LibrarySnapshot(<String, Object>{
          'saved_culture_ids': <String>['c1'],
        });
      final ProviderContainer c = await makeContainer(remote);
      c.read(uidProvider.notifier).set('u1');
      await settle();
      c.read(uidProvider.notifier).set(null);
      await settle();
      expect(c.read(savedCultureIdsProvider), <String>{'c1'});
      expect(c.read(librarySyncProvider).phase, SyncPhase.off);
    });
  });
}
