import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Text fields. The resting border uses Muted Brown rather than the decorative
/// #E8D8C4, because a field boundary needs about 3:1 contrast to be findable.
abstract final class AppInputTheme {
  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.buttonBorder,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static final InputDecorationTheme data = InputDecorationTheme(
    filled: true,
    fillColor: AppColors.warmWhite,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm + 2, // 14, keeps the field >= 48 px tall
    ),
    border: _border(AppColors.mutedBrown),
    enabledBorder: _border(AppColors.mutedBrown),
    focusedBorder: _border(AppColors.maroon, width: 1.5),
    errorBorder: _border(AppColors.error),
    focusedErrorBorder: _border(AppColors.error, width: 1.5),
    disabledBorder: _border(AppColors.border),
    hintStyle: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
    labelStyle: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
    floatingLabelStyle: AppTextStyles.bodySmall.copyWith(
      color: AppColors.maroon,
      fontWeight: FontWeight.w600,
    ),
    helperStyle: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
    errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
    prefixIconColor: AppColors.mutedBrown,
    suffixIconColor: AppColors.mutedBrown,
  );
}
