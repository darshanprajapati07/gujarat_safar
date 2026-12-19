import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/place_info.dart';
import '../../../models/region.dart';
import '../../events/application/events_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../heritage/presentation/heritage_art.dart'
    show GSHeritageMap, MapDot;
import '../../suggestions/domain/suggestion.dart';
import '../application/places_providers.dart';
import '../domain/places.dart';
import 'places_art.dart';
import 'places_presentation.dart';
import 'places_widgets.dart';

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → Places: Gujarat from sea to hills, search, what you feel
/// like, the right month to go, the wonders, what each badge means, the
/// map, how far from your city, region by region, a quiz and Suggest.
class PlacesScreen extends ConsumerStatefulWidget {
  const PlacesScreen({super.key});

  @override
  ConsumerState<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends ConsumerState<PlacesScreen> {
  int? _month;
  Region? _region;
  int? _mapPick;
  String? _hub;
  Reach _reach = Reach.weekend;
  int _factShift = 0;

  Future<void> _refresh() async {
    ref.invalidate(placesProvider);
    await ref.read(placesProvider.future).catchError((_) => <PlEntry>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<PlEntry>> async = ref.watch(placesProvider);
    final List<PlEntry>? all = async.value;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(placesProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      body = GSKiteRefresh(onRefresh: _refresh, child: _list(all));
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(CultureCategory.places.label(l10n)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.plAll,
            icon: const Icon(Icons.search),
            onPressed: () => context.push(AppRoutes.placesList()),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _section(String title, {String? body, VoidCallback? onAll}) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSSectionHeader(
            title: title,
            actionLabel: onAll == null ? null : l10n.herSeeAll,
            onAction: onAll,
          ),
          if (body != null)
            Text(
              body,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(List<PlEntry> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final DateTime today = ref.watch(todayProvider);
    final int month = _month ?? today.month;
    final List<PlEntry> inMonth = goodIn(all, month);
    final List<PlEntry> wonders = featured(all);
    final List<PlFact> facts = allFacts(all);
    final List<PlBadge> badges = badgesPresent(all);
    final List<Region> regions = <Region>[
      for (final Region r in Region.values)
        if (inRegion(all, r).isNotEmpty) r,
    ];
    final Region? region = _region ?? regions.firstOrNull;
    final List<PlEntry> mapped = <PlEntry>[
      for (final PlEntry e in all)
        if (e.info.hasPoint) e,
    ];
    final List<PlEntry> cities = hubs(all);
    final PlEntry? hub =
        cities.where((PlEntry e) => e.id == _hub).firstOrNull ??
        cities.where((PlEntry e) => e.title.en == 'Ahmedabad').firstOrNull ??
        cities.firstOrNull;
    final List<(PlEntry, double)> around = hub == null
        ? const <(PlEntry, double)>[]
        : <(PlEntry, double)>[
            for (final (PlEntry, double) x in near(
              all,
              hub.info.lat!,
              hub.info.lng!,
              except: hub.id,
              withinKm: 400,
              count: 200,
            ))
              if (reachOf(x.$2) == _reach) x,
          ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          count: all.length,
          districts: <String>{
            for (final PlEntry e in all)
              if (e.info.district case final d?) d.gu,
          }.length,
          onQuiz: !canDistrictQuiz(all)
              ? null
              : () => context.push(AppRoutes.placesQuiz),
        ),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.places.icon,
              title: l10n.plEmptyTitle,
              message: l10n.plEmptyBody,
            ),
          )
        else ...<Widget>[
          _section(l10n.plKindsTitle, body: l10n.plKindsBody),
          Padding(
            padding: _side,
            child: _KindGrid(all: all),
          ),
          _section(
            l10n.plMonthTitle,
            body: l10n.plMonthBody,
            onAll: inMonth.isEmpty
                ? null
                : () => context.push(AppRoutes.placesList(month: month)),
          ),
          _MonthBeads(
            chosen: month,
            now: today.month,
            counts: <int>[for (int m = 1; m <= 12; m++) goodIn(all, m).length],
            onChosen: (int m) => setState(() => _month = m),
          ),
          if (inMonth.isEmpty)
            Padding(
              padding: _side.copyWith(top: AppSpacing.xs),
              child: Text(
                l10n.plMonthNone,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            )
          else
            PlShelf(entries: inMonth, padding: _side),
          if (wonders.isNotEmpty) ...<Widget>[
            _section(l10n.plWondersTitle, body: l10n.plWondersBody),
            SizedBox(
              height: 210,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: _side,
                itemCount: wonders.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int i) =>
                    _WonderCard(entry: wonders[i]),
              ),
            ),
          ],
          if (facts.isNotEmpty)
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: _FactCard(
                fact:
                    facts[(factOfDay(facts.length, today) + _factShift) %
                        facts.length],
                onNext: facts.length < 2
                    ? null
                    : () => setState(() => _factShift++),
              ),
            ),
          if (badges.isNotEmpty) ...<Widget>[
            _section(l10n.plBadgesTitle, body: l10n.plBadgesBody),
            Padding(
              padding: _side,
              child: Column(
                children: <Widget>[
                  for (final PlBadge b in badges)
                    _BadgeRow(badge: b, count: withBadge(all, b).length),
                ],
              ),
            ),
          ],
          if (mapped.length >= 3) ...<Widget>[
            _section(l10n.plMapTitle, body: l10n.plMapBody),
            Padding(
              padding: _side,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F0F4),
                  borderRadius: AppRadius.cardBorder,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: <Widget>[
                    Semantics(
                      label: l10n.plMapTitle,
                      child: GSHeritageMap(
                        dots: <MapDot>[
                          for (final PlEntry e in mapped)
                            (
                              lat: e.info.lat!,
                              lng: e.info.lng!,
                              colour: plInk(e),
                              big: e.featured,
                            ),
                        ],
                        chosen: _mapPick,
                        onTap: (int i) => setState(() => _mapPick = i),
                      ),
                    ),
                    _MapKey(kinds: kindsPresent(mapped)),
                    if (_mapPick case final int i when i < mapped.length)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: PlTile(entry: mapped[i]),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (hub != null) ...<Widget>[
            _section(l10n.plFromTitle, body: l10n.plFromBody),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: _side,
              child: Row(
                children: <Widget>[
                  for (final PlEntry c in cities)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        avatar: const Icon(Icons.home_work_outlined, size: 18),
                        label: Text(c.title.resolve(locale)),
                        selected: c.id == hub.id,
                        onSelected: (_) => setState(() => _hub = c.id),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: _side.copyWith(top: AppSpacing.xs),
              child: SegmentedButton<Reach>(
                showSelectedIcon: false,
                segments: <ButtonSegment<Reach>>[
                  ButtonSegment<Reach>(
                    value: Reach.dayOut,
                    label: Text(l10n.plReachDay),
                  ),
                  ButtonSegment<Reach>(
                    value: Reach.weekend,
                    label: Text(l10n.plReachWeekend),
                  ),
                  ButtonSegment<Reach>(
                    value: Reach.longer,
                    label: Text(l10n.plReachLonger),
                  ),
                ],
                selected: <Reach>{_reach},
                onSelectionChanged: (Set<Reach> s) =>
                    setState(() => _reach = s.first),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (around.isEmpty)
              Padding(
                padding: _side,
                child: Text(
                  l10n.plFromNone,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              )
            else
              PlShelf(
                entries: <PlEntry>[for (final (PlEntry e, _) in around) e],
                notes: <String>[
                  for (final (_, double km) in around) kmText(l10n, km, locale),
                ],
                padding: _side,
              ),
            Padding(
              padding: _side.copyWith(top: AppSpacing.xxs),
              child: Text(
                l10n.plCrowFlies,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ),
          ],
          if (region != null) ...<Widget>[
            _section(l10n.plRegionsTitle),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: _side,
              child: Row(
                children: <Widget>[
                  for (final Region r in regions)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(r.label(l10n)),
                        selected: r == region,
                        onSelected: (_) => setState(() => _region = r),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            PlShelf(entries: inRegion(all, region), padding: _side),
          ],
          if (canDistrictQuiz(all))
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: const _QuizCard(),
            ),
        ],
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
            AppSpacing.screenHorizontal,
            0,
          ),
          child: _SuggestCard(),
        ),
      ],
    );
  }
}

/// Gujarat from sea to hills, a toran over it, and search.
class _Hero extends StatelessWidget {
  const _Hero({required this.count, required this.districts, this.onQuiz});

  final int count;
  final int districts;
  final VoidCallback? onQuiz;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (count > 0) l10n.plStatPlaces(count),
      if (districts > 0) l10n.plStatDistricts(districts),
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
        AppSpacing.screenHorizontal,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        color: const Color(0xFF173F52),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 220,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSSafarScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 24),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.plHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.plHeroBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.85),
                  ),
                ),
                if (counts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    counts,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.gold,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Material(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(28),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () =>
                        context.push(AppRoutes.placesList(search: true)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.search, color: AppColors.maroon),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.plSearchHint,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    if (count > 0)
                      _HeroButton(
                        icon: Icons.format_list_bulleted_rounded,
                        label: l10n.plAll,
                        onTap: () => context.push(AppRoutes.placesList()),
                      ),
                    if (onQuiz != null)
                      _HeroButton(
                        icon: Icons.quiz_outlined,
                        label: l10n.plQuizTitle,
                        onTap: onQuiz!,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.gold,
      foregroundColor: const Color(0xFF173F52),
    ),
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label),
  );
}

/// A tile for each kind of place, with how many there are.
class _KindGrid extends StatelessWidget {
  const _KindGrid({required this.all});

  final List<PlEntry> all;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<PlKind> kinds = kindsPresent(all);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double scale = MediaQuery.textScalerOf(context).scale(1);
        final int cols = c.maxWidth / scale > 360 ? 3 : 2;
        final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final PlKind k in kinds)
              SizedBox(
                width: w,
                child: Material(
                  color: Color.lerp(k.colour, Colors.white, 0.9),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.cardBorder,
                    side: BorderSide(color: k.colour.withValues(alpha: 0.3)),
                  ),
                  child: InkWell(
                    borderRadius: AppRadius.cardBorder,
                    onTap: () => context.push(AppRoutes.placesList(kind: k)),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: <Widget>[
                          GSPlMotif(motif: k.motif, ink: k.colour, size: 44),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            k.label(l10n),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            localDigits(ofKind(all, k).length, locale),
                            style: AppTextStyles.caption.copyWith(
                              color: k.colour,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The twelve months as diyas on a string: brighter where more places
/// are at their best, this month marked.
class _MonthBeads extends StatelessWidget {
  const _MonthBeads({
    required this.chosen,
    required this.now,
    required this.counts,
    required this.onChosen,
  });

  final int chosen;
  final int now;
  final List<int> counts;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int most = counts.fold(1, (int a, int b) => a > b ? a : b);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 84 * scale.clamp(1.0, 1.6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: _side,
        itemCount: 12,
        // Start with this month in view.
        controller: ScrollController(
          initialScrollOffset: ((chosen - 3).clamp(0, 9)) * 58.0,
        ),
        itemBuilder: (BuildContext context, int i) {
          final int m = i + 1;
          final bool on = m == chosen;
          final double glow = counts[i] / most;
          return Semantics(
            button: true,
            selected: on,
            label: '${monthShort(l10n, m)}, ${l10n.plStatPlaces(counts[i])}',
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () => onChosen(m),
                borderRadius: BorderRadius.circular(AppSpacing.md),
                child: SizedBox(
                  width: 58,
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            Container(height: 2, color: AppColors.gold),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: on ? 36 : 26,
                              height: on ? 36 : 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.lerp(
                                  const Color(0xFFF3E2BE),
                                  const Color(0xFFE85D2A),
                                  glow,
                                ),
                                border: Border.all(
                                  color: on
                                      ? AppColors.maroon
                                      : m == now
                                      ? AppColors.gold
                                      : AppColors.warmWhite,
                                  width: on || m == now ? 3 : 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                localDigits(counts[i], locale),
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 11,
                                  color: glow > 0.5
                                      ? AppColors.warmWhite
                                      : AppColors.deepBrown,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        monthShort(l10n, m),
                        style: AppTextStyles.caption.copyWith(
                          color: on ? AppColors.maroon : AppColors.deepBrown,
                          fontWeight: on ? FontWeight.w800 : FontWeight.w500,
                        ),
                      ),
                      if (m == now)
                        Text(
                          l10n.plNow,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 10,
                            color: AppColors.gold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A wonder of Gujarat, large: its picture, name, town and badges.
class _WonderCard extends StatelessWidget {
  const _WonderCard({required this.entry});

  final PlEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = plInk(entry);
    final String? line = plLine(entry, locale);
    return SizedBox(
      width: 270,
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.gold, width: 1.5),
        ),
        child: InkWell(
          onTap: () => openPlace(context, entry.id),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color.lerp(ink, Colors.white, 0.15)!,
                  Color.lerp(ink, Colors.black, 0.4)!,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.warmWhite.withValues(alpha: 0.9),
                      border: Border.all(color: AppColors.gold, width: 2),
                    ),
                    child: GSPlMotif(motif: plMotif(entry), ink: ink, size: 52),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (entry.kind case final PlKind k)
                          Text(
                            k.label(l10n),
                            style: AppTextStyles.overline.copyWith(
                              color: AppColors.gold,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          entry.title.resolve(locale),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.heritageH3.copyWith(
                            color: AppColors.warmWhite,
                            height: 1.25,
                          ),
                        ),
                        if (line != null)
                          Text(
                            line,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.warmWhite.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                        const Spacer(),
                        if (entry.info.badges.firstOrNull case final PlBadge b)
                          PlBadgePill(badge: b),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Did you know?": today's fact, the place it is about, another on a tap.
class _FactCard extends StatelessWidget {
  const _FactCard({required this.fact, this.onNext});

  final PlFact fact;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = plInk(fact.place);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.lightbulb_outline, color: AppColors.terracotta),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(l10n.herFactTitle, style: AppTextStyles.heritageH3),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              fact.fact.resolve(locale),
              key: ValueKey<String>(fact.fact.gu),
              style: AppTextStyles.bodyLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ActionChip(
                avatar: GSPlMotif(
                  motif: plMotif(fact.place),
                  ink: ink,
                  size: 18,
                ),
                label: Text(fact.place.title.resolve(locale)),
                onPressed: () => openPlace(context, fact.place.id),
              ),
              if (onNext != null)
                TextButton.icon(
                  onPressed: onNext,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.herFactNext),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A badge, what it means, and how many places have it.
class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.badge, required this.count});

  final PlBadge badge;
  final int count;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: AppColors.warmWhite,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.placesList(badge: badge)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: AppColors.lightGold,
                  child: Icon(badge.icon, color: AppColors.maroon),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(badge.label(l10n), style: AppTextStyles.title),
                      Text(
                        badge.about(l10n),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  localDigits(count, locale),
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.maroon,
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.mutedBrown),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Which colour is which kind on the map.
class _MapKey extends StatelessWidget {
  const _MapKey({required this.kinds});

  final List<PlKind> kinds;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<Color, List<String>> byColour = <Color, List<String>>{};
    for (final PlKind k in kinds) {
      (byColour[k.colour] ??= <String>[]).add(k.label(l10n));
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: 2,
        children: <Widget>[
          for (final MapEntry<Color, List<String>> e in byColour.entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: e.key,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(e.value.join(', '), style: AppTextStyles.caption),
              ],
            ),
        ],
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: LinearGradient(
          colors: <Color>[Color(0xFF173F52), Color(0xFF2E7D9A)],
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.map_outlined, color: AppColors.warmWhite, size: 40),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.plQuizTitle,
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.warmWhite,
                  ),
                ),
                Text(
                  l10n.plQuizBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: const Color(0xFF173F52),
            ),
            onPressed: () => context.push(AppRoutes.placesQuiz),
            child: Text(l10n.herQuizStart),
          ),
        ],
      ),
    );
  }
}

class _SuggestCard extends StatelessWidget {
  const _SuggestCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightMaroon,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.plSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.plSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.place)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.herSuggestButton),
          ),
        ],
      ),
    );
  }
}
