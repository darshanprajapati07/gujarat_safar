import '../../../models/festival_event.dart';

abstract interface class EventsRepository {
  /// Every verified event, any order.
  Future<List<FestivalEvent>> loadAll();

  /// One event, or null if missing or not verified.
  Future<FestivalEvent?> load(String id);
}
