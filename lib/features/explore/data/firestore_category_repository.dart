import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../models/paged_result.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/category_repository.dart';

class FirestoreCategoryRepository implements CategoryRepository {
  const FirestoreCategoryRepository(this._db);

  final FirebaseFirestore _db;
  static const int pageSize = 20;

  @override
  Future<PagedResult<FeaturedItem>> load(
    CultureCategory category, {
    Object? after,
  }) async {
    if (category == CultureCategory.localProducts) {
      Query<Map<String, dynamic>> productQuery = _db
          .collection(FirestoreCollections.products)
          .where('status', isEqualTo: 'verified')
          .limit(pageSize);
      if (after is DocumentSnapshot<Map<String, dynamic>>) {
        productQuery = productQuery.startAfterDocument(after);
      }
      final QuerySnapshot<Map<String, dynamic>> productSnap = await productQuery
          .get();
      final List<FeaturedItem> productItems = productSnap.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                ContentMappers.summary(
                  d.id,
                  d.data(),
                  FeaturedKind.product,
                  titleField: 'name',
                  subtitleField: 'craftCategory',
                ),
          )
          .whereType<FeaturedItem>()
          .toList();

      Query<Map<String, dynamic>> cultureQuery = _db
          .collection(FirestoreCollections.culture)
          .where('status', isEqualTo: 'verified')
          .where('category', isEqualTo: category.name)
          .limit(pageSize);
      if (after is DocumentSnapshot<Map<String, dynamic>>) {
        cultureQuery = cultureQuery.startAfterDocument(after);
      }
      final QuerySnapshot<Map<String, dynamic>> cultureSnap = await cultureQuery
          .get();
      final List<FeaturedItem> cultureItems = cultureSnap.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                ContentMappers.summary(d.id, d.data(), FeaturedKind.culture),
          )
          .whereType<FeaturedItem>()
          .toList();

      final List<FeaturedItem> combined = <FeaturedItem>[
        ...productItems,
        ...cultureItems,
      ];

      return PagedResult<FeaturedItem>(
        items: combined,
        cursor: productSnap.docs.isEmpty ? after : productSnap.docs.last,
        hasMore: productSnap.docs.length == pageSize,
      );
    }

    Query<Map<String, dynamic>> query = _db
        .collection(FirestoreCollections.culture)
        .where('status', isEqualTo: 'verified')
        .where('category', isEqualTo: category.name)
        .limit(pageSize);
    if (after is DocumentSnapshot<Map<String, dynamic>>) {
      query = query.startAfterDocument(after);
    }
    final QuerySnapshot<Map<String, dynamic>> snap = await query.get();
    return PagedResult<FeaturedItem>(
      items: snap.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                ContentMappers.summary(d.id, d.data(), FeaturedKind.culture),
          )
          .whereType<FeaturedItem>()
          .toList(),
      cursor: snap.docs.isEmpty ? after : snap.docs.last,
      hasMore: snap.docs.length == pageSize,
    );
  }
}
