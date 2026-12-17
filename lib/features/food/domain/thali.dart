import 'dart:math' as math;

import '../../../models/food_info.dart';
import '../../../models/region.dart';
import 'food.dart';

/// A place on the thali, one for each part of the meal.
enum ThaliSlot {
  bread(FoodType.bread),
  farsan(FoodType.farsan),
  shaak(FoodType.shaak),
  dalRice(FoodType.dalRice),
  mithai(FoodType.mithai),
  side(FoodType.side);

  const ThaliSlot(this.type);

  final FoodType type;
}

/// What elders would say about a thali.
enum ThaliTip {
  /// With kadhi goes a milk sweet.
  kadhiMilkSweet,

  /// With dal goes a sweet of wheat.
  dalWheatSweet,

  /// Something on it belongs to another season.
  outOfSeason,

  /// Every place is filled.
  complete,
}

class Thali {
  const Thali([this.dishes = const <ThaliSlot, Food>{}]);

  final Map<ThaliSlot, Food> dishes;

  bool get isEmpty => dishes.isEmpty;
  bool get isFull => dishes.length == ThaliSlot.values.length;

  Thali put(ThaliSlot slot, Food? dish) {
    final Map<ThaliSlot, Food> next = Map<ThaliSlot, Food>.of(dishes);
    if (dish == null) {
      next.remove(slot);
    } else {
      next[slot] = dish;
    }
    return Thali(next);
  }

  static const Set<String> _milkSweets = <String>{
    'doodhpak',
    'shrikhand',
    'basundi',
  };
  static const Set<String> _wheatSweets = <String>{
    'lapsi',
    'kansar',
    'churma-na-ladva',
    'sukhdi',
  };

  static Set<String>? _sweetsWith(String? dal) => switch (dal) {
    'gujarati-kadhi' => _milkSweets,
    'gujarati-dal' => _wheatSweets,
    _ => null,
  };

  /// The most useful thing to say about this thali now, if anything.
  ThaliTip? tip(FoodSeason now) {
    final Set<String>? sweets = _sweetsWith(dishes[ThaliSlot.dalRice]?.id);
    if (sweets != null && !sweets.contains(dishes[ThaliSlot.mithai]?.id)) {
      return sweets == _milkSweets
          ? ThaliTip.kadhiMilkSweet
          : ThaliTip.dalWheatSweet;
    }
    if (dishes.values.any(
      (Food f) => f.info.season != null && f.info.season != now,
    )) {
      return ThaliTip.outOfSeason;
    }
    return isFull ? ThaliTip.complete : null;
  }

  /// Fills every place: dishes of [region] first, then those of all
  /// Gujarat; what is out of season only when there is nothing else.
  static Thali surprise(
    List<Food> foods, {
    required FoodSeason now,
    required math.Random random,
    Region? region,
  }) {
    final Map<ThaliSlot, Food> dishes = <ThaliSlot, Food>{};
    for (final ThaliSlot slot in ThaliSlot.values) {
      final List<Food> all = <Food>[
        for (final Food f in foods)
          if (f.info.type == slot.type && f.info.diet != FoodDiet.nonVeg) f,
      ];
      bool inSeason(Food f) => f.info.season == null || f.info.season == now;
      // A thali the app lays keeps to its own advice.
      final Set<String>? sweets = slot != ThaliSlot.mithai
          ? null
          : _sweetsWith(dishes[ThaliSlot.dalRice]?.id);
      for (final bool Function(Food) ok in <bool Function(Food)>[
        if (sweets != null) (Food f) => sweets.contains(f.id),
        if (region != null) (Food f) => f.info.region == region && inSeason(f),
        if (region != null) (Food f) => f.info.region == null && inSeason(f),
        inSeason,
        (_) => true,
      ]) {
        final List<Food> some = all.where(ok).toList();
        if (some.isEmpty) continue;
        dishes[slot] = some[random.nextInt(some.length)];
        break;
      }
    }
    return Thali(dishes);
  }
}
