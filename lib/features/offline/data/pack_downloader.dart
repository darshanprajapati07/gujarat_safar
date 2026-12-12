import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../../core/utils/media_url.dart';
import '../../../models/region.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/offline_pack.dart';

/// Linked-item fields, and the collection each points into.
const Map<String, String> _linkFields = <String, String>{
  'places': FirestoreCollections.culture,
  'crafts': FirestoreCollections.culture,
  'makers': FirestoreCollections.artisans,
  'artisans': FirestoreCollections.artisans,
  'products': FirestoreCollections.products,
  'stories': FirestoreCollections.stories,
};

const String _events = 'events';

/// The ids a document links to, as "collection/id".
Iterable<String> linkedPaths(Map<String, dynamic> data) sync* {
  for (final MapEntry<String, String> f in _linkFields.entries) {
    final Object? list = data[f.key];
    if (list is! List) continue;
    for (final Object? e in list) {
      final Object? id = e is String ? e : (e is Map ? e['id'] : null);
      if (id is String && id.trim().isNotEmpty && !id.contains('/')) {
        yield '${f.value}/${id.trim()}';
      }
    }
  }
}

/// Every photo link in a document (main image, thumbnails, galleries and
/// the thumbnails of linked items). Video and audio files are left out.
Iterable<String> imageLinks(Object? value, [String key = '']) sync* {
  if (value is String) {
    final String k = key.toLowerCase();
    if ((k.endsWith('url') || k == 'url') &&
        !k.contains('video') &&
        !k.contains('audio')) {
      final Uri? u = MediaUrl.image(value);
      if (u != null) yield u.toString();
    }
  } else if (value is Map) {
    for (final MapEntry<Object?, Object?> e in value.entries) {
      yield* imageLinks(e.value, '${e.key}');
    }
  } else if (value is List) {
    for (final Object? e in value) {
      yield* imageLinks(e, key);
    }
  }
}

/// Fetches a region's published content and photos so they're on the
/// phone: Firestore keeps the documents in its offline cache, the photos go
/// into the app's image cache.
class PackDownloader {
  PackDownloader(this._db, this._images);

  final FirebaseFirestore _db;
  final BaseCacheManager _images;

  /// Generous for a region; keeps one pack from fetching a whole library.
  static const int maxItems = 400;
  static const int parallelPhotos = 4;

  Future<OfflinePack> download(
    Region region, {
    void Function(PackProgress progress)? onProgress,
  }) async {
    onProgress?.call(const PackProgress());
    final Map<String, Map<String, dynamic>> docs =
        <String, Map<String, dynamic>>{};

    // The region page itself: a missing or unpublished one is fine.
    final Map<String, dynamic>? regionDoc = await _get(
      '${FirestoreCollections.regions}/${region.name}',
    );

    // Everything tagged with the region.
    for (final String c in <String>[
      FirestoreCollections.culture,
      FirestoreCollections.artisans,
      _events,
    ]) {
      final QuerySnapshot<Map<String, dynamic>> snap = await _db
          .collection(c)
          .where('status', isEqualTo: 'verified')
          .where('region', isEqualTo: region.name)
          .limit(maxItems)
          .get(const GetOptions(source: Source.server));
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs) {
        docs['$c/${d.id}'] = d.data();
      }
    }

    // What the region page links to, then what those link to (one more
    // step: a craft's makers, an artisan's products).
    final Set<String> wanted = <String>{
      if (regionDoc != null) ...linkedPaths(regionDoc),
    };
    for (int depth = 0; depth < 2; depth++) {
      for (final Map<String, dynamic> d in docs.values.toList()) {
        wanted.addAll(linkedPaths(d));
      }
      final List<String> missing = wanted
          .where((String p) => !docs.containsKey(p))
          .toList();
      if (missing.isEmpty) break;
      for (final String path in missing) {
        if (docs.length >= maxItems) break;
        final Map<String, dynamic>? d = await _get(path);
        if (d != null) docs[path] = d;
      }
      // Linked paths that turned out unpublished: don't ask again.
      wanted.removeWhere((String p) => !docs.containsKey(p));
    }

    final List<String> photos = <String>{
      if (regionDoc != null) ...imageLinks(regionDoc),
      for (final Map<String, dynamic> d in docs.values) ...imageLinks(d),
    }.toList();

    int done = 0;
    int bytes = 0;
    int failed = 0;
    onProgress?.call(
      PackProgress(photosTotal: photos.isEmpty ? 1 : photos.length),
    );
    final List<String> kept = <String>[];
    for (int i = 0; i < photos.length; i += parallelPhotos) {
      final List<String> batch = photos.skip(i).take(parallelPhotos).toList();
      await Future.wait(
        batch.map((String url) async {
          try {
            final FileInfo info = await _images
                .downloadFile(url)
                .timeout(const Duration(seconds: 45));
            bytes += await info.file.length();
            kept.add(url);
          } catch (_) {
            failed++;
          }
          done++;
          onProgress?.call(
            PackProgress(photosDone: done, photosTotal: photos.length),
          );
        }),
      );
    }

    return OfflinePack(
      region: region,
      savedAt: DateTime.now(),
      items: docs.keys.toList(),
      images: kept,
      bytes: bytes,
      failedImages: failed,
    );
  }

  /// A published document fresh from the server, or null if it is missing
  /// or not published (the rules refuse those).
  Future<Map<String, dynamic>?> _get(String path) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> s = await _db
          .doc(path)
          .get(const GetOptions(source: Source.server));
      final Map<String, dynamic>? d = s.data();
      if (d == null) return null;
      if (path.startsWith('${FirestoreCollections.regions}/')) return d;
      return d['status'] == 'verified' ? d : null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'not-found') return null;
      rethrow;
    }
  }

  /// Frees photos no other pack uses.
  Future<void> removePhotos(Iterable<String> urls) async {
    for (final String url in urls) {
      try {
        await _images.removeFile(url);
      } on FileSystemException {
        // Already gone.
      }
    }
  }
}
