import '../../../models/trip_route.dart';

abstract interface class RoutesRepository {
  Future<List<TripRoute>> loadAll();
  Future<TripRoute?> load(String id);
}

/// Used when Firebase is unavailable (tests, or a failed start).
class EmptyRoutesRepository implements RoutesRepository {
  const EmptyRoutesRepository();

  @override
  Future<List<TripRoute>> loadAll() async => const <TripRoute>[];

  @override
  Future<TripRoute?> load(String id) async => null;
}
