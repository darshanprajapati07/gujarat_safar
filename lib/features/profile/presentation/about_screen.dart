import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../l10n/app_localizations.dart';
import '../application/app_version_provider.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? version = ref.watch(appVersionProvider).asData?.value;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.profileAbout)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(l10n.appName, style: AppTextStyles.heritageDisplay),
          ),
          if (version != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.aboutVersion(version),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const GSCulturalDivider(),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.aboutPurpose, style: AppTextStyles.bodyLarge),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.aboutMission,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
        ],
      ),
    );
  }
}
