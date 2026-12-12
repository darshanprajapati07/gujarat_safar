import 'package:flutter/painting.dart';

/// Corner radius scale (spec section 8).
abstract final class AppRadius {
  static const double small = 8;
  static const double medium = 12; // buttons, inputs
  static const double large = 16; // cards, images
  static const double xl = 20;
  static const double pill = 999; // chips
  static const double bottomSheetTop = 24;

  static const BorderRadius smallBorder = BorderRadius.all(
    Radius.circular(small),
  );
  static const BorderRadius buttonBorder = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(large),
  );
  static const BorderRadius imageBorder = BorderRadius.all(
    Radius.circular(large),
  );
  static const BorderRadius xlBorder = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(pill),
  );
  static const BorderRadius bottomSheetBorder = BorderRadius.vertical(
    top: Radius.circular(bottomSheetTop),
  );
}
