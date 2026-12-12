import '../../../models/festival_event.dart';
import '../domain/events_repository.dart';

/// Used when Firebase is unavailable (tests, or a failed start).
class EmptyEventsRepository implements EventsRepository {
  const EmptyEventsRepository();

  @override
  Future<List<FestivalEvent>> loadAll() async => const <FestivalEvent>[];

  @override
  Future<FestivalEvent?> load(String id) async => null;
}
