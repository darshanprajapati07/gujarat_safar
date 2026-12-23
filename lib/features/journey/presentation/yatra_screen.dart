import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/festival_event.dart';
import '../../../models/region.dart';
import '../../../models/trip.dart';
import '../../../models/visited_place.dart';
import '../../auth/application/auth_controller.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../festivals/application/festival_providers.dart';
import '../../festivals/domain/festival.dart';
import '../../festivals/presentation/festival_widgets.dart';
import '../../events/application/events_providers.dart';
import '../../passport/application/passport_provider.dart';
import '../../passport/domain/passport.dart';
import '../../routes/presentation/route_card.dart';
import '../../trips/application/trips_controller.dart';
import '../../trips/presentation/trip_helpers.dart';
import '../../trips/presentation/trips_screen.dart';
import '../application/visited_places_controller.dart';
import '../application/want_to_go_controller.dart';
import '../application/yatra_diary_controller.dart';
import 'journey_map.dart';
import 'visited_button.dart';
import 'yatra_art.dart';
import 'yatra_diary_sheet.dart';
import 'yatra_tools.dart';

/// How many rows a list shows before "Show all".
const int _shortList = 4;

/// The Yatra tab: plan a trip across Gujarat and keep the travels.
///
/// From the top: the painted scene, the next trip, my trips, ready-made
/// yatras, fairs and festivals this month and next, the places the user
/// wants to go to, and the places they have been to, with their diary and
/// passport.
class YatraScreen extends ConsumerWidget {
  const YatraScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool signedIn = ref.watch(currentUserProvider) != null;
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
          const GSCraftBand(pattern: CraftPattern.lippan, height: 12),
          const SizedBox(height: AppSpacing.md),
          const _Hero(),
          const YatraToday(),
          const SizedBox(height: AppSpacing.md),
          const _NextTrip(),
          const SizedBox(height: AppSpacing.md),
          const YatraToolsRow(),
          const SizedBox(height: AppSpacing.xl),
          const _MyTrips(),
          const RoutesShelf(padding: EdgeInsets.only(top: AppSpacing.xl)),
          const _ThisMonth(),
          const SizedBox(height: AppSpacing.xl),
          const _WantToGo(),
          const SizedBox(height: AppSpacing.xl),
          const _BeenThere(),
          const SizedBox(height: AppSpacing.xl),
          const RemindersTile(),
          const SizedBox(height: AppSpacing.md),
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
                    signedIn ? l10n.yatraPrivacyBackedUp : l10n.yatraPrivacy,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A soft dark edge under the hero's words, so they stay readable over any
/// part of the painted sky.
const List<Shadow> _shade = <Shadow>[
  Shadow(color: Color(0xCC2A0E14), blurRadius: 6),
];

/// The painted dusk scene under a toran, with the tab's name.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ClipRRect(
      borderRadius: AppRadius.cardBorder,
      child: Stack(
        children: <Widget>[
          const GSYatraScene(height: 176),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GSToran(height: 26),
          ),
          Positioned(
            left: AppSpacing.md,
            bottom: AppSpacing.md,
            right: 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.yatraTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.cream,
                      shadows: _shade,
                    ),
                  ),
                ),
                Text(
                  l10n.yatraSubtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.lightGold,
                    shadows: _shade,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The trip happening now, or the soonest one coming up; otherwise a card
/// that starts the first trip.
class _NextTrip extends ConsumerWidget {
  const _NextTrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Trip> trips = ref.watch(tripsProvider);
    final DateTime today = DateTime.now();
    Trip? next;
    int best = 1 << 30;
    for (final Trip t in trips) {
      final (TripPhase phase, int n) = tripPhase(t, today);
      final int rank = switch (phase) {
        TripPhase.ongoing => -1,
        TripPhase.upcoming => n,
        _ => 1 << 30,
      };
      if (rank < best) {
        best = rank;
        next = t;
      }
    }

    if (next == null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const GSKairi(size: 22, color: AppColors.terracotta),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    trips.isEmpty ? l10n.yatraStartTitle : l10n.yatraNoDate,
                    style: AppTextStyles.title,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.yatraStartBody,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: () => TripsScreen.createTrip(context, ref),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.tripNew),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.placesList()),
                  icon: const Icon(Icons.travel_explore_rounded),
                  label: Text(l10n.yatraBrowsePlaces),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final Trip trip = next;
    final String? phase = tripPhaseLabel(l10n, trip, today);
    final String? cover = trip.coverImage;
    return Material(
      color: AppColors.maroon,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardBorder),
      child: InkWell(
        onTap: () => context.push(AppRoutes.tripItem(trip.id)),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 104,
              height: 112,
              child: cover == null
                  ? const ColoredBox(
                      color: AppColors.darkMaroon,
                      child: Icon(
                        Icons.luggage_rounded,
                        color: AppColors.gold,
                        size: 40,
                      ),
                    )
                  : GSNetworkImage(url: cover, decodeWidth: 300),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.yatraNextTrip,
                      style: AppTextStyles.overline.copyWith(
                        color: AppColors.gold,
                      ),
                    ),
                    Text(
                      trip.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      <String>[
                        ?phase,
                        l10n.tripStops(trip.stopCount),
                      ].join(' · '),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.lightGold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: Icon(Icons.chevron_right_rounded, color: AppColors.gold),
            ),
          ],
        ),
      ),
    );
  }
}

/// The user's trips, latest first, with "All trips" and "New trip".
class _MyTrips extends ConsumerWidget {
  const _MyTrips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Trip> trips = ref.watch(tripsProvider);
    if (trips.isEmpty) return const SizedBox.shrink();
    final DateTime today = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(
          title: l10n.yatraMyTrips(trips.length),
          actionLabel: trips.length > 3 ? l10n.yatraAllTrips : null,
          onAction: trips.length > 3
              ? () => context.push(AppRoutes.trips)
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final Trip t in trips.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _Row(
              icon: Icons.luggage_outlined,
              accent: AppColors.maroon,
              title: t.title,
              subtitle: <String>[
                ?tripPhaseLabel(l10n, t, today),
                l10n.tripDays(t.days.length),
                l10n.tripStops(t.stopCount),
              ].join(' · '),
              image: t.coverImage,
              onTap: () => context.push(AppRoutes.tripItem(t.id)),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => TripsScreen.createTrip(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.tripNew),
          ),
        ),
      ],
    );
  }
}

/// Fairs and festivals this month and next, soonest first.
class _ThisMonth extends ConsumerWidget {
  const _ThisMonth();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FestEntry> all =
        ref.watch(festivalsProvider).value ?? const <FestEntry>[];
    if (all.isEmpty) return const SizedBox.shrink();
    final DateTime today = ref.watch(todayProvider);
    final DateTime nextMonth = DateTime(today.year, today.month + 1, 15);
    final Set<String> seen = <String>{};
    final List<FestEntry> soon = <FestEntry>[
      for (final FestEntry e in <FestEntry>[
        ...aroundNow(all, today),
        ...aroundNow(all, nextMonth),
      ])
        if (seen.add(e.id)) e,
    ];
    if (soon.isEmpty) return const SizedBox.shrink();
    final Map<String, FestivalEvent> dates = ref.watch(festivalDatesProvider);
    DateTime? dateOf(FestEntry e) => dates[e.id]?.startDate;
    soon.sort((FestEntry a, FestEntry b) {
      final DateTime? da = dateOf(a);
      final DateTime? db = dateOf(b);
      if (da != null && db != null) return da.compareTo(db);
      if (da != null) return -1;
      if (db != null) return 1;
      return 0;
    });
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSSectionHeader(
            title: l10n.yatraThisMonth,
            actionLabel: l10n.yatraAllFestivals,
            onAction: () => context.go(
              AppRoutes.exploreCategory(CultureCategory.festivals),
            ),
          ),
          Text(
            l10n.yatraThisMonthNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          FestShelf(entries: soon.take(12).toList()),
        ],
      ),
    );
  }
}

/// Places the user wants to go to, with a way to turn them into a trip.
class _WantToGo extends ConsumerStatefulWidget {
  const _WantToGo();

  @override
  ConsumerState<_WantToGo> createState() => _WantToGoState();
}

class _WantToGoState extends ConsumerState<_WantToGo> {
  bool _all = false;

  Future<void> _makeTrip(List<VisitedPlace> places) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String? name = await askTripName(
      context,
      suggested: l10n.yatraWishTripName,
    );
    if (name == null || !mounted) return;
    // One day per region, in the order of the regions, at most the trip's
    // limits; places with no known region share the last day.
    final Map<Region?, List<TripStop>> byRegion = <Region?, List<TripStop>>{};
    for (final VisitedPlace p in places.reversed.take(Trip.maxStops)) {
      (byRegion[p.region] ??= <TripStop>[]).add(
        TripStop(
          kind: TripStopKind.culture,
          id: p.id,
          title: p.title,
          location: p.location,
          isPlace: true,
        ),
      );
    }
    final List<List<TripStop>> days = <List<TripStop>>[
      for (final Region r in Region.values) ?byRegion[r],
      ?byRegion[null],
    ];
    final String? id = await ref
        .read(tripsProvider.notifier)
        .createWithDays(name, days);
    if (!mounted) return;
    if (id == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.tripLimitTrips(TripsController.maxTrips))),
      );
      return;
    }
    context.push(AppRoutes.tripItem(id));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<VisitedPlace> places = ref.watch(wantToGoProvider);
    final List<VisitedPlace> shown = _all
        ? places
        : places.take(_shortList).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: l10n.yatraWantTitle(places.length)),
        const SizedBox(height: AppSpacing.xxs),
        if (places.isEmpty)
          _Hint(
            icon: Icons.bookmark_add_outlined,
            text: l10n.yatraWantEmpty,
            action: l10n.yatraBrowsePlaces,
            onAction: () => context.push(AppRoutes.placesList()),
          )
        else ...<Widget>[
          Text(
            l10n.yatraWantNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final VisitedPlace p in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: _Row(
                icon: Icons.bookmark_rounded,
                accent: AppColors.terracotta,
                title: p.title.resolve(locale),
                subtitle: <String>[
                  ?p.location?.resolve(locale),
                  ?p.region?.label(l10n),
                ].join(' · '),
                onTap: () => context.push(AppRoutes.cultureItem(p.id)),
                trailing: IconButton(
                  tooltip: l10n.yatraWantRemove,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () =>
                      ref.read(wantToGoProvider.notifier).remove(p.id),
                ),
              ),
            ),
          if (places.length > _shortList)
            _ShowAll(
              expanded: _all,
              total: places.length,
              onTap: () => setState(() => _all = !_all),
            ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              onPressed: () => _makeTrip(places),
              icon: const Icon(Icons.route_outlined),
              label: Text(l10n.yatraWantMakeTrip),
            ),
          ),
        ],
      ],
    );
  }
}

/// Places the user has been to: the map of regions, the diary and the
/// passport.
class _BeenThere extends ConsumerStatefulWidget {
  const _BeenThere();

  @override
  ConsumerState<_BeenThere> createState() => _BeenThereState();
}

class _BeenThereState extends ConsumerState<_BeenThere> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<VisitedPlace> visited = ref.watch(visitedPlacesProvider);
    final Passport passport = ref.watch(passportProvider);
    final YatraDiary diary = ref.watch(yatraDiaryProvider);
    final List<Region> inOrder = passport.regions.keys.toList()
      ..sort(
        (Region a, Region b) =>
            passport.regions[a]!.compareTo(passport.regions[b]!),
      );
    final Map<Region, int> counts = <Region, int>{
      for (final Region r in inOrder) r: passport.visitsIn(r).length,
    };
    final List<VisitedPlace> shown = _all
        ? visited
        : visited.take(_shortList).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: l10n.yatraBeenTitle(visited.length)),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.yatraBeenRegions(passport.regions.length, Region.values.length),
          style: AppTextStyles.body.copyWith(color: AppColors.maroon),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: AppDecorations.card(),
          child: JourneyMap(
            exploredInOrder: inOrder,
            visitedCounts: counts,
            onOpen: (Region r) => context.go(AppRoutes.exploreRegion(r)),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.yatraMapNote,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.md),
        if (visited.isEmpty)
          _Hint(icon: Icons.flag_outlined, text: l10n.yatraBeenEmpty)
        else ...<Widget>[
          for (final VisitedPlace p in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: _Row(
                icon: Icons.flag_rounded,
                accent: AppColors.green,
                title: p.title.resolve(locale),
                subtitle:
                    diary.noteOf(p.id) ??
                    <String>[
                      l10n.visitedOn(formatVisitDate(context, p.visitedOn)),
                      ?p.region?.label(l10n),
                    ].join(' · '),
                filePhoto: diary.photoOf(p.id),
                onTap: () => showDiarySheet(context, p),
                trailing: Icon(
                  diary.has(p.id)
                      ? Icons.menu_book_rounded
                      : Icons.edit_note_rounded,
                  color: AppColors.mutedBrown,
                  semanticLabel: l10n.yatraDiaryOpen,
                ),
              ),
            ),
          if (visited.length > _shortList)
            _ShowAll(
              expanded: _all,
              total: visited.length,
              onTap: () => setState(() => _all = !_all),
            ),
        ],
        const SizedBox(height: AppSpacing.sm),
        _Row(
          icon: Icons.auto_awesome_rounded,
          accent: AppColors.gold,
          title: l10n.passportTitle,
          subtitle: passport.isEmpty
              ? l10n.passportEntryVisits
              : l10n.passportStamps(passport.stampCount),
          onTap: () => context.push(AppRoutes.passport),
        ),
      ],
    );
  }
}

/// A short explanation with an optional button, for an empty section.
class _Hint extends StatelessWidget {
  const _Hint({
    required this.icon,
    required this.text,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, color: AppColors.mutedBrown, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            ],
          ),
          if (action != null && onAction != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}

/// One row: a picture or icon, a title and a line under it.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.image,
    this.filePhoto,
    this.trailing,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? image;
  final String? filePhoto;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Widget leading = filePhoto != null
        ? DiaryPhoto(path: filePhoto!, size: 48, fallbackIcon: icon)
        : image != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: GSNetworkImage(
              url: image!,
              width: 48,
              height: 48,
              decodeWidth: 150,
            ),
          )
        : Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent),
          );
    return Material(
      color: AppColors.warmWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              leading,
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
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
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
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
