import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/trip_route.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../heritage/application/heritage_providers.dart';
import '../../heritage/domain/heritage.dart';
import '../../places/application/places_providers.dart';
import '../../places/domain/places.dart';
import '../../routes/application/routes_providers.dart';
import '../../routes/presentation/route_card.dart';
import '../../trips/application/stop_facts_provider.dart';
import '../../trips/application/trip_ai.dart';
import '../../trips/application/trips_controller.dart';
import '../../trips/domain/ai_plan.dart';
import '../../../models/trip.dart';
import '../../trips/domain/trip_checks.dart';
import '../../trips/presentation/trip_ai_ui.dart';
import '../../trips/presentation/trip_helpers.dart';
import '../application/want_to_go_controller.dart';
import '../domain/yatra_finder.dart';

/// Every published place and heritage site with a map point, for the
/// finder.
final finderPlacesProvider = FutureProvider.autoDispose<List<FinderPlace>>((
  ref,
) async {
  final List<PlEntry> places = await ref.watch(placesProvider.future);
  final List<HerEntry> heritage = await ref.watch(heritageProvider.future);
  return <FinderPlace>[
    for (final PlEntry p in places)
      if (p.info.hasPoint)
        FinderPlace(
          id: p.id,
          title: p.title,
          location: p.item.location,
          lat: p.info.lat!,
          lng: p.info.lng!,
          region: p.region,
          months: p.info.months,
          placeKind: p.kind,
          badges: p.info.badges,
          image: p.image,
        ),
    for (final HerEntry h in heritage)
      if (h.info.lat != null && h.info.lng != null)
        FinderPlace(
          id: h.id,
          title: h.title,
          location: h.item.location,
          lat: h.info.lat!,
          lng: h.info.lng!,
          region: h.region,
          heritageKind: h.kind,
          image: h.image,
        ),
  ];
});

String interestLabel(AppLocalizations l10n, Interest i) => switch (i) {
  Interest.temples => l10n.finderTemples,
  Interest.wildlife => l10n.finderWildlife,
  Interest.heritage => l10n.finderHeritage,
  Interest.nature => l10n.finderNature,
  Interest.beaches => l10n.finderBeaches,
  Interest.desert => l10n.finderDesert,
  Interest.villages => l10n.finderVillages,
};

IconData interestIcon(Interest i) => switch (i) {
  Interest.temples => Icons.temple_hindu_outlined,
  Interest.wildlife => Icons.pets_outlined,
  Interest.heritage => Icons.account_balance_outlined,
  Interest.nature => Icons.landscape_outlined,
  Interest.beaches => Icons.beach_access_outlined,
  Interest.desert => Icons.wb_sunny_outlined,
  Interest.villages => Icons.storefront_outlined,
};

/// "Find a yatra for me": pick the days, the start, the month and what you
/// like; see ready-made yatras and places that fit, and make a trip.
class YatraFinderScreen extends ConsumerStatefulWidget {
  const YatraFinderScreen({super.key});

  @override
  ConsumerState<YatraFinderScreen> createState() => _YatraFinderScreenState();
}

class _YatraFinderScreenState extends ConsumerState<YatraFinderScreen> {
  int _days = 2;
  int _month = DateTime.now().month;
  String? _fromId;
  final Set<Interest> _likes = <Interest>{};
  final Set<String> _picked = <String>{};

  Future<void> _makeTrip(
    List<FinderPlace> picked,
    ({double lat, double lng})? from,
    String? fromName,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String? name = await askTripName(
      context,
      suggested: fromName == null
          ? l10n.finderTripName(_days)
          : l10n.finderTripNameFrom(_days, fromName),
    );
    if (name == null || !mounted) return;
    if (ref.read(tripsProvider).length >= TripsController.maxTrips) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.tripLimitTrips(TripsController.maxTrips))),
      );
      return;
    }
    // The AI plans the days; the app's own planner if it can't.
    final ({List<List<TripStop>> days, AiPlan? ai, AiMiss? miss}) plan =
        await planFinderTrip(
          context,
          ref,
          picked: picked,
          days: _days,
          month: _month,
          from: from,
          fromName: fromName,
        );
    if (!mounted) return;
    final String? id = await ref
        .read(tripsProvider.notifier)
        .createWithDays(name, plan.days);
    if (id == null || !mounted) return;
    final AiPlan? ai = plan.ai;
    if (ai != null) {
      await ref.read(aiDayNotesProvider.notifier).setAll(id, <List<String>>[
        for (final List<TripStop> d in plan.days)
          <String>[for (final TripStop s in d) s.id],
      ], ai.notes);
    }
    if (!mounted) return;
    final Locale locale = Localizations.localeOf(context);
    final Map<String, FinderPlace> byId = <String, FinderPlace>{
      for (final FinderPlace p in picked) p.id: p,
    };
    await showPlanOutcome(
      context,
      ai: ai,
      miss: plan.miss,
      name: (String pid) => byId[pid]?.title.resolve(locale) ?? pid,
    );
    if (mounted) context.push(AppRoutes.tripItem(id));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final AsyncValue<List<FinderPlace>> all = ref.watch(finderPlacesProvider);
    final List<PlEntry> cities =
        hubs(ref.watch(placesProvider).value ?? const <PlEntry>[])..sort(
          (PlEntry a, PlEntry b) =>
              a.title.resolve(locale).compareTo(b.title.resolve(locale)),
        );
    PlEntry? fromCity;
    for (final PlEntry c in cities) {
      if (c.id == _fromId) fromCity = c;
    }
    final ({double lat, double lng})? from = fromCity == null
        ? null
        : (lat: fromCity.info.lat!, lng: fromCity.info.lng!);
    final List<(FinderPlace, double?)> found = findPlaces(
      all.value ?? const <FinderPlace>[],
      days: _days,
      month: _month,
      from: from,
      interests: _likes,
    );
    final List<TripRoute> routes = findRoutes(
      ref.watch(allRoutesProvider).value ?? const <TripRoute>[],
      ref.watch(stopFactsProvider).value ?? const <String, StopFacts>{},
      days: _days,
      from: from,
    );
    final List<FinderPlace> picked = <FinderPlace>[
      for (final (FinderPlace, double?) f in found)
        if (_picked.contains(f.$1.id)) f.$1,
    ];
    final DateFormat monthName = DateFormat.MMMM(l10n.localeName);

    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Text(
        t,
        style: AppTextStyles.title.copyWith(color: AppColors.maroon),
      ),
    );

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.finderTitle)),
        bottomNavigationBar: picked.isEmpty
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      foregroundColor: AppColors.warmWhite,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => _makeTrip(
                      picked,
                      from,
                      fromCity?.title.resolve(locale),
                    ),
                    icon: const Icon(Icons.luggage_outlined),
                    label: Text(l10n.finderMakeTrip(picked.length, _days)),
                  ),
                ),
              ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
            AppSpacing.screenHorizontal,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            Text(
              l10n.finderIntro,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            label(l10n.finderHowLong),
            Wrap(
              spacing: 6,
              children: <Widget>[
                for (int d = 1; d <= 5; d++)
                  ChoiceChip(
                    selected: _days == d,
                    label: Text(
                      d == 5 ? l10n.finderDaysMore : l10n.finderDays(d),
                    ),
                    onSelected: (_) => setState(() => _days = d),
                  ),
              ],
            ),
            label(l10n.finderFrom),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      selected: _fromId == null,
                      label: Text(l10n.finderAnywhere),
                      onSelected: (_) => setState(() => _fromId = null),
                    ),
                  ),
                  for (final PlEntry c in cities)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        selected: _fromId == c.id,
                        label: Text(c.title.resolve(locale)),
                        onSelected: (_) => setState(() => _fromId = c.id),
                      ),
                    ),
                ],
              ),
            ),
            label(l10n.finderWhen),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  for (int m = 1; m <= 12; m++)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        selected: _month == m,
                        label: Text(monthName.format(DateTime(2000, m))),
                        onSelected: (_) => setState(() => _month = m),
                      ),
                    ),
                ],
              ),
            ),
            label(l10n.finderLikes),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final Interest i in Interest.values)
                  FilterChip(
                    selected: _likes.contains(i),
                    avatar: Icon(interestIcon(i), size: 18),
                    label: Text(interestLabel(l10n, i)),
                    onSelected: (bool on) =>
                        setState(() => on ? _likes.add(i) : _likes.remove(i)),
                  ),
              ],
            ),
            if (routes.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              GSSectionHeader(title: l10n.finderReadyMade),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 250,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: routes.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (BuildContext context, int i) =>
                      RouteCard(route: routes[i], width: 240),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            GSSectionHeader(title: l10n.finderPlaces(found.length)),
            Text(
              from == null ? l10n.finderPickHelp : l10n.finderKmNote,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (all.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (found.isEmpty)
              Text(
                l10n.finderNone,
                style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
              ),
            for (final (FinderPlace p, double? km) in found)
              _FinderRow(
                place: p,
                km: km,
                picked: _picked.contains(p.id),
                subtitle: <String>[
                  if (p.region != null) p.region!.label(l10n),
                  if (km != null)
                    l10n.finderKm(((km / 5).round() * 5).clamp(5, 9999)),
                ].join(' · '),
                onPick: (bool on) => setState(
                  () => on ? _picked.add(p.id) : _picked.remove(p.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FinderRow extends ConsumerWidget {
  const _FinderRow({
    required this.place,
    required this.km,
    required this.picked,
    required this.subtitle,
    required this.onPick,
  });

  final FinderPlace place;
  final double? km;
  final bool picked;
  final String subtitle;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final bool wanted = ref.watch(isWantedProvider(place.id));
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: picked ? AppColors.lightGold : AppColors.warmWhite,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(
            color: picked ? AppColors.gold : AppColors.border,
            width: picked ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.cultureItem(place.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: AppRadius.smallBorder,
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: place.image != null
                        ? GSNetworkImage(url: place.image!, decodeWidth: 160)
                        : ColoredBox(
                            color: AppColors.lightMaroon,
                            child: Icon(
                              place.isHeritage
                                  ? Icons.account_balance_outlined
                                  : Icons.place_outlined,
                              color: AppColors.maroon,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        place.title.resolve(locale),
                        style: AppTextStyles.body,
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.yatraWantMark,
                  icon: Icon(
                    wanted ? Icons.bookmark_added : Icons.bookmark_add_outlined,
                    color: AppColors.maroon,
                  ),
                  onPressed: () => ref
                      .read(wantToGoProvider.notifier)
                      .toggle(
                        place.id,
                        title: place.title,
                        location: place.location,
                        region: place.region,
                      ),
                ),
                Checkbox(
                  value: picked,
                  activeColor: AppColors.maroon,
                  onChanged: (bool? v) => onPick(v ?? false),
                  semanticLabel: l10n.finderPick,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
