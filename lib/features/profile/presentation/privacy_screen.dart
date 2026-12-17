import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> stored = <String>[
      l10n.privacyItemName,
      l10n.privacyItemSaved,
      l10n.privacyItemJourney,
      l10n.privacyItemSettings,
      l10n.privacyItemOffline,
      l10n.privacyItemCache,
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.profilePrivacy)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          Text(l10n.privacyIntro, style: AppTextStyles.bodyLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.privacyNetwork,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.privacyYouTube,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            header: true,
            child: Text(
              l10n.privacyStoredTitle,
              style: AppTextStyles.heritageH3,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final String item in stored)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.check_rounded,
                    size: AppIconSizes.medium,
                    color: AppColors.maroon,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(item, style: AppTextStyles.body)),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            header: true,
            child: Text(
              l10n.privacyAccountTitle,
              style: AppTextStyles.heritageH3,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.privacyAccountBody, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            header: true,
            child: Text(
              l10n.privacyOptionalTitle,
              style: AppTextStyles.heritageH3,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.privacyOptionalBody, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            header: true,
            child: Text(
              l10n.privacyControlTitle,
              style: AppTextStyles.heritageH3,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.privacyControlBody, style: AppTextStyles.body),
        ],
      ),
    );
  }
}
