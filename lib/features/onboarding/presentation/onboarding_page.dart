import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../onboarding_constants.dart';
import 'onboarding_page_data.dart';
import '../../../core/widgets/gs_medallion.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.data});

  final OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double medallionSize =
            (constraints.maxHeight *
                    OnboardingConstants.medallionHeightFraction)
                .clamp(
                  OnboardingConstants.medallionMinSize,
                  OnboardingConstants.medallionMaxSize,
                );

        // Scrollable + min-height keeps content centred normally, and
        // prevents overflow with large system text sizes.
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                GSMedallion(icon: data.icon, size: medallionSize),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heritageH1,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  data.body,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A thin gold ring around a Light Maroon disc, like a bangle.
/// Decorative only. This is the swap point for real photography or a
/// custom SVG illustration later.
// class _Medallion extends StatelessWidget {
//   const _Medallion({required this.icon, required this.size});
//
//   final IconData icon;
//   final double size;
//
//   @override
//   Widget build(BuildContext context) {
//     return ExcludeSemantics(
//       child: Container(
//         width: size,
//         height: size,
//         padding: const EdgeInsets.all(OnboardingConstants.medallionInset),
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           border: Border.all(color: AppColors.gold, width: 1.5),
//         ),
//         child: DecoratedBox(
//           decoration: const BoxDecoration(
//             shape: BoxShape.circle,
//             color: AppColors.lightMaroon,
//           ),
//           child: Center(
//             child: Icon(
//               icon,
//               size: size * OnboardingConstants.medallionIconFraction,
//               color: AppColors.maroon,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
