import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/journey_entry.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/journey_controller.dart';
import '../journey_constants.dart';
import 'journey_navigation.dart';
import 'journey_thread.dart';
import 'journey_actions.dart';

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<JourneyEntry> entries = ref.watch(journeyProvider);
    final Set<Region> explored = ref.watch(exploredRegionsProvider);

    List<JourneyEntry> only(Set<JourneyKind> kinds) => entries
        .where((JourneyEntry e) => kinds.contains(e.kind))
        .take(JourneyConstants.maxListed)
        .toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(l10n.homeJourneyTitle, style: AppTextStyles.heritageH1),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.journeySubtitle,
            style:
            AppTextStyles.bodyLarge.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.journeyProgress(explored.length, Region.values.length),
            style: AppTextStyles.title.copyWith(color: AppColors.maroon),
          ),
          if (entries.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            GSSectionHeader(title: l10n.journeyContinueTitle),
            const SizedBox(height: AppSpacing.sm),
            _EntryTile(entry: entries.first, color: AppColors.lightGold),
          ],
          const SizedBox(height: AppSpacing.xxl),
          GSSectionHeader(title: l10n.journeyRegionsTitle),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppDecorations.card(),
            child: Material(
              type: MaterialType.transparency,
              child: JourneyThread(
                explored: explored,
                onOpen: (Region r) => context.go(AppRoutes.exploreRegion(r)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.journeyThreadNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _EntrySection(
            title: l10n.journeyCultureArtisans,
            entries: only(<JourneyKind>{
              JourneyKind.culture,
              JourneyKind.artisan,
            }),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _EntrySection(
            title: l10n.journeyStoriesVideos,
            entries: only(<JourneyKind>{
              JourneyKind.story,
              JourneyKind.video,
            }),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.journeyPrivacyNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          if (entries.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: () => confirmClearJourney(context, ref),
                child: Text(l10n.journeyClear),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _kindLabel(AppLocalizations l10n, JourneyKind kind) => switch (kind) {
  JourneyKind.region => l10n.regionOverline,
  JourneyKind.culture => l10n.journeyKindCulture,
  JourneyKind.artisan => l10n.artisanOverline,
  JourneyKind.story => l10n.storyOverline,
  JourneyKind.video => l10n.videoOverline,
};

String _titleOf(BuildContext context, JourneyEntry entry) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (entry.kind == JourneyKind.region) {
    final Region? region = Region.values.asNameMap()[entry.id];
    if (region != null) return region.label(l10n);
  }
  return entry.title?.resolve(Localizations.localeOf(context)) ??
      _kindLabel(l10n, entry.kind);
}

class _EntrySection extends StatelessWidget {
  const _EntrySection({required this.title, required this.entries});

  final String title;
  final List<JourneyEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: title),
        const SizedBox(height: AppSpacing.sm),
        if (entries.isEmpty)
          Text(
            AppLocalizations.of(context).journeyEmptySection,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          )
        else
          for (final JourneyEntry e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _EntryTile(entry: e),
            ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, this.color = AppColors.warmWhite});

  final JourneyEntry entry;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: AppDecorations.card(color: color),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => openJourneyEntry(context, entry),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _titleOf(context, entry),
                        style: AppTextStyles.body
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        _kindLabel(l10n, entry.kind),
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.mutedBrown),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: color == AppColors.lightGold
                      ? AppColors.deepBrown
                      : AppColors.mutedBrown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}