import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/paged_result.dart';

abstract interface class CategoryRepository {
  /// Pass the previous page's `cursor` as [after] to get the next page.
  Future<PagedResult<FeaturedItem>> load(
      CultureCategory category, {
        Object? after,
      });
}