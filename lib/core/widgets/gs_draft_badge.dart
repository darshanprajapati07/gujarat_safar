import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Marks content that is not yet verified in draft mode.
class GSDraftBadge extends StatelessWidget {
  const GSDraftBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: const BoxDecoration(
          color: AppColors.lightGold,
          borderRadius: AppRadius.pillBorder,
        ),
        child: Text(
          AppLocalizations.of(context).regionDraftBadge,
          style: AppTextStyles.caption,
        ),
      ),
    );
  }
}
