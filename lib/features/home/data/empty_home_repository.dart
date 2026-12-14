import '../domain/home_content.dart';
import '../domain/home_repository.dart';

/// Used until verified content exists. Replaced by a Firestore repository
/// in Phase 14.
class EmptyHomeRepository implements HomeRepository {
  const EmptyHomeRepository();

  @override
  Future<HomeContent> load() async => HomeContent.empty;
}
