import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_icons.dart';
import '../app_text_styles.dart';

/// Bottom navigation (spec section 15): 70 px, Maroon when selected on a
/// Light Maroon indicator, Muted Brown otherwise. Labels always visible.
/// A later GSBottomNavigation adds the top shadow (AppShadows.bottomBar)
/// and the extra emphasis on the Journey tab.
abstract final class AppNavigationTheme {
  static const double height = 70;

  static final NavigationBarThemeData bar = NavigationBarThemeData(
    height: height,
    backgroundColor: AppColors.warmWhite,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    elevation: 0,
    indicatorColor: AppColors.lightMaroon,
    indicatorShape: const StadiumBorder(),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
      (Set<WidgetState> states) => IconThemeData(
        size: AppIconSizes.standard,
        color: states.contains(WidgetState.selected)
            ? AppColors.maroon
            : AppColors.mutedBrown,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
      (Set<WidgetState> states) => AppTextStyles.caption.copyWith(
        color: states.contains(WidgetState.selected)
            ? AppColors.maroon
            : AppColors.mutedBrown,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w600
            : FontWeight.w500,
      ),
    ),
  );
}
