import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../../../services/firebase/firestore_guard.dart';
import '../domain/region_repository.dart';

class FirestoreRegionRepository implements RegionRepository {
  const FirestoreRegionRepository(this._db);

  final FirebaseFirestore _db;

  Future<List<FeaturedItem>> _resolvePlaces(
    Region region,
    Map<String, dynamic> data,
  ) async {
    final List<String> placeIds = <String>[];
    final Object? rawPlaces = data['places'];

    if (rawPlaces is List) {
      for (final Object? item in rawPlaces) {
        if (item is String && item.trim().isNotEmpty) {
          placeIds.add(item.trim());
        } else if (item is Map) {
          final Object? id = item['id'] ?? item['_id'];
          if (id is String && id.trim().isNotEmpty) {
            placeIds.add(id.trim());
          }
        }
      }
    }

    final List<FeaturedItem> resolvedPlaces = <FeaturedItem>[];

    // 1. If specific place IDs were supplied in the region document, fetch those documents.
    if (placeIds.isNotEmpty) {
      final List<String> chunks = placeIds.take(10).toList();
      try {
        final QuerySnapshot<Map<String, dynamic>> snap = await _db
            .collection(FirestoreCollections.culture)
            .where(FieldPath.documentId, whereIn: chunks)
            .get();

        for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
            in snap.docs) {
          final FeaturedItem? item = ContentMappers.summary(
            doc.id,
            doc.data(),
            FeaturedKind.culture,
            titleField: 'title',
            subtitleField: 'location',
          );
          if (item != null) resolvedPlaces.add(item);
        }
      } catch (_) {}
    }

    // 2. Query culture collection where region matches and category is 'places' or 'heritage'.
    if (resolvedPlaces.isEmpty) {
      try {
        final QuerySnapshot<Map<String, dynamic>> snap = await _db
            .collection(FirestoreCollections.culture)
            .where('status', isEqualTo: 'verified')
            .where('region', isEqualTo: region.name)
            .limit(10)
            .get();

        for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
            in snap.docs) {
          final Map<String, dynamic> d = doc.data();
          final String? cat = d['category'] as String?;
          if (cat == 'places' || cat == 'heritage') {
            final FeaturedItem? item = ContentMappers.summary(
              doc.id,
              d,
              FeaturedKind.culture,
              titleField: 'title',
              subtitleField: 'location',
            );
            if (item != null) resolvedPlaces.add(item);
          }
        }
      } catch (_) {}
    }

    return resolvedPlaces;
  }

  @override
  Future<RegionInfo> load(Region region) async {
    final RegionInfo? info = await notFoundIfDenied<RegionInfo>(() async {
      final DocumentSnapshot<Map<String, dynamic>> doc = await _db
          .collection(FirestoreCollections.regions)
          .doc(region.name)
          .get();
      final Map<String, dynamic>? data = doc.data();
      if (data == null) return null;

      final RegionInfo baseInfo = ContentMappers.region(region, data);
      final List<FeaturedItem> places = await _resolvePlaces(region, data);

      return RegionInfo(
        region: baseInfo.region,
        status: baseInfo.status,
        intro: baseInfo.intro,
        places: places.isNotEmpty ? places : baseInfo.places,
        crafts: baseInfo.crafts,
        artisans: baseInfo.artisans,
        stories: baseInfo.stories,
      );
    });
    return info ?? RegionInfo(region: region);
  }
}
