import '../../../models/culture_item.dart';

abstract interface class CultureRepository {
  /// Returns `null` when no item has this [id].
  Future<CultureItem?> load(String id);
}
