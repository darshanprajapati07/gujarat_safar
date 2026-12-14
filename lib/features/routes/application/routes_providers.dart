import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/region.dart';
import '../../../models/trip_route.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_routes_repository.dart';
import '../domain/routes_repository.dart';

final routesRepositoryProvider = Provider<RoutesRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyRoutesRepository();
  }
  return FirestoreRoutesRepository(ref.watch(firestoreProvider));
});

/// Every published route, featured first, then by name. Kept for 10
/// minutes after the last screen stops using it.
final allRoutesProvider = FutureProvider.autoDispose<List<TripRoute>>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  final List<TripRoute> all = await ref
      .watch(routesRepositoryProvider)
      .loadAll();
  return List<TripRoute>.of(all)..sort((TripRoute a, TripRoute b) {
    if (a.featured != b.featured) return a.featured ? -1 : 1;
    return a.title.gu.compareTo(b.title.gu);
  });
});

final regionRoutesProvider = FutureProvider.autoDispose
    .family<List<TripRoute>, Region>((ref, Region region) async {
      final List<TripRoute> all = await ref.watch(allRoutesProvider.future);
      return all.where((TripRoute r) => r.region == region).toList();
    });

final routeProvider = FutureProvider.autoDispose.family<TripRoute?, String>((
  ref,
  String id,
) async {
  final List<TripRoute>? all = ref.read(allRoutesProvider).value;
  for (final TripRoute r in all ?? const <TripRoute>[]) {
    if (r.id == id) return r;
  }
  return ref.watch(routesRepositoryProvider).load(id);
});
