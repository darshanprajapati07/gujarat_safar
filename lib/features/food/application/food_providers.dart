import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/featured_item.dart';
import '../../../models/festival_event.dart';
import '../../../models/food_info.dart';
import '../../../models/region.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../events/application/events_providers.dart';
import '../data/firestore_foods_repository.dart';
import '../domain/food.dart';
import '../domain/thali.dart';

final foodsRepositoryProvider = Provider<FoodsRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyFoodsRepository();
  }
  return FirestoreFoodsRepository(ref.watch(firestoreProvider));
});

/// Every published dish, featured first. Kept for 10 minutes.
final foodsProvider = FutureProvider.autoDispose<List<Food>>((ref) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortFoods(await ref.watch(foodsRepositoryProvider).loadAll());
});

/// The season of the kitchen today.
final foodSeasonProvider = Provider<FoodSeason>(
  (ref) => seasonOf(ref.watch(todayProvider)),
);

/// Festivals on now or still to come that the team linked to a dish.
final foodEventsProvider = FutureProvider.autoDispose<List<FestivalEvent>>((
  ref,
) async {
  final List<Food> foods = await ref.watch(foodsProvider.future);
  final Set<String> ids = <String>{for (final Food f in foods) f.id};
  final List<FestivalEvent> events = await ref.watch(
    upcomingEventsProvider.future,
  );
  return <FestivalEvent>[
    for (final FestivalEvent e in events)
      if (e.culture.any((FeaturedItem c) => ids.contains(c.id))) e,
  ];
});

/// Festivals where one dish is eaten.
final eventsOfFoodProvider = FutureProvider.autoDispose
    .family<List<FestivalEvent>, String>((ref, String id) async {
      final List<FestivalEvent> events = await ref.watch(
        upcomingEventsProvider.future,
      );
      return <FestivalEvent>[
        for (final FestivalEvent e in events)
          if (e.culture.any((FeaturedItem c) => c.id == id)) e,
      ];
    });

/// Which ingredients of a dish are in the house, by their place in the
/// list. Shared by the dish page and the cook-along; not stored.
final gatheredProvider = NotifierProvider.autoDispose
    .family<Gathered, Set<int>, String>(Gathered.new);

class Gathered extends Notifier<Set<int>> {
  Gathered(this.foodId);

  final String foodId;

  @override
  Set<int> build() => const <int>{};

  void toggle(int i) => state = state.contains(i)
      ? (Set<int>.of(state)..remove(i))
      : <int>{...state, i};
}

/// The thali being built. It stays as long as the app is open.
final thaliProvider = NotifierProvider<ThaliController, Thali>(
  ThaliController.new,
);

class ThaliController extends Notifier<Thali> {
  /// For tests.
  math.Random random = math.Random();

  @override
  Thali build() => const Thali();

  void put(ThaliSlot slot, Food? dish) => state = state.put(slot, dish);

  void clear() => state = const Thali();

  void surprise(List<Food> foods, {Region? region}) => state = Thali.surprise(
    foods,
    now: ref.read(foodSeasonProvider),
    random: random,
    region: region,
  );
}

/// How many people a dish is being cooked for; null is as the recipe says.
/// Shared by the dish page and the cook-along; not stored.
final cookingForProvider = NotifierProvider.autoDispose
    .family<CookingFor, int?, String>(CookingFor.new);

class CookingFor extends Notifier<int?> {
  CookingFor(this.foodId);

  static const int max = 50;

  final String foodId;

  @override
  int? build() => null;

  void set(int people) => state = people.clamp(1, max);
}
