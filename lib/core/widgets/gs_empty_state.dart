import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'gs_medallion.dart';

/// Icon, title, optional message and optional action. Callers add padding.
class GSEmptyState extends StatelessWidget {
  const GSEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.iconSize = 88,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final String? text = message;
    final Widget? button = action;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        GSMedallion(icon: icon, size: iconSize),
        const SizedBox(height: AppSpacing.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.heritageH3,
        ),
        if (text != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
        ],
        if (button != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          button,
        ],
      ],
    );
  }
}
