import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/firebase/firebase_providers.dart';
import '../../food/application/food_providers.dart';
import '../../food/domain/food.dart';
import '../data/firestore_local_products_repository.dart';
import '../domain/local_products.dart';

final localProductsRepositoryProvider = Provider<LocalProductsRepository>((
  ref,
) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyLocalProductsRepository();
  }
  return FirestoreLocalProductsRepository(ref.watch(firestoreProvider));
});

/// Every published local product, GI first. Kept for 10 minutes.
final localProductsProvider = FutureProvider.autoDispose<List<LpEntry>>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortProducts(
    await ref.watch(localProductsRepositoryProvider).loadAll(),
  );
});

/// The published foods that travel well, in [takeHomeFoodIds] order.
final takeHomeFoodsProvider = FutureProvider.autoDispose<List<Food>>((
  ref,
) async {
  final List<Food> foods = await ref.watch(foodsProvider.future);
  final Map<String, Food> byId = <String, Food>{
    for (final Food f in foods) f.id: f,
  };
  return <Food>[
    for (final String id in takeHomeFoodIds)
      if (byId[id] case final Food f) f,
  ];
});
