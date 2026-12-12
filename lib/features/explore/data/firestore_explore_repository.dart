import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/explore_repository.dart';

/// Matches the first word typed against each document's `searchKeywords`
/// array (lowercase words).
class FirestoreExploreRepository implements ExploreRepository {
  const FirestoreExploreRepository(this._db);

  final FirebaseFirestore _db;
  static const int _perCollection = 10;
  static const int _maxToken = 40;

  Future<List<FeaturedItem>> _search(
      String collection,
      FeaturedKind kind,
      String token, {
        String titleField = 'title',
        String subtitleField = 'location',
      }) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(collection)
        .where('status', isEqualTo: 'verified')
        .where('searchKeywords', arrayContains: token)
        .limit(_perCollection)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
          ContentMappers.summary(
            d.id,
            d.data(),
            kind,
            titleField: titleField,
            subtitleField: subtitleField,
          ),
    )
        .whereType<FeaturedItem>()
        .toList();
  }

  @override
  Future<List<FeaturedItem>> search(String query) async {
    String token = query.trim().toLowerCase().split(RegExp(r'\s+')).first;
    if (token.length > _maxToken) token = token.substring(0, _maxToken);
    if (token.isEmpty) return const <FeaturedItem>[];

    final List<List<FeaturedItem>> r =
    await Future.wait(<Future<List<FeaturedItem>>>[
      _search(FirestoreCollections.culture, FeaturedKind.culture, token),
      _search(
        FirestoreCollections.artisans,
        FeaturedKind.artisan,
        token,
        titleField: 'name',
        subtitleField: 'craft',
      ),
      _search(
        FirestoreCollections.products,
        FeaturedKind.product,
        token,
        titleField: 'name',
        subtitleField: 'craftCategory',
      ),
      _search(FirestoreCollections.stories, FeaturedKind.story, token),
    ]);
    return <FeaturedItem>[...r[0], ...r[1], ...r[2], ...r[3]];
  }
}
