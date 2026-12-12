import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_shadows.dart';

/// Reusable decorations. Later GSCard-style widgets are built on these.
abstract final class AppDecorations {
  /// Default card (spec section 11): Warm White, 1 px border, 16 px radius,
  /// very soft shadow. Padding is applied by the widget, not here.
  static BoxDecoration card({
    Color color = AppColors.warmWhite,
    List<BoxShadow> shadows = AppShadows.card,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: AppRadius.cardBorder,
      border: Border.all(color: AppColors.border),
      boxShadow: shadows,
    );
  }
}
