import 'package:flutter/material.dart';

/// Gujarat Safar base palette (spec section 5).
/// Reference these tokens everywhere; never hard-code hex values in widgets.
abstract final class AppColors {
  // Brand
  static const Color maroon = Color(0xFF8B1E2D);
  static const Color darkMaroon = Color(0xFF681521);
  static const Color terracotta = Color(0xFFD66A2C);
  static const Color gold = Color(0xFFD4A72C);
  static const Color green = Color(0xFF236B55);
  static const Color blue = Color(0xFF24527A);

  // Surfaces
  static const Color cream = Color(0xFFFFF8E8);
  static const Color warmWhite = Color(0xFFFFFDF7);
  static const Color lightMaroon = Color(0xFFF6E8EA);
  static const Color lightGold = Color(0xFFFAF1D8);

  // Text & lines
  static const Color deepBrown = Color(0xFF3B2922);
  static const Color mutedBrown = Color(0xFF806B61);
  static const Color border = Color(0xFFE8D8C4);

  // Semantic (NOT in the original spec palette; added in Phase 1)
  static const Color error = Color(0xFFB3261E);
}
