import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_icons.dart';
import '../app_text_styles.dart';

/// Chips (spec section 13): pill shape, ~32 px tall (the Material 3 default),
/// Light Maroon background, Maroon text. Selected = Maroon fill with Cream
/// text *and* a checkmark, so selection is never shown by colour alone.
abstract final class AppChipTheme {
  static final TextStyle _label = AppTextStyles.bodySmall.copyWith(
    fontWeight: FontWeight.w500,
  );

  static final ChipThemeData data = ChipThemeData(
    backgroundColor: AppColors.lightMaroon,
    selectedColor: AppColors.maroon,
    disabledColor: AppColors.border,
    checkmarkColor: AppColors.cream,
    side: BorderSide.none,
    shape: const StadiumBorder(),
    // The colour (not the whole style) is state-dependent: RawChip resolves
    // `labelStyle.color` as a WidgetStateColor, but drops a
    // WidgetStateTextStyle's per-state colour, which left labels pale.
    labelStyle: _label.copyWith(
      color: WidgetStateColor.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppColors.cream
            : AppColors.maroon,
      ),
    ),
    secondaryLabelStyle: _label.copyWith(color: AppColors.cream),
    iconTheme: const IconThemeData(
      size: AppIconSizes.medium,
      color: AppColors.maroon,
    ),
  );
}
