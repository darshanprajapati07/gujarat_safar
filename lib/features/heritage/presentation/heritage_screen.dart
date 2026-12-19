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
import '../../../models/heritage_info.dart';
import '../../../models/region.dart';
import '../../events/application/events_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/heritage_providers.dart';
import '../domain/heritage.dart';
import 'heritage_art.dart';
import 'heritage_presentation.dart';
import 'heritage_widgets.dart';

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → Heritage: a stepwell at golden hour, search, the World
/// Heritage sites, a fact a day, what to see by kind, a journey through
/// the ages, the map, region by region, a quiz and Suggest.
class HeritageScreen extends ConsumerStatefulWidget {
  const HeritageScreen({super.key});

  @override
  ConsumerState<HeritageScreen> createState() => _HeritageScreenState();
}

class _HeritageScreenState extends ConsumerState<HeritageScreen> {
  HerEra? _era;
  Region? _region;
  int? _mapPick;
  int _factShift = 0;

  Future<void> _refresh() async {
    ref.invalidate(heritageProvider);
    await ref.read(heritageProvider.future).catchError((_) => <HerEntry>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<HerEntry>> async = ref.watch(heritageProvider);
    final List<HerEntry>? all = async.value;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(heritageProvider),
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
        title: Text(CultureCategory.heritage.label(l10n)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.herAll,
            icon: const Icon(Icons.search),
            onPressed: () => context.push(AppRoutes.heritageList()),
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

  Widget _list(List<HerEntry> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime today = ref.watch(todayProvider);
    final List<HerEntry> unesco = worldHeritage(all);
    final List<HerEntry> tentative = <HerEntry>[
      for (final HerEntry e in all)
        if (e.info.status == HerStatus.unescoTentative) e,
    ];
    final List<HerFact> facts = allFacts(all);
    final List<HerEra> eras = <HerEra>[
      for (final HerEra e in HerEra.values)
        if (ofEra(all, e).isNotEmpty) e,
    ];
    final HerEra? era = _era ?? eras.firstOrNull;
    final List<Region> regions = <Region>[
      for (final Region r in Region.values)
        if (inRegion(all, r).isNotEmpty) r,
    ];
    final Region? region = _region ?? regions.firstOrNull;
    final List<HerEntry> mapped = <HerEntry>[
      for (final HerEntry e in all)
        if (e.info.hasPoint) e,
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          count: all.length,
          unesco: unesco.length,
          onQuiz: !canCityQuiz(all)
              ? null
              : () => context.push(AppRoutes.heritageQuiz),
        ),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.heritage.icon,
              title: l10n.herEmptyTitle,
              message: l10n.herEmptyBody,
            ),
          )
        else ...<Widget>[
          if (unesco.isNotEmpty) ...<Widget>[
            _section(l10n.herUnescoTitle, body: l10n.herUnescoBody),
            SizedBox(
              height: 210,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: _side,
                itemCount: unesco.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int i) =>
                    _UnescoCard(entry: unesco[i]),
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
          _section(l10n.herKindsTitle),
          Padding(
            padding: _side,
            child: _KindGrid(all: all),
          ),
          if (era != null) ...<Widget>[
            _section(l10n.herTimeTitle, body: l10n.herTimeBody),
            _EraBeads(
              eras: eras,
              chosen: era,
              onChosen: (HerEra e) => setState(() => _era = e),
            ),
            Padding(
              padding: _side.copyWith(
                top: AppSpacing.xs,
                bottom: AppSpacing.xs,
              ),
              child: Text(
                '${era.label(l10n)} · ${era.years(l10n)}',
                style: AppTextStyles.title.copyWith(color: era.colour),
              ),
            ),
            HerShelf(entries: ofEra(all, era), padding: _side),
          ],
          if (mapped.length >= 3) ...<Widget>[
            _section(l10n.herMapTitle, body: l10n.herMapBody),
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
                      label: l10n.herMapTitle,
                      child: GSHeritageMap(
                        dots: <MapDot>[
                          for (final HerEntry e in mapped)
                            (
                              lat: e.info.lat!,
                              lng: e.info.lng!,
                              colour: herInk(e),
                              big: e.isUnesco,
                            ),
                        ],
                        chosen: _mapPick,
                        onTap: (int i) => setState(() => _mapPick = i),
                      ),
                    ),
                    if (_mapPick case final int i when i < mapped.length)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: HerTile(entry: mapped[i]),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (region != null) ...<Widget>[
            _section(l10n.herRegionsTitle),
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
            HerShelf(entries: inRegion(all, region), padding: _side),
          ],
          if (tentative.isNotEmpty) ...<Widget>[
            _section(l10n.herStatusUnescoTentative),
            HerShelf(entries: tentative, padding: _side),
          ],
          if (canCityQuiz(all))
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

/// The stepwell at golden hour, a toran over it, and search.
class _Hero extends StatelessWidget {
  const _Hero({required this.count, required this.unesco, this.onQuiz});

  final int count;
  final int unesco;
  final VoidCallback? onQuiz;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (count > 0) l10n.herStatSites(count),
      if (unesco > 0) l10n.herStatUnesco(unesco),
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
        color: const Color(0xFF3B2618),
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
                GSVavScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 24),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.sankheda, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.herHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.herHeroBody,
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
                // Search opens the full list with what was typed.
                Material(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(28),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () =>
                        context.push(AppRoutes.heritageList(search: true)),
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
                              l10n.herSearchHint,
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
                        label: l10n.herAll,
                        onTap: () => context.push(AppRoutes.heritageList()),
                      ),
                    if (onQuiz != null)
                      _HeroButton(
                        icon: Icons.quiz_outlined,
                        label: l10n.herQuizTitle,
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
      foregroundColor: const Color(0xFF3B2618),
    ),
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label),
  );
}

/// A World Heritage site, large: its picture, name, town and year listed.
class _UnescoCard extends StatelessWidget {
  const _UnescoCard({required this.entry});

  final HerEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = herInk(entry);
    final String? line = herLine(entry, locale);
    return SizedBox(
      width: 270,
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.gold, width: 1.5),
        ),
        child: InkWell(
          onTap: () => openHeritage(context, entry.id),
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
                  GSHerMotif(motif: herMotif(entry), ink: ink, size: 64),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        UnescoBadge(year: entry.info.statusYear),
                        const SizedBox(height: AppSpacing.xs),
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
                        if (entry.info.statusYear case final int y)
                          Text(
                            l10n.herUnescoSince(localDigits(y, locale)),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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

/// "Did you know?": today's fact, the site it is about, another on a tap.
class _FactCard extends StatelessWidget {
  const _FactCard({required this.fact, this.onNext});

  final HerFact fact;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = herInk(fact.site);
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
                avatar: Icon(
                  Icons.account_balance_outlined,
                  color: ink,
                  size: 18,
                ),
                label: Text(fact.site.title.resolve(locale)),
                onPressed: () => openHeritage(context, fact.site.id),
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

/// A tile for each kind of site, with how many there are.
class _KindGrid extends StatelessWidget {
  const _KindGrid({required this.all});

  final List<HerEntry> all;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<HerKind> kinds = kindsPresent(all);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double scale = MediaQuery.textScalerOf(context).scale(1);
        final int cols = c.maxWidth / scale > 360 ? 3 : 2;
        final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final HerKind k in kinds)
              SizedBox(
                width: w,
                child: Material(
                  color: AppColors.warmWhite,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.cardBorder,
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: InkWell(
                    borderRadius: AppRadius.cardBorder,
                    onTap: () => context.push(AppRoutes.heritageList(kind: k)),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: <Widget>[
                          GSHerMotif(
                            motif: k.motif,
                            ink: AppColors.maroon,
                            size: 40,
                          ),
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
                              color: AppColors.mutedBrown,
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

/// The ages on a thread of beads, oldest first.
class _EraBeads extends StatelessWidget {
  const _EraBeads({
    required this.eras,
    required this.chosen,
    required this.onChosen,
  });

  final List<HerEra> eras;
  final HerEra chosen;
  final ValueChanged<HerEra> onChosen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 92 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: _side,
        itemCount: eras.length,
        itemBuilder: (BuildContext context, int i) {
          final HerEra e = eras[i];
          final bool on = e == chosen;
          return Semantics(
            button: true,
            selected: on,
            child: InkWell(
              onTap: () => onChosen(e),
              borderRadius: BorderRadius.circular(AppSpacing.md),
              child: SizedBox(
                width: 92,
                child: Column(
                  children: <Widget>[
                    SizedBox(
                      height: 40,
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          // The thread.
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Container(
                                  height: 2,
                                  color: i == 0
                                      ? Colors.transparent
                                      : AppColors.gold,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 2,
                                  color: i == eras.length - 1
                                      ? Colors.transparent
                                      : AppColors.gold,
                                ),
                              ),
                            ],
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: on ? 34 : 24,
                            height: on ? 34 : 24,
                            decoration: BoxDecoration(
                              color: e.colour,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: on
                                    ? AppColors.gold
                                    : AppColors.warmWhite,
                                width: on ? 3 : 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      e.label(l10n),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: AppTextStyles.caption.copyWith(
                        color: on ? e.colour : AppColors.deepBrown,
                        fontWeight: on ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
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
          colors: <Color>[Color(0xFF7A4A21), Color(0xFFB8860B)],
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.travel_explore,
            color: AppColors.warmWhite,
            size: 40,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.herQuizTitle,
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.warmWhite,
                  ),
                ),
                Text(
                  l10n.herQuizBody,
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
              backgroundColor: AppColors.warmWhite,
              foregroundColor: const Color(0xFF7A4A21),
            ),
            onPressed: () => context.push(AppRoutes.heritageQuiz),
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
            l10n.herSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.herSuggestBody, style: AppTextStyles.bodySmall),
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
