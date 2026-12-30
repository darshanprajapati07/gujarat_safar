import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/home_content.dart';
import '../domain/home_repository.dart';

class FirestoreHomeRepository implements HomeRepository {
  const FirestoreHomeRepository(this._db);

  final FirebaseFirestore _db;
  static const int _limit = 10;

  Future<List<FeaturedItem>> _featured(
    String collection,
    FeaturedKind kind, {
    String titleField = 'title',
    String subtitleField = 'location',
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(collection)
        .where('status', isEqualTo: 'verified')
        .where('featured', isEqualTo: true)
        .limit(_limit)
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

  Future<List<FeaturedItem>> _featuredProducts() async {
    QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(FirestoreCollections.products)
        .where('status', isEqualTo: 'verified')
        .where('featured', isEqualTo: true)
        .limit(_limit)
        .get();

    if (snap.docs.isEmpty) {
      snap = await _db
          .collection(FirestoreCollections.products)
          .where('status', isEqualTo: 'verified')
          .limit(_limit)
          .get();
    }

    return snap.docs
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
  }

  FeaturedItem? _cultureSummary(
    QueryDocumentSnapshot<Map<String, dynamic>> d,
  ) => ContentMappers.summary(d.id, d.data(), FeaturedKind.culture);

  /// Places: featured ones first, topped up with other published places so
  /// Home is never missing them just because nobody ticked "featured".
  Future<List<FeaturedItem>> _places() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(FirestoreCollections.culture)
        .where('status', isEqualTo: 'verified')
        .where('category', isEqualTo: 'places')
        .limit(_limit * 2)
        .get();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs = snap.docs
      ..sort((a, b) {
        final bool fa = a.data()['featured'] == true;
        final bool fb = b.data()['featured'] == true;
        return fa == fb ? 0 : (fa ? -1 : 1);
      });
    return docs
        .map(_cultureSummary)
        .whereType<FeaturedItem>()
        .take(_limit)
        .toList();
  }

  /// "Featured craft" shows crafts and local products only (heritage and
  /// places were showing here before), featured ones first, topped up with
  /// other published crafts so the shelf is never empty.
  Future<List<FeaturedItem>> _featuredCrafts() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(FirestoreCollections.culture)
        .where('status', isEqualTo: 'verified')
        .where('category', whereIn: <String>['crafts', 'localProducts'])
        .limit(_limit * 4)
        .get();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs = snap.docs
      ..sort((a, b) {
        final bool fa = a.data()['featured'] == true;
        final bool fb = b.data()['featured'] == true;
        return fa == fb ? 0 : (fa ? -1 : 1);
      });
    return docs
        .map(_cultureSummary)
        .whereType<FeaturedItem>()
        .take(_limit)
        .toList();
  }

  @override
  Future<HomeContent> load() async {
    final List<List<FeaturedItem>> r = await Future.wait(
      <Future<List<FeaturedItem>>>[
        _featured(FirestoreCollections.stories, FeaturedKind.story),
        _featuredCrafts(),
        _featured(
          FirestoreCollections.artisans,
          FeaturedKind.artisan,
          titleField: 'name',
          subtitleField: 'craft',
        ),
        _featuredProducts(),
        _places(),
      ],
    );
    return HomeContent(
      stories: r[0],
      crafts: r[1],
      artisans: r[2],
      products: r[3],
      places: r[4],
    );
  }
}
