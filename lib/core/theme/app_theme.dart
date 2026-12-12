import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_icons.dart';
import 'app_radius.dart';
import 'app_text_styles.dart';
import 'components/app_button_styles.dart';
import 'components/app_card_theme.dart';
import 'components/app_chip_theme.dart';
import 'components/app_input_theme.dart';
import 'components/app_navigation_theme.dart';

/// Central Material 3 theme. Component styling lives in `components/`.
abstract final class AppTheme {
  static ThemeData get light {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.maroon,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.maroon,
          onPrimary: AppColors.cream,
          primaryContainer: AppColors.lightMaroon,
          onPrimaryContainer: AppColors.darkMaroon,
          secondary: AppColors.gold,
          onSecondary: AppColors.deepBrown,
          secondaryContainer: AppColors.lightGold,
          onSecondaryContainer: AppColors.deepBrown,
          tertiary: AppColors.green,
          error: AppColors.error,
          onError: Colors.white,
          surface: AppColors.warmWhite,
          onSurface: AppColors.deepBrown,
          onSurfaceVariant: AppColors.mutedBrown,
          outline: AppColors.mutedBrown,
          outlineVariant: AppColors.border,
          surfaceTint: Colors.transparent,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      fontFamily: AppFontFamilies.sansGujarati,
      fontFamilyFallback: AppFontFamilies.fallback,
      textTheme: AppTextStyles.textTheme,
      iconTheme: const IconThemeData(
        color: AppColors.deepBrown,
        size: AppIconSizes.standard,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.deepBrown,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.title,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: AppButtonStyles.primary),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: AppButtonStyles.secondary,
      ),
      textButtonTheme: TextButtonThemeData(style: AppButtonStyles.text),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.deepBrown,
          minimumSize: const Size.square(AppIconSizes.minTapTarget),
        ),
      ),
      cardTheme: AppCardTheme.data,
      chipTheme: AppChipTheme.data,
      inputDecorationTheme: AppInputTheme.data,
      navigationBarTheme: AppNavigationTheme.bar,
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.warmWhite,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.mutedBrown,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.bottomSheetBorder,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepBrown,
        contentTextStyle: AppTextStyles.body.copyWith(color: AppColors.cream),
        actionTextColor: AppColors.gold,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorder,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.maroon,
        linearTrackColor: AppColors.lightMaroon,
      ),
    );
  }
}
