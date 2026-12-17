import '../../../models/food_info.dart';

/// Amounts as a cook reads them: "1½", not "1.5".
String formatQuantity(double v) {
  const List<(double, String)> parts = <(double, String)>[
    (0, ''),
    (1 / 8, '⅛'),
    (1 / 4, '¼'),
    (1 / 3, '⅓'),
    (1 / 2, '½'),
    (2 / 3, '⅔'),
    (3 / 4, '¾'),
    (1, ''),
  ];
  int whole = v.floor();
  final double rest = v - whole;
  (double, String) best = parts.first;
  for (final (double, String) p in parts) {
    if ((p.$1 - rest).abs() < (best.$1 - rest).abs()) best = p;
  }
  if (best.$1 == 1) whole++;
  // Never round a small amount away to nothing.
  if (whole == 0 && best.$2.isEmpty) return '⅛';
  return '${whole == 0 ? '' : whole}${best.$2}';
}

/// [v] of [unit], moved to the unit a cook would reach for, and written out.
(String, FoodUnit?) amountOf(double v, FoodUnit? unit) {
  switch (unit) {
    case FoodUnit.g when v >= 1000:
      return amountOf(v / 1000, FoodUnit.kg);
    case FoodUnit.ml when v >= 1000:
      return amountOf(v / 1000, FoodUnit.l);
    case FoodUnit.kg when v < 1:
      return amountOf(v * 1000, FoodUnit.g);
    case FoodUnit.l when v < 1:
      return amountOf(v * 1000, FoodUnit.ml);
    case FoodUnit.tsp when v >= 3:
      return amountOf(v / 3, FoodUnit.tbsp);
    case FoodUnit.g || FoodUnit.ml:
      // Nobody weighs 133 g: to the nearest 5 above 20.
      final num n = v >= 20 ? (v / 5).round() * 5 : (v < 1 ? 1 : v.round());
      return ('$n', unit);
    case _:
      return (formatQuantity(v), unit);
  }
}
