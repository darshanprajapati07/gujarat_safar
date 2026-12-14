import '../../../models/product_item.dart';
import '../domain/product_repository.dart';

/// Used until verified content exists. Replaced by a Firestore repository
/// in Phase 14.
class EmptyProductRepository implements ProductRepository {
  const EmptyProductRepository();

  @override
  Future<ProductItem?> load(String id) async => null;
}
