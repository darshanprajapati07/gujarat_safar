import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_places_repository.dart';
import '../domain/places.dart';

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyPlacesRepository();
  }
  return FirestorePlacesRepository(ref.watch(firestoreProvider));
});

/// Every published place, featured first. Kept for 10 minutes.
final placesProvider = FutureProvider.autoDispose<List<PlEntry>>((ref) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortPlaces(await ref.watch(placesRepositoryProvider).loadAll());
});
