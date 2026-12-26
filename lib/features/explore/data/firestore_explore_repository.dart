import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/explore_repository.dart';
import '../domain/search_index.dart';

/// Loads verified content and searches it on the phone. Every published
/// item is loaded (the culture collection alone has several hundred, so a
/// small cap left whole kinds, such as places, out of search and the trip
/// place picker). To spare the free daily read quota, the full download
/// from the server happens at most every [refreshEvery]; in between, the
/// phone's offline copy is used, and the server is asked again whenever
/// that copy is empty.
class FirestoreExploreRepository implements ExploreRepository {
  const FirestoreExploreRepository(this._db, [this._prefs]);

  final FirebaseFirestore _db;
  final SharedPreferences? _prefs;

  /// Upper bound per collection, far above today's counts; move to a search
  /// service before any collection grows near it.
  static const int perCollection = 3000;
  static const Duration refreshEvery = Duration(hours: 12);
  static const String lastServerKey = 'search_index_server_at_v1';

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
    Source source = Source.serverAndCache,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(collection)
        .where('status', isEqualTo: 'verified')
        .limit(perCollection)
        .get(GetOptions(source: source));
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
    final int? at = _prefs?.getInt(lastServerKey);
    final bool fresh =
        at != null &&
        DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(at)) <
            refreshEvery;
    if (fresh) {
      try {
        final SearchIndex cached = await _loadAll(Source.cache);
        if (cached.entries.any(
          (SearchEntry e) => e.item.kind == FeaturedKind.culture,
        )) {
          return cached;
        }
      } on FirebaseException catch (_) {
        // No offline copy yet: fall through to the server.
      }
    }
    final SearchIndex index = await _loadAll(Source.serverAndCache);
    if (index.entries.isNotEmpty) {
      await _prefs?.setInt(
        lastServerKey,
        DateTime.now().millisecondsSinceEpoch,
      );
    }
    return index;
  }

  Future<SearchIndex> _loadAll(Source source) async {
    final List<List<SearchEntry>> r = await Future.wait(
      <Future<List<SearchEntry>>>[
        _load(
          FirestoreCollections.culture,
          FeaturedKind.culture,
          source: source,
        ),
        _load(
          FirestoreCollections.artisans,
          FeaturedKind.artisan,
          titleField: 'name',
          subtitleField: 'craft',
          extraFields: <String>['craft'],
          source: source,
        ),
        _load(
          FirestoreCollections.products,
          FeaturedKind.product,
          titleField: 'name',
          subtitleField: 'craftCategory',
          extraFields: <String>['craftCategory', 'materials'],
          source: source,
        ),
        _load(FirestoreCollections.stories, FeaturedKind.story, source: source),
        _load(FirestoreCollections.videos, FeaturedKind.video, source: source),
      ],
    );
    return SearchIndex(<SearchEntry>[
      for (final List<SearchEntry> l in r) ...l,
    ]);
  }
}
