import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/featured_item.dart';
import '../../../models/food_stall.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_stalls_repository.dart';
import '../domain/stall.dart';

final stallsRepositoryProvider = Provider<StallsRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyStallsRepository();
  }
  return FirestoreStallsRepository(ref.watch(firestoreProvider));
});

/// Every published stall, featured first. Kept for 10 minutes.
final stallsProvider = FutureProvider.autoDispose<List<FoodStall>>((ref) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortStalls(await ref.watch(stallsRepositoryProvider).loadAll());
});

/// One stall, from the loaded list when it is there.
final stallProvider = FutureProvider.autoDispose.family<FoodStall?, String>((
  ref,
  String id,
) async {
  if (ref.exists(stallsProvider)) {
    for (final FoodStall s
        in ref.read(stallsProvider).value ?? const <FoodStall>[]) {
      if (s.id == id) return s;
    }
  }
  return ref.watch(stallsRepositoryProvider).load(id);
});

/// Where to eat one dish.
final stallsOfFoodProvider = FutureProvider.autoDispose
    .family<List<FoodStall>, String>((ref, String foodId) async {
      final List<FoodStall> all = await ref.watch(stallsProvider.future);
      return <FoodStall>[
        for (final FoodStall s in all)
          if (s.dishes.any((FeaturedItem d) => d.id == foodId)) s,
      ];
    });
