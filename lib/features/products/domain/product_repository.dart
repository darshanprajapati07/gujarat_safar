import '../../../models/product_item.dart';

abstract interface class ProductRepository {
  /// Returns `null` when no product has this [id].
  Future<ProductItem?> load(String id);
}
