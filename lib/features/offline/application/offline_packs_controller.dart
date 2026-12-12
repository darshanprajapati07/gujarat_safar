import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../core/utils/gs_image_cache.dart';
import '../../../models/region.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../regions/application/region_providers.dart';
import '../data/pack_downloader.dart';
import '../domain/offline_pack.dart';

/// Null when Firebase isn't running (tests, misconfigured builds): packs
/// can't be downloaded then.
final packDownloaderProvider = Provider<PackDownloader?>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) return null;
  return PackDownloader(ref.watch(firestoreProvider), GSImageCache.instance);
});

/// Saved regions.
final offlinePacksProvider =
    NotifierProvider<OfflinePacksController, Map<Region, OfflinePack>>(
      OfflinePacksController.new,
    );

/// Regions downloading right now.
final packDownloadsProvider =
    NotifierProvider<PackDownloads, Map<Region, PackProgress>>(
      PackDownloads.new,
    );

/// The last download that failed, by region (cleared on the next try).
final packErrorsProvider = NotifierProvider<PackErrors, Set<Region>>(
  PackErrors.new,
);

class PackDownloads extends Notifier<Map<Region, PackProgress>> {
  @override
  Map<Region, PackProgress> build() => const <Region, PackProgress>{};

  void set(Region r, PackProgress? p) {
    final Map<Region, PackProgress> next = Map<Region, PackProgress>.of(state);
    if (p == null) {
      next.remove(r);
    } else {
      next[r] = p;
    }
    state = next;
  }
}

class PackErrors extends Notifier<Set<Region>> {
  @override
  Set<Region> build() => const <Region>{};

  void mark(Region r, bool failed) =>
      state = failed ? <Region>{...state, r} : (<Region>{...state}..remove(r));
}

class OfflinePacksController extends Notifier<Map<Region, OfflinePack>> {
  static const String storageKey = 'offline_packs_v1';

  @override
  Map<Region, OfflinePack> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <Region, OfflinePack>{};
    try {
      final Object? list = jsonDecode(raw);
      if (list is! List) return const <Region, OfflinePack>{};
      return <Region, OfflinePack>{
        for (final OfflinePack p
            in list.map(OfflinePack.tryFromJson).whereType<OfflinePack>())
          p.region: p,
      };
    } catch (_) {
      return const <Region, OfflinePack>{};
    }
  }

  /// Downloads (or updates) [region]. Returns false if it failed.
  Future<bool> download(Region region) async {
    final PackDownloader? downloader = ref.read(packDownloaderProvider);
    final PackDownloads downloads = ref.read(packDownloadsProvider.notifier);
    final PackErrors errors = ref.read(packErrorsProvider.notifier);
    if (downloader == null) {
      errors.mark(region, true);
      return false;
    }
    if (ref.read(packDownloadsProvider).containsKey(region)) return false;
    errors.mark(region, false);
    downloads.set(region, const PackProgress());
    final OfflinePack? previous = state[region];
    try {
      final OfflinePack pack = await downloader.download(
        region,
        onProgress: (PackProgress p) => downloads.set(region, p),
      );
      if (previous != null) {
        // Photos dropped since the last download, and not in another pack.
        await downloader.removePhotos(
          _unshared(
            previous.images.toSet().difference(pack.images.toSet()),
            except: region,
          ),
        );
      }
      state = <Region, OfflinePack>{...state, region: pack};
      await _save();
      // The region page may have shown an error while offline.
      ref.invalidate(regionInfoProvider(region));
      return true;
    } catch (_) {
      errors.mark(region, true);
      return false;
    } finally {
      downloads.set(region, null);
    }
  }

  Future<void> remove(Region region) async {
    final OfflinePack? pack = state[region];
    if (pack == null) return;
    state = <Region, OfflinePack>{...state}..remove(region);
    await _save();
    await ref
        .read(packDownloaderProvider)
        ?.removePhotos(_unshared(pack.images, except: region));
  }

  Iterable<String> _unshared(Iterable<String> urls, {required Region except}) {
    final Set<String> used = <String>{
      for (final OfflinePack p in state.values)
        if (p.region != except) ...p.images,
    };
    return urls.where((String u) => !used.contains(u));
  }

  Future<void> _save() => ref
      .read(sharedPreferencesProvider)
      .setString(
        storageKey,
        jsonEncode(<Object?>[
          for (final OfflinePack p in state.values) p.toJson(),
        ]),
      );
}

/// True while the phone has no network. Starts as online.
final offlineProvider = StreamProvider<bool>((ref) async* {
  final Connectivity c = Connectivity();
  bool none(List<ConnectivityResult> r) =>
      r.isEmpty ||
      r.every((ConnectivityResult x) => x == ConnectivityResult.none);
  try {
    yield none(await c.checkConnectivity());
  } catch (_) {
    yield false;
  }
  yield* c.onConnectivityChanged
      .map(none)
      .handleError((Object _) {}); // no plugin (tests): stay "online"
});
