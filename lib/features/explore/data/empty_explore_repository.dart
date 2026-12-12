import '../domain/explore_repository.dart';
import '../domain/search_index.dart';

/// Used when Firebase is unavailable (tests, or a failed start).
class EmptyExploreRepository implements ExploreRepository {
  const EmptyExploreRepository();

  @override
  Future<SearchIndex> loadSearchIndex() async =>
      const SearchIndex(<SearchEntry>[]);
}
