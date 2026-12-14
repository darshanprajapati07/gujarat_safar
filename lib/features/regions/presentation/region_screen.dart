import '../../trips/presentation/region_trip_card.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../core/widgets/gs_draft_badge.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_loading.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/journey_entry.dart';
import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../journey/application/journey_recorder.dart';
import '../application/region_providers.dart';
import '../../offline/presentation/offline_widgets.dart';
import '../../routes/presentation/route_card.dart';

class RegionScreen extends ConsumerWidget {
  const RegionScreen({super.key, required this.region});

  final Region region;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<RegionInfo> info = ref.watch(regionInfoProvider(region));
    final bool showDrafts = ref.watch(showDraftContentProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xs,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          _RegionHeader(region: region),
          const SizedBox(height: AppSpacing.xl),
          info.when(
            loading: () => const _RegionSkeleton(),
            error: (Object error, StackTrace stackTrace) => GSEmptyState(
              icon: Icons.cloud_off_outlined,
              title: l10n.homeLoadError,
              action: OutlinedButton(
                onPressed: () => ref.invalidate(regionInfoProvider(region)),
                child: Text(l10n.homeRetry),
              ),
            ),
            // Only a region with something to see counts as explored.
            data: (RegionInfo data) => data.hasContent
                ? JourneyRecorder(
                    kind: JourneyKind.region,
                    id: region.name,
                    child: _RegionBody(info: data, showDrafts: showDrafts),
                  )
                : _RegionBody(info: data, showDrafts: showDrafts),
          ),
          // A ready-made trip from the region's places.
          if ((info.value?.hasContent ?? false) &&
              info.value!.places.isNotEmpty &&
              ContentPolicy.isVisible(
                info.value!.status,
                showDrafts: showDrafts,
              )) ...<Widget>[
            const SizedBox(height: AppSpacing.xxl),
            RegionTripCard(region: region, places: info.value!.places),
          ],
          RoutesShelf(
            region: region,
            padding: const EdgeInsets.only(top: AppSpacing.xxl),
          ),
          // Offer a pack once there is something to save (or one exists).
          if (info.value?.hasContent ?? false) ...<Widget>[
            const SizedBox(height: AppSpacing.xxl),
            OfflinePackCard(region: region),
          ],
          const SizedBox(height: AppSpacing.xxl),
          _OtherRegions(current: region),
        ],
      ),
    );
  }
}

/// Cover photo banner with gradient overlay, overline, and region name.
class _RegionHeader extends StatelessWidget {
  const _RegionHeader({required this.region});

  final Region region;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: AppRadius.cardBorder,
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.asset(
                  region.imageAssetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: AppColors.lightMaroon,
                    child: Center(
                      child: Icon(
                        Icons.landscape_rounded,
                        size: 48,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.70),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.regionOverline,
                        style: AppTextStyles.overline.copyWith(
                          color: AppColors.gold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Semantics(
                        header: true,
                        child: Text(
                          region.label(l10n),
                          style: AppTextStyles.heritageH1.copyWith(
                            color: AppColors.warmWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const GSCulturalDivider(),
      ],
    );
  }
}

class _RegionBody extends StatelessWidget {
  const _RegionBody({required this.info, required this.showDrafts});

  final RegionInfo info;
  final bool showDrafts;

  @override
  Widget build(BuildContext context) {
    final bool visible = ContentPolicy.isVisible(
      info.status,
      showDrafts: showDrafts,
    );
    if (!visible || !info.hasContent) return const _PendingCard();

    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? intro = info.intro?.resolve(Localizations.localeOf(context));
    final bool isDraft = !ContentPolicy.isPublishable(info.status);

    Widget section(String title, List<FeaturedItem> items) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: GSFeaturedSection(title: title, items: items),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (isDraft) const GSDraftBadge(),
        if (intro != null)
          Padding(
            padding: EdgeInsets.only(top: isDraft ? AppSpacing.md : 0),
            child: Text(intro, style: AppTextStyles.bodyLarge),
          ),
        if (info.places.isNotEmpty) section(l10n.catPlaces, info.places),
        if (info.crafts.isNotEmpty) section(l10n.catCrafts, info.crafts),
        if (info.artisans.isNotEmpty)
          section(l10n.regionSectionArtisans, info.artisans),
        if (info.stories.isNotEmpty)
          section(l10n.regionSectionStories, info.stories),
      ],
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppDecorations.card(),
      child: GSEmptyState(
        icon: Icons.map_outlined,
        title: l10n.exploreEmptyTitle,
        message: l10n.regionEmptyBody,
      ),
    );
  }
}

class _RegionSkeleton extends StatelessWidget {
  const _RegionSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).commonLoading,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GSLoading(height: 20),
          SizedBox(height: AppSpacing.xs),
          GSLoading(height: 20),
          SizedBox(height: AppSpacing.xs),
          GSLoading(height: 20, width: 200),
        ],
      ),
    );
  }
}

class _OtherRegions extends StatelessWidget {
  const _OtherRegions({required this.current});

  final Region current;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.regionOtherRegions, style: AppTextStyles.heritageH3),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final Region r in Region.values)
              if (r != current)
                ActionChip(
                  label: Text(r.label(l10n)),
                  onPressed: () => context.go(AppRoutes.exploreRegion(r)),
                ),
          ],
        ),
      ],
    );
  }
}
