import '../../../models/artisan_item.dart';

abstract interface class ArtisanRepository {
  /// Returns `null` when no artisan has this [id].
  Future<ArtisanItem?> load(String id);

  /// Every published artisan, for the directory (without contact details).
  Future<List<ArtisanItem>> loadAll();
}
