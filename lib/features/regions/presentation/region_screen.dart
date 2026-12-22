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
import '../../../core/widgets/gs_references.dart';
import '../../../core/widgets/motifs/craft_bands.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../models/journey_entry.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../journey/application/journey_recorder.dart';
import '../application/region_content.dart';
import '../application/region_providers.dart';
import 'region_widgets.dart';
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
    final RegionContent content =
        ref.watch(regionContentProvider(region)).value ??
        const <RegionShelf, List<RegionThing>>{};
    final RegionInfo? data = info.value;
    final bool profileVisible =
        data != null &&
        data.hasProfile &&
        ContentPolicy.isVisible(data.status, showDrafts: showDrafts);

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
          _RegionHeader(
            region: region,
            tagline: profileVisible ? data.tagline : null,
          ),
          const SizedBox(height: AppSpacing.md),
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
            data: (RegionInfo data) => (data.hasContent || content.isNotEmpty)
                ? JourneyRecorder(
                    kind: JourneyKind.region,
                    id: region.name,
                    child: RegionBody(
                      info: data,
                      showDrafts: showDrafts,
                      content: content,
                    ),
                  )
                : RegionBody(
                    info: data,
                    showDrafts: showDrafts,
                    content: content,
                  ),
          ),
          // A ready-made trip: the places the region page lists, else every
          // published place of the region.
          if (_tripPlaces(data, content, showDrafts)
              case final List<FeaturedItem> places
              when places.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xxl),
            RegionTripCard(region: region, places: places),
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
          if (profileVisible && data.references.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xxl),
            GSReferences(references: data.references),
          ],
          const SizedBox(height: AppSpacing.xxl),
          _OtherRegions(current: region),
        ],
      ),
    );
  }
}

List<FeaturedItem> _tripPlaces(
  RegionInfo? info,
  RegionContent content,
  bool showDrafts,
) {
  if (info != null &&
      info.places.isNotEmpty &&
      ContentPolicy.isVisible(info.status, showDrafts: showDrafts)) {
    return info.places;
  }
  return <FeaturedItem>[
    for (final RegionThing p
        in content[RegionShelf.places] ?? const <RegionThing>[])
      FeaturedItem(
        id: p.id,
        title: p.title,
        subtitle: p.where,
        imageUrl: p.image,
        kind: FeaturedKind.culture,
      ),
  ];
}

/// Cover photo banner with gradient overlay, overline, and region name.
class _RegionHeader extends StatelessWidget {
  const _RegionHeader({required this.region, this.tagline});

  final Region region;
  final LocalizedText? tagline;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: AppRadius.cardBorder,
          child: SizedBox(
            height: 190,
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
                      if (tagline case final LocalizedText t)
                        Text(
                          t.resolve(Localizations.localeOf(context)),
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
          child: GSCraftBand(pattern: regionBand(region), height: 12),
        ),
      ],
    );
  }
}

/// The region's profile, the app's content from it, then the facts.
class RegionBody extends StatefulWidget {
  const RegionBody({
    super.key,
    required this.info,
    required this.showDrafts,
    required this.content,
  });

  final RegionInfo info;
  final bool showDrafts;
  final RegionContent content;

  @override
  State<RegionBody> createState() => _RegionBodyState();
}

class _RegionBodyState extends State<RegionBody> {
  int? _district;
  final Map<String, GlobalKey> _keys = <String, GlobalKey>{};

  GlobalKey _key(String name) => _keys.putIfAbsent(name, GlobalKey.new);

  void _jump(String name) {
    final BuildContext? c = _keys[name]?.currentContext;
    if (c != null) {
      Scrollable.ensureVisible(
        c,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final RegionInfo info = widget.info;
    final Color ink = regionInk(info.region);
    final bool visible = ContentPolicy.isVisible(
      info.status,
      showDrafts: widget.showDrafts,
    );
    final bool profile = visible && info.hasContent;
    if (!profile && widget.content.isEmpty) return const _PendingCard();
    final bool isDraft = profile && !ContentPolicy.isPublishable(info.status);
    final List<RegionDistrict> mapped = profile
        ? info.districts.where((RegionDistrict d) => d.onMap).toList()
        : const <RegionDistrict>[];

    // (key, title, body)
    final List<(String, String, Widget)> parts = <(String, String, Widget)>[
      if (profile && info.land.isNotEmpty ||
          profile && info.rivers.isNotEmpty ||
          profile && info.nature.isNotEmpty)
        (
          'land',
          l10n.regionLandTitle,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              RegionParas(paras: info.land),
              if (info.rivers.isNotEmpty) ...<Widget>[
                Text(l10n.regionRiversTitle, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    for (final LocalizedText r in info.rivers)
                      Chip(
                        avatar: Icon(
                          Icons.water_outlined,
                          size: 16,
                          color: ink,
                        ),
                        label: Text(r.resolve(locale)),
                        backgroundColor: AppColors.warmWhite,
                        side: const BorderSide(color: AppColors.border),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (info.nature.isNotEmpty) ...<Widget>[
                Text(l10n.regionNatureTitle, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.xs),
                RegionBullets(
                  items: info.nature,
                  icon: Icons.eco_outlined,
                  ink: ink,
                ),
              ],
            ],
          ),
        ),
      if (profile && info.history.isNotEmpty)
        (
          'history',
          l10n.regionHistoryTitle,
          RegionTimeline(steps: info.history, ink: ink),
        ),
      if (profile && info.speech.isNotEmpty)
        ('speech', l10n.regionSpeechTitle, RegionParas(paras: info.speech)),
      if (profile && info.districts.isNotEmpty)
        (
          'districts',
          l10n.regionDistrictsTitle,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (mapped.length >= 2) ...<Widget>[
                RegionMap(
                  districts: mapped,
                  ink: ink,
                  chosen: _district,
                  onPick: (int i) => setState(() => _district = i),
                ),
                if (_district case final int i when i < mapped.length)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: RegionDistrictCard(
                      district: mapped[i],
                      ink: ink,
                      chosen: true,
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
              for (final RegionDistrict d in info.districts)
                RegionDistrictCard(
                  district: d,
                  ink: ink,
                  onTap: d.onMap
                      ? () => setState(() => _district = mapped.indexOf(d))
                      : null,
                ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Text(
                  l10n.regionCensusNote,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            ],
          ),
        ),
      if (widget.content.isNotEmpty)
        (
          'app',
          l10n.regionInAppTitle(info.region.label(l10n)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final MapEntry<RegionShelf, List<RegionThing>> e
                  in widget.content.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: RegionShelfRow(
                    shelf: e.key,
                    things: e.value,
                    ink: ink,
                  ),
                ),
            ],
          ),
        ),
      if (profile && info.facts.isNotEmpty)
        (
          'facts',
          l10n.regionFactsTitle,
          RegionFacts(facts: info.facts, ink: ink),
        ),
    ];

    Widget section(String title, List<FeaturedItem> items) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: GSFeaturedSection(title: title, items: items),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (isDraft) ...<Widget>[
          const GSDraftBadge(),
          const SizedBox(height: AppSpacing.md),
        ],
        if (profile) RegionFigures(info: info, ink: ink),
        if (parts.length >= 3) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final (String k, String title, Widget _) in parts)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: ActionChip(
                      label: Text(title),
                      onPressed: () => _jump(k),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (profile && info.intro != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text(info.intro!.resolve(locale), style: AppTextStyles.bodyLarge),
        ],
        if (profile && info.grouping != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: AppDecorations.card(color: AppColors.lightMaroon),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.map_outlined, size: 20, color: ink),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.regionGroupingTitle,
                        style: AppTextStyles.title,
                      ),
                      Text(
                        info.grouping!.resolve(locale),
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        for (final (String k, String title, Widget child) in parts) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          const GSCulturalDivider(),
          const SizedBox(height: AppSpacing.md),
          KeyedSubtree(
            key: _key(k),
            child: RegionHeading(title: title, ink: ink),
          ),
          child,
        ],
        if (profile && info.places.isNotEmpty && widget.content.isEmpty)
          section(l10n.catPlaces, info.places),
        if (profile && info.crafts.isNotEmpty && widget.content.isEmpty)
          section(l10n.catCrafts, info.crafts),
        if (profile && info.stories.isNotEmpty)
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
