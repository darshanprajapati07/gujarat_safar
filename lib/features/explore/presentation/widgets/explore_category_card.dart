import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../explore_constants.dart';

/// Large category tile: an accent-tinted disc with the icon/image, then the label.
class ExploreCategoryCard extends StatelessWidget {
  const ExploreCategoryCard({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
    this.imageAssetPath,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;
  final String? imageAssetPath;

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = imageAssetPath != null
        ? Image.asset(
            imageAssetPath!,
            width: 42,
            height: 42,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              icon,
              size: AppIconSizes.large,
              color: accent,
            ),
          )
        : Icon(
            icon,
            size: AppIconSizes.large,
            color: accent,
          );

    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: AppDecorations.card(),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.cardBorder,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: ExploreConstants.categoryDiscSize,
                    height: ExploreConstants.categoryDiscSize,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.6),
                        width: 1.5,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.14),
                      ),
                      child: Center(child: iconWidget),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    label,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
