import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Button styles (spec section 12).
/// Height is a *minimum* of 48 so buttons can grow with large text sizes.
///
/// Primary   -> FilledButton (theme default)
/// Secondary -> OutlinedButton (theme default)
/// Gold CTA  -> FilledButton(style: AppButtonStyles.gold), use sparingly
abstract final class AppButtonStyles {
  static const double height = 48;
  static const Size _minimumSize = Size(64, height);
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
  );
  static const RoundedRectangleBorder _shape = RoundedRectangleBorder(
    borderRadius: AppRadius.buttonBorder,
  );

  static final ButtonStyle primary = FilledButton.styleFrom(
    backgroundColor: AppColors.maroon,
    foregroundColor: AppColors.cream,
    disabledBackgroundColor: AppColors.border,
    disabledForegroundColor: AppColors.mutedBrown,
    minimumSize: _minimumSize,
    padding: _padding,
    shape: _shape,
    elevation: 0,
    textStyle: AppTextStyles.button,
  );

  static final ButtonStyle secondary =
      OutlinedButton.styleFrom(
        foregroundColor: AppColors.maroon,
        disabledForegroundColor: AppColors.mutedBrown,
        minimumSize: _minimumSize,
        padding: _padding,
        shape: _shape,
        textStyle: AppTextStyles.button,
      ).copyWith(
        side: WidgetStateProperty.resolveWith<BorderSide>(
          (Set<WidgetState> states) => BorderSide(
            color: states.contains(WidgetState.disabled)
                ? AppColors.border
                : AppColors.maroon,
            width: 1.5,
          ),
        ),
      );

  static final ButtonStyle gold = FilledButton.styleFrom(
    backgroundColor: AppColors.gold,
    foregroundColor: AppColors.deepBrown,
    disabledBackgroundColor: AppColors.border,
    disabledForegroundColor: AppColors.mutedBrown,
    minimumSize: _minimumSize,
    padding: _padding,
    shape: _shape,
    elevation: 0,
    textStyle: AppTextStyles.button,
  );

  static final ButtonStyle text = TextButton.styleFrom(
    foregroundColor: AppColors.maroon,
    disabledForegroundColor: AppColors.mutedBrown,
    minimumSize: _minimumSize,
    padding: _padding,
    shape: _shape,
    textStyle: AppTextStyles.button,
  );
}
