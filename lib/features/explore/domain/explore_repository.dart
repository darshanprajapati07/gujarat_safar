import '../../../models/featured_item.dart';

abstract interface class ExploreRepository {
  /// [query] is already trimmed and never empty.
  Future<List<FeaturedItem>> search(String query);
}