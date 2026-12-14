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
import '../../auth/application/auth_controller.dart';
import '../../trips/presentation/trip_helpers.dart';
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
    final bool signedIn = ref.watch(currentUserProvider) != null;

    // Pages (not regions), newest first. The newest is "continue"; the rest
    // are the recent list, so nothing shows twice.
    final List<JourneyEntry> pages = entries
        .where((JourneyEntry e) => e.kind != JourneyKind.region)
        .toList();
    final JourneyEntry? last = pages.isEmpty ? null : pages.first;
    final List<JourneyEntry> recent = pages
        .skip(1)
        .take(JourneyConstants.maxListed)
        .toList();
    final bool isNew = entries.isEmpty && visited.isEmpty;
    final Region? nextRegion = Region.values
        .where((Region r) => !explored.contains(r))
        .firstOrNull;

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
          if (isNew) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const _StartCard(),
          ],
          if (last != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            GSSectionHeader(title: l10n.journeyContinueTitle),
            const SizedBox(height: AppSpacing.sm),
            _EntryTile(entry: last, highlight: true),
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
          if (nextRegion != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _NextRegion(region: nextRegion),
          ],
          const SizedBox(height: AppSpacing.xl),
          _VisitedSection(places: visited),
          const SizedBox(height: AppSpacing.xl),
          _EntrySection(title: l10n.journeyRecentTitle, entries: recent),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.lightGold.withValues(alpha: 0.5),
              borderRadius: AppRadius.cardBorder,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  signedIn
                      ? Icons.cloud_done_outlined
                      : Icons.lock_outline_rounded,
                  size: 18,
                  color: AppColors.mutedBrown,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    signedIn
                        ? l10n.journeyPrivacyBackedUp
                        : l10n.journeyPrivacyNote,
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

/// How many rows a list shows before "Show all".
const int _shortList = 5;

/// "Today", "Yesterday", "3 days ago", or the date.
String journeyWhen(BuildContext context, DateTime when, DateTime now) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final int days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(when.year, when.month, when.day)).inDays;
  if (days <= 0) return l10n.journeyToday;
  if (days == 1) return l10n.journeyYesterday;
  if (days < 7) return l10n.journeyDaysAgo(days);
  return formatVisitDate(context, when);
}

/// A "Show all (12)" / "Show less" toggle.
class _ShowAll extends StatelessWidget {
  const _ShowAll({
    required this.expanded,
    required this.total,
    required this.onTap,
  });

  final bool expanded;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(
          expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
        ),
        label: Text(
          expanded ? l10n.journeyShowLess : l10n.journeyShowAll(total),
        ),
      ),
    );
  }
}

class _EntrySection extends StatefulWidget {
  const _EntrySection({required this.title, required this.entries});

  final String title;
  final List<JourneyEntry> entries;

  @override
  State<_EntrySection> createState() => _EntrySectionState();
}

class _EntrySectionState extends State<_EntrySection> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final List<JourneyEntry> entries = widget.entries;
    final List<JourneyEntry> shown = _all
        ? entries
        : entries.take(_shortList).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: widget.title),
        const SizedBox(height: AppSpacing.sm),
        if (entries.isEmpty)
          Text(
            AppLocalizations.of(context).journeyEmptySection,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          )
        else ...<Widget>[
          for (final JourneyEntry e in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _EntryTile(entry: e),
            ),
          if (entries.length > _shortList)
            _ShowAll(
              expanded: _all,
              total: entries.length,
              onTap: () => setState(() => _all = !_all),
            ),
        ],
      ],
    );
  }
}

/// For someone who hasn't opened anything yet: what this tab is for, and
/// one button to begin.
class _StartCard extends StatelessWidget {
  const _StartCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget step(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: AppColors.terracotta),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(color: AppColors.lightGold),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.journeyStartTitle, style: AppTextStyles.heritageH3),
          const SizedBox(height: AppSpacing.sm),
          step(Icons.map_outlined, l10n.journeyStartStep1),
          step(Icons.where_to_vote_outlined, l10n.journeyStartStep2),
          step(Icons.luggage_outlined, l10n.journeyStartStep3),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            onPressed: () => context.go(AppRoutes.explore),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              backgroundColor: AppColors.maroon,
              foregroundColor: AppColors.warmWhite,
            ),
            icon: const Icon(Icons.explore_outlined, size: 18),
            label: Text(l10n.journeyStartButton),
          ),
        ],
      ),
    );
  }
}

/// The next region not yet explored, one tap away.
class _NextRegion extends StatelessWidget {
  const _NextRegion({required this.region});

  final Region region;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: () => context.go(AppRoutes.exploreRegion(region)),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(46),
        foregroundColor: AppColors.maroon,
        side: const BorderSide(color: AppColors.maroon),
      ),
      icon: const Icon(Icons.near_me_outlined, size: 18),
      label: Text(l10n.journeyNextRegion(region.label(l10n))),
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
                        '${_kindLabel(l10n, entry)} · '
                        '${journeyWhen(context, entry.visitedAt, DateTime.now())}',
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
class _VisitedSection extends StatefulWidget {
  const _VisitedSection({required this.places});

  final List<VisitedPlace> places;

  @override
  State<_VisitedSection> createState() => _VisitedSectionState();
}

class _VisitedSectionState extends State<_VisitedSection> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final List<VisitedPlace> all = widget.places;
    final List<VisitedPlace> places = _all
        ? all
        : all.take(_shortList).toList();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: l10n.journeyVisitedTitle),
        if (all.isNotEmpty)
          Text(
            l10n.journeyVisitedCount(all.length),
            style: AppTextStyles.body.copyWith(color: AppColors.maroon),
          ),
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
        if (all.length > _shortList)
          _ShowAll(
            expanded: _all,
            total: all.length,
            onTap: () => setState(() => _all = !_all),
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
    final DateTime today = DateTime.now();
    // An ongoing trip first, then the soonest upcoming one, then the latest.
    Trip? pick;
    int best = 1 << 30;
    for (final Trip t in trips) {
      final (TripPhase phase, int n) = tripPhase(t, today);
      final int rank = switch (phase) {
        TripPhase.ongoing => -1,
        TripPhase.upcoming => n,
        _ => 1 << 29,
      };
      if (rank < best) {
        best = rank;
        pick = t;
      }
    }
    final Trip? shown = pick;
    final String? phase = shown == null
        ? null
        : tripPhaseLabel(l10n, shown, today);
    return _QuickTile(
      icon: Icons.luggage_outlined,
      title: trips.isEmpty
          ? l10n.tripsTitle
          : '${l10n.tripsTitle} (${trips.length})',
      subtitle: shown == null
          ? l10n.tripsSubtitle
          : '${shown.title} · ${phase ?? l10n.tripStops(shown.stopCount)}',
      onTap: () => trips.length == 1
          ? context.push(AppRoutes.tripItem(trips.single.id))
          : context.push(AppRoutes.trips),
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
