import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../journey/presentation/journey_actions.dart';
import '../application/locale_controller.dart';
import 'widgets/profile_row.dart';
import '../../../services/analytics/analytics_consent_controller.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../shop/data/sample_shop.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String code = ref.watch(localeProvider).languageCode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.profileSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xs,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(l10n.settingsLanguage, style: AppTextStyles.heritageH3),
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<String>(
            segments: <ButtonSegment<String>>[
              ButtonSegment<String>(
                value: 'gu',
                label: Text(l10n.languageGujarati),
              ),
              ButtonSegment<String>(
                value: 'en',
                label: Text(l10n.languageEnglish),
              ),
            ],
            selected: <String>{code},
            onSelectionChanged: (Set<String> selection) =>
                ref.read(localeProvider.notifier).set(Locale(selection.first)),
          ),
          const SizedBox(height: AppSpacing.xxl),
          ProfileGroup(
            rows: <Widget>[
              ProfileRow(
                icon: Icons.replay_rounded,
                title: l10n.settingsReplayOnboarding,
                // Pushed above Profile, so back returns here.
                onTap: () => context.push(AppRoutes.onboarding),
              ),
              ProfileRow(
                icon: Icons.delete_outline_rounded,
                title: l10n.journeyClear,
                onTap: () => confirmClearJourney(context, ref),
              ),
            ],
          ),
          if (sampleBuild) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.science_outlined),
              title: Text(l10n.shopSampleMode),
              subtitle: Text(l10n.shopSampleModeHelp),
              value: ref.watch(sampleModeProvider),
              onChanged: (bool v) =>
                  ref.read(sampleModeProvider.notifier).set(v),
            ),
          ],
          if (ref.watch(firebaseAvailableProvider)) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsAnalytics),
              subtitle: Text(l10n.settingsAnalyticsHelp),
              value: ref.watch(analyticsConsentProvider) == true,
              onChanged: (bool value) =>
                  ref.read(analyticsConsentProvider.notifier).set(value),
            ),
          ],
        ],
      ),
    );
  }
}
