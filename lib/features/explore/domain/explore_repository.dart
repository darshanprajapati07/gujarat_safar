import 'search_index.dart';

abstract interface class ExploreRepository {
  /// Every verified item that can be searched, with its words.
  Future<SearchIndex> loadSearchIndex();
}
