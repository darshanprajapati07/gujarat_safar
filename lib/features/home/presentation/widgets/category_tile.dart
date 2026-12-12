import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.imageAssetPath,
  });

  static const double _discSize = 66;

  final IconData icon;
  final String label;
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
              color: AppColors.maroon,
            ),
          )
        : Icon(
            icon,
            size: AppIconSizes.large,
            color: AppColors.maroon,
          );

    return InkWell(
      borderRadius: AppRadius.buttonBorder,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Column(
          children: <Widget>[
            Container(
              width: _discSize,
              height: _discSize,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightMaroon,
                ),
                child: Center(child: iconWidget),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
