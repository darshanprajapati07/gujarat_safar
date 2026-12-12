import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_radius.dart';

/// Material `Card` in brand style. It has no elevation on purpose: shadows
/// come from AppShadows via AppDecorations.card(), so there is one shadow
/// language across the app.
abstract final class AppCardTheme {
  static const CardThemeData data = CardThemeData(
    color: AppColors.warmWhite,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.cardBorder,
      side: BorderSide(color: AppColors.border),
    ),
  );
}
