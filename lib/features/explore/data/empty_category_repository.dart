import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/paged_result.dart';
import '../domain/category_repository.dart';

class EmptyCategoryRepository implements CategoryRepository {
  const EmptyCategoryRepository();

  @override
  Future<PagedResult<FeaturedItem>> load(
      CultureCategory category, {
        Object? after,
      }) async =>
      const PagedResult<FeaturedItem>(items: <FeaturedItem>[]);
}