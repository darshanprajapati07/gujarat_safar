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
import '../../../models/festival_event.dart';
import '../../../models/festival_info.dart';
import '../../../models/region.dart';
import '../../events/application/events_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/festival_providers.dart';
import '../domain/festival.dart';
import 'festival_art.dart';
import 'festival_presentation.dart';
import 'festival_widgets.dart';

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → Festivals: a festive dusk with kites and diyas, what is coming
/// up, the Gujarati year as a wheel of months and seasons, the great
/// festivals, the fairs region by region, the vows, the utsavs, every
/// faith's festivals, a quiz and the dated calendar.
class FestivalsScreen extends ConsumerStatefulWidget {
  const FestivalsScreen({super.key});

  @override
  ConsumerState<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends ConsumerState<FestivalsScreen> {
  GujMonth? _month;
  Region? _fairRegion;
  Faith _faith = Faith.jain;

  Future<void> _refresh() async {
    ref.invalidate(festivalsProvider);
    ref.invalidate(allEventsProvider);
    await ref.read(festivalsProvider.future).catchError((_) => <FestEntry>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<FestEntry>> async = ref.watch(festivalsProvider);
    final List<FestEntry>? all = async.value;

    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(festivalsProvider),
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
        title: Text(CultureCategory.festivals.label(l10n)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.festCalendarButton,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => context.push(AppRoutes.events),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _list(List<FestEntry> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final DateTime today = ref.watch(todayProvider);
    final Map<String, FestivalEvent> dates = ref.watch(festivalDatesProvider);
    final GujMonth nowMonth = roughGujMonth(today);
    // Open on this month, or the next one that has festivals.
    final GujMonth month =
        _month ??
        <GujMonth>[
          for (int k = 0; k < 12; k++)
            GujMonth.values[(nowMonth.index + k) % 12],
        ].firstWhere(
          (GujMonth m) => inMonth(all, m).isNotEmpty,
          orElse: () => nowMonth,
        );
    final List<FestEntry> big = <FestEntry>[
      ...all.where((FestEntry e) => e.featured),
    ];
    final List<FestEntry> fairs = ofKind(all, FestKind.mela);
    final List<FestEntry> shownFairs = _fairRegion == null
        ? fairs
        : fairs.where((FestEntry e) => keptIn(e, _fairRegion!)).toList();
    final List<FestEntry> vrats = ofKind(all, FestKind.vrat);
    final List<FestEntry> utsavs = ofKind(all, FestKind.utsav);
    final List<Faith> faiths = <Faith>[
      for (final Faith f in Faith.values)
        if (f != Faith.hindu && ofFaith(all, f).isNotEmpty) f,
    ];
    final Faith faith = faiths.contains(_faith)
        ? _faith
        : (faiths.firstOrNull ?? Faith.jain);
    final List<FestEntry> ofThisMonth = inMonth(all, month);
    final List<FestEntry> nowList = aroundNow(all, today);
    // The soonest festival with an official date in the calendar.
    final List<(FestEntry, FestivalEvent)> dated = <(FestEntry, FestivalEvent)>[
      for (final FestEntry e in all)
        if (dates[e.id] case final FestivalEvent ev) (e, ev),
    ]..sort((a, b) => a.$2.startDate.compareTo(b.$2.startDate));

    Widget section(String title, {String? body, VoidCallback? onAll}) =>
        Padding(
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
                actionLabel: onAll == null ? null : l10n.festSeeAll,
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

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          count: all.length,
          fairs: fairs.length,
          onAll: all.isEmpty
              ? null
              : () => context.push(AppRoutes.festivalList()),
          onQuiz: all.where((FestEntry e) => e.month != null).length < 4
              ? null
              : () => context.push(AppRoutes.festivalQuiz),
        ),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.festivals.icon,
              title: l10n.festEmptyTitle,
              message: l10n.festEmptyBody,
            ),
          )
        else ...<Widget>[
          if (dated.isNotEmpty)
            Padding(
              padding: _side.copyWith(top: AppSpacing.lg),
              child: _NextUp(entry: dated.first.$1, event: dated.first.$2),
            ),
          if (nowList.isNotEmpty) ...<Widget>[
            section(
              l10n.festNowTitle,
              body: l10n.festNowBody(
                gregMonthsText(<int>[today.month], locale),
              ),
            ),
            FestShelf(entries: nowList, padding: _side),
          ],
          section(l10n.festYearTitle, body: l10n.festYearBody),
          Padding(
            padding: _side,
            child: GSYearWheel(
              labels: <String>[
                for (final GujMonth m in GujMonth.values) m.label(l10n),
              ],
              colours: <Color>[
                for (final GujMonth m in GujMonth.values) m.ritu.colour,
              ],
              counts: <int>[
                for (final GujMonth m in GujMonth.values)
                  inMonth(all, m).length,
              ],
              chosen: month.index,
              now: nowMonth.index,
              onChosen: (int i) => setState(() => _month = GujMonth.values[i]),
              centre: _WheelCentre(month: month, isNow: month == nowMonth),
            ),
          ),
          Padding(
            padding: _side.copyWith(top: AppSpacing.sm),
            child: ofThisMonth.isEmpty
                ? Text(
                    l10n.festMonthEmpty,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  )
                : Column(
                    children: <Widget>[
                      for (final FestEntry e in ofThisMonth)
                        FestTile(entry: e, next: dates[e.id]),
                    ],
                  ),
          ),
          if (big.isNotEmpty) ...<Widget>[
            section(
              l10n.festBigTitle,
              onAll: () => context.push(AppRoutes.festivalList()),
            ),
            FestShelf(entries: big, padding: _side),
          ],
          if (fairs.isNotEmpty) ...<Widget>[
            section(
              l10n.festFairsTitle,
              body: l10n.festFairsBody,
              onAll: () =>
                  context.push(AppRoutes.festivalList(kind: FestKind.mela)),
            ),
            _Chips<Region?>(
              values: <Region?>[null, ...Region.values],
              chosen: _fairRegion,
              label: (Region? r) => r?.label(l10n) ?? l10n.festFilterAll,
              onChosen: (Region? r) => setState(() => _fairRegion = r),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (shownFairs.isEmpty)
              Padding(
                padding: _side,
                child: Text(
                  l10n.festNoMatch,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              )
            else
              FestShelf(entries: shownFairs, padding: _side),
          ],
          if (vrats.isNotEmpty) ...<Widget>[
            section(
              l10n.festVratsTitle,
              onAll: () =>
                  context.push(AppRoutes.festivalList(kind: FestKind.vrat)),
            ),
            FestShelf(entries: vrats, padding: _side),
          ],
          if (utsavs.isNotEmpty) ...<Widget>[
            section(
              l10n.festUtsavsTitle,
              onAll: () =>
                  context.push(AppRoutes.festivalList(kind: FestKind.utsav)),
            ),
            FestShelf(entries: utsavs, padding: _side),
          ],
          if (faiths.isNotEmpty) ...<Widget>[
            section(l10n.festFaithsTitle, body: l10n.festFaithsBody),
            _Chips<Faith>(
              values: faiths,
              chosen: faith,
              label: (Faith f) => f.label(l10n),
              onChosen: (Faith f) => setState(() => _faith = f),
            ),
            const SizedBox(height: AppSpacing.xs),
            FestShelf(entries: ofFaith(all, faith), padding: _side),
          ],
          if (all.where((FestEntry e) => e.month != null).length >= 4)
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: const _QuizCard(),
            ),
          Padding(
            padding: _side.copyWith(top: AppSpacing.xl),
            child: const _CalendarCard(),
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

/// The festive dusk, with a toran over it.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.count,
    required this.fairs,
    this.onAll,
    this.onQuiz,
  });

  final int count;
  final int fairs;
  final VoidCallback? onAll;
  final VoidCallback? onQuiz;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (count > 0) l10n.festStatCount(count),
      if (fairs > 0) l10n.festStatFairs(fairs),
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
        color: const Color(0xFF2A1618),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 230,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSFestSky(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 26, animate: true),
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
                    l10n.festHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.festHeroBody,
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
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    if (onAll != null)
                      _HeroButton(
                        icon: Icons.format_list_bulleted_rounded,
                        label: l10n.festAll,
                        onTap: onAll!,
                      ),
                    _HeroButton(
                      icon: Icons.calendar_month_outlined,
                      label: l10n.festCalendarButton,
                      onTap: () => context.push(AppRoutes.events),
                    ),
                    if (onQuiz != null)
                      _HeroButton(
                        icon: Icons.quiz_outlined,
                        label: l10n.festQuizTitle,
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
      foregroundColor: const Color(0xFF2A1618),
    ),
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label),
  );
}

/// The soonest festival with an official date, counting down.
class _NextUp extends StatelessWidget {
  const _NextUp({required this.entry, required this.event});

  final FestEntry entry;
  final FestivalEvent event;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final DateTime now = DateTime.now();
    final int days = event.daysUntilStart(now);
    final Color ink = festInk(entry);
    final String when = event.isOngoing(now)
        ? l10n.eventsNow
        : l10n.eventsStartsIn(days);
    final String? tithi = tithiText(entry.info, l10n, locale);
    return Material(
      color: Color.lerp(ink, Colors.white, 0.86),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: ink.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => openFestival(context, entry.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              GSFestMotif(motif: entry.info.motif, ink: ink, size: 64),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.festNextTitle,
                      style: AppTextStyles.overline.copyWith(color: ink),
                    ),
                    Text(
                      entry.title.resolve(locale),
                      style: AppTextStyles.heritageH3,
                    ),
                    Text(
                      <String>[
                        MaterialLocalizations.of(context)
                            .formatMediumDate(event.startDate),
                        ?tithi,
                      ].join(' · '),
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
                child: Text(
                  when,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.warmWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Inside the wheel: the chosen month, its season, "now" if it is.
class _WheelCentre extends StatelessWidget {
  const _WheelCentre({required this.month, required this.isNow});

  final GujMonth month;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (isNow)
          Text(
            l10n.festNowMark,
            style: AppTextStyles.overline.copyWith(color: AppColors.maroon),
          ),
        FittedBox(
          child: Text(
            month.label(l10n),
            style: AppTextStyles.heritageH2.copyWith(color: month.ritu.colour),
          ),
        ),
        FittedBox(
          child: Text(
            month.ritu.label(l10n),
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ),
      ],
    );
  }
}

/// A row of choice chips that scrolls sideways.
class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.values,
    required this.chosen,
    required this.label,
    required this.onChosen,
  });

  final List<T> values;
  final T chosen;
  final String Function(T) label;
  final ValueChanged<T> onChosen;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: _side,
    child: Row(
      children: <Widget>[
        for (final T v in values)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: ChoiceChip(
              label: Text(label(v)),
              selected: v == chosen,
              onSelected: (_) => onChosen(v),
            ),
          ),
      ],
    ),
  );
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
          colors: <Color>[Color(0xFF8B1E2D), Color(0xFFD66A2C)],
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.quiz_outlined, color: AppColors.gold, size: 40),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.festQuizTitle,
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.warmWhite,
                  ),
                ),
                Text(
                  l10n.festQuizBody,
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
              foregroundColor: const Color(0xFF2A1618),
            ),
            onPressed: () => context.push(AppRoutes.festivalQuiz),
            child: Text(l10n.festQuizStart),
          ),
        ],
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.festCalendarTitle, style: AppTextStyles.heritageH3),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.festCalendarBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.events),
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(l10n.festCalendarButton),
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
            l10n.festSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.festSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.festSuggestButton),
          ),
        ],
      ),
    );
  }
}
