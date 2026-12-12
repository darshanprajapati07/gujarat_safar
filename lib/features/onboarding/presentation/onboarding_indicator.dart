import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../onboarding_constants.dart';

/// Page dots. The active dot is wider, so position isn't shown by colour
/// alone; screen readers hear "page X of Y".
class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    super.key,
    required this.count,
    required this.current,
  });

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final Duration duration = AppMotion.resolve(context, AppMotion.fast);

    return Semantics(
      label: AppLocalizations.of(context).onboardingPageOf(current + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < count; i++)
            AnimatedContainer(
              duration: duration,
              curve: AppMotion.curve,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              width: i == current
                  ? OnboardingConstants.dotActiveWidth
                  : OnboardingConstants.dotSize,
              height: OnboardingConstants.dotSize,
              decoration: BoxDecoration(
                color: i == current ? AppColors.maroon : AppColors.border,
                borderRadius: AppRadius.pillBorder,
              ),
            ),
        ],
      ),
    );
  }
}
