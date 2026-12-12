import '../../../models/featured_item.dart';
import '../domain/explore_repository.dart';

/// Used until verified content exists. Replaced by a Firestore repository
/// in Phase 14.
class EmptyExploreRepository implements ExploreRepository {
  const EmptyExploreRepository();

  @override
  Future<List<FeaturedItem>> search(String query) async =>
      const <FeaturedItem>[];
}