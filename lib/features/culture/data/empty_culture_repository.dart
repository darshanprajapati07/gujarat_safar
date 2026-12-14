import '../../../models/culture_item.dart';
import '../domain/culture_repository.dart';

/// Used until verified content exists. Replaced by a Firestore repository
/// in Phase 14.
class EmptyCultureRepository implements CultureRepository {
  const EmptyCultureRepository();

  @override
  Future<CultureItem?> load(String id) async => null;
}
