import '../../../models/artisan_item.dart';
import '../domain/artisan_repository.dart';

/// Used until verified content exists. Replaced by a Firestore repository
/// in Phase 14.
class EmptyArtisanRepository implements ArtisanRepository {
  const EmptyArtisanRepository();

  @override
  Future<ArtisanItem?> load(String id) async => null;

  @override
  Future<List<ArtisanItem>> loadAll() async => const <ArtisanItem>[];
}
