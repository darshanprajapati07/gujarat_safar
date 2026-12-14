import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/explore_repository.dart';
import '../domain/search_index.dart';

/// Loads verified content once and searches it on the phone. With the
/// offline cache this also works without a network after the first load.
/// The cap keeps the download small; move to a search service before any
/// collection grows past it.
class FirestoreExploreRepository implements ExploreRepository {
  const FirestoreExploreRepository(this._db);

  final FirebaseFirestore _db;
  static const int perCollection = 300;

  static Iterable<String?> _texts(Object? v) sync* {
    if (v is String) {
      yield v;
    } else if (v is Map) {
      yield v['gu'] as String?;
      yield v['en'] as String?;
    } else if (v is List) {
      for (final Object? x in v) {
        yield* _texts(x);
      }
    }
  }

  Future<List<SearchEntry>> _load(
    String collection,
    FeaturedKind kind, {
    String titleField = 'title',
    String subtitleField = 'location',
    List<String> extraFields = const <String>[],
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(collection)
        .where('status', isEqualTo: 'verified')
        .limit(perCollection)
        .get();
    final List<SearchEntry> out = <SearchEntry>[];
    for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs) {
      final Map<String, dynamic> data = d.data();
      final FeaturedItem? item = ContentMappers.summary(
        d.id,
        data,
        kind,
        titleField: titleField,
        subtitleField: subtitleField,
      );
      if (item == null) continue;
      out.add(
        SearchEntry(
          item: item,
          isPlace: data['category'] == 'places',
          texts: <String?>[
            for (final String f in <String>[
              'location',
              'tags',
              'searchKeywords',
              ...extraFields,
            ])
              ..._texts(data[f]),
          ],
        ),
      );
    }
    return out;
  }

  @override
  Future<SearchIndex> loadSearchIndex() async {
    final List<List<SearchEntry>> r = await Future.wait(
      <Future<List<SearchEntry>>>[
        _load(FirestoreCollections.culture, FeaturedKind.culture),
        _load(
          FirestoreCollections.artisans,
          FeaturedKind.artisan,
          titleField: 'name',
          subtitleField: 'craft',
          extraFields: <String>['craft'],
        ),
        _load(
          FirestoreCollections.products,
          FeaturedKind.product,
          titleField: 'name',
          subtitleField: 'craftCategory',
          extraFields: <String>['craftCategory', 'materials'],
        ),
        _load(FirestoreCollections.stories, FeaturedKind.story),
        _load(FirestoreCollections.videos, FeaturedKind.video),
      ],
    );
    return SearchIndex(<SearchEntry>[
      for (final List<SearchEntry> l in r) ...l,
    ]);
  }
}
