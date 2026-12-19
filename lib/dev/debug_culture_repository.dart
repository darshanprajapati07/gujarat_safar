import '../features/culture/domain/culture_repository.dart';
import '../models/culture_item.dart';

/// DEBUG ONLY. Serves the fake TEST CRAFT for its id and defers to the real
/// repository for everything else.
class DebugCultureRepository implements CultureRepository {
  const DebugCultureRepository(this._real);

  final CultureRepository _real;

  @override
  Future<CultureItem?> load(String id) async {
    return _real.load(id);
  }
}
