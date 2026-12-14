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
import '../../../models/visited_place.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/journey_controller.dart';
import '../application/visited_places_controller.dart';
import '../journey_constants.dart';
import 'journey_navigation.dart';
import 'journey_map.dart';
import 'journey_actions.dart';
import 'visited_button.dart';
import 'traveller_card.dart';
import '../../../models/trip.dart';
import '../../trips/application/trips_controller.dart';
import '../../passport/application/passport_provider.dart';
import '../../../core/widgets/motifs/craft_bands.dart';

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<JourneyEntry> entries = ref.watch(journeyProvider);
    final Set<Region> explored = ref.watch(exploredRegionsProvider);
    final List<VisitedPlace> visited = ref.watch(visitedPlacesProvider);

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
          // Each tab wears a different Gujarati craft border.
          const GSCraftBand(pattern: CraftPattern.lippan, height: 12),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(l10n.homeJourneyTitle, style: AppTextStyles.heritageH1),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.journeySubtitle,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.md),
          const TravellerCard(),
          const SizedBox(height: AppSpacing.md),
          const IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: _TripsEntry()),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: _PassportEntry()),
              ],
            ),
          ),
          if (entries.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            GSSectionHeader(title: l10n.journeyContinueTitle),
            const SizedBox(height: AppSpacing.sm),
            _EntryTile(entry: entries.first, highlight: true),
          ],
          const SizedBox(height: AppSpacing.xl),
          GSSectionHeader(title: l10n.journeyRegionsTitle),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.journeyProgress(explored.length, Region.values.length),
            style: AppTextStyles.body.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppDecorations.card(),
            child: JourneyMap(
              exploredInOrder: ref.watch(exploredRegionOrderProvider),
              visitedCounts: ref.watch(visitedByRegionProvider),
              onOpen: (Region r) => context.go(AppRoutes.exploreRegion(r)),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.journeyThreadNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.xl),
          _VisitedSection(places: visited),
          const SizedBox(height: AppSpacing.xl),
          _EntrySection(
            title: l10n.journeyRecentTitle,
            entries: only(<JourneyKind>{
              JourneyKind.culture,
              JourneyKind.artisan,
              JourneyKind.story,
              JourneyKind.video,
            }),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.lightGold.withValues(alpha: 0.5),
              borderRadius: AppRadius.cardBorder,
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: AppColors.mutedBrown,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.journeyPrivacyNote,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
                if (entries.isNotEmpty)
                  TextButton(
                    onPressed: () => confirmClearJourney(context, ref),
                    child: Text(l10n.journeyClear),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _kindLabel(AppLocalizations l10n, JourneyEntry entry) =>
    journeyKindLabel(l10n, entry.kind, isPlace: entry.isPlace);

String _titleOf(BuildContext context, JourneyEntry entry) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (entry.kind == JourneyKind.region) {
    final Region? region = Region.values.asNameMap()[entry.id];
    if (region != null) return region.label(l10n);
  }
  return entry.title?.resolve(Localizations.localeOf(context)) ??
      _kindLabel(l10n, entry);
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

IconData _kindIcon(JourneyEntry e) => switch (e.kind) {
  JourneyKind.region => Icons.map_outlined,
  JourneyKind.artisan => Icons.handyman_outlined,
  JourneyKind.story => Icons.menu_book_outlined,
  JourneyKind.video => Icons.play_circle_outline_rounded,
  _ => e.isPlace ? Icons.place_outlined : Icons.palette_outlined,
};

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, this.highlight = false});

  final JourneyEntry entry;
  final bool highlight;

  Color get color => highlight ? AppColors.lightGold : AppColors.warmWhite;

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
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: highlight
                        ? AppColors.warmWhite
                        : AppColors.lightMaroon,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    highlight ? Icons.play_arrow_rounded : _kindIcon(entry),
                    size: 20,
                    color: AppColors.maroon,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _titleOf(context, entry),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        _kindLabel(l10n, entry),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: highlight ? AppColors.deepBrown : AppColors.mutedBrown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The travel diary: places the user marked "I've been here", newest first,
/// drawn as stops on a thread.
class _VisitedSection extends StatelessWidget {
  const _VisitedSection({required this.places});

  final List<VisitedPlace> places;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: l10n.journeyVisitedTitle),
        const SizedBox(height: AppSpacing.sm),
        if (places.isEmpty)
          Text(
            l10n.journeyVisitedEmpty,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          )
        else
          DecoratedBox(
            decoration: AppDecorations.card(),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < places.length; i++)
                    _VisitedStop(
                      place: places[i],
                      first: i == 0,
                      last: i == places.length - 1,
                      locale: locale,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _VisitedStop extends StatelessWidget {
  const _VisitedStop({
    required this.place,
    required this.first,
    required this.last,
    required this.locale,
  });

  final VisitedPlace place;
  final bool first;
  final bool last;
  final Locale locale;

  static const double _railWidth = 24;
  static const double _dot = 12;

  @override
  Widget build(BuildContext context) {
    final String? location = place.location?.resolve(locale);
    return InkWell(
      onTap: () => context.push(AppRoutes.cultureItem(place.id)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: _railWidth,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          width: 2,
                          color: first ? Colors.transparent : AppColors.border,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 2,
                          color: last ? Colors.transparent : AppColors.border,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: _dot,
                    height: _dot,
                    decoration: const BoxDecoration(
                      color: AppColors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      place.title.resolve(locale),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      <String>[
                        if (location != null && location.isNotEmpty) location,
                        formatVisitDate(context, place.visitedOn),
                      ].join(' · '),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A square tile: icon, title, one line under it.
class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent = AppColors.maroon,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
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
                Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.lightGold,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: accent),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: AppColors.mutedBrown,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(title, style: AppTextStyles.title),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The way into the trip planner, with the latest trip.
class _TripsEntry extends ConsumerWidget {
  const _TripsEntry();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Trip> trips = ref.watch(tripsProvider);
    return _QuickTile(
      icon: Icons.luggage_outlined,
      title: trips.isEmpty
          ? l10n.tripsTitle
          : '${l10n.tripsTitle} (${trips.length})',
      subtitle: trips.isEmpty
          ? l10n.tripsSubtitle
          : '${trips.first.title} · ${l10n.tripStops(trips.first.stopCount)}',
      onTap: () => context.push(AppRoutes.trips),
    );
  }
}

/// The way into the craft passport, with the number of stamps.
class _PassportEntry extends ConsumerWidget {
  const _PassportEntry();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int stamps = ref.watch(passportProvider).stampCount;
    return _QuickTile(
      icon: Icons.auto_awesome_outlined,
      accent: AppColors.terracotta,
      title: l10n.passportTitle,
      subtitle: stamps == 0
          ? l10n.passportEntrySubtitle
          : l10n.passportStamps(stamps),
      onTap: () => context.push(AppRoutes.passport),
    );
  }
}
