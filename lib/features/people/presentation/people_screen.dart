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
import '../../../models/people_info.dart';
import '../../../models/region.dart';
import '../../events/application/events_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/people_providers.dart';
import '../application/reading_progress.dart';
import '../domain/people.dart';
import 'people_art.dart';
import 'people_presentation.dart';
import 'people_widgets.dart';

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → People & stories: a storyteller by the fire, the tale you
/// were reading, today's tale, the books of tales, short reads, the person
/// of the day, people by what they're remembered for, century by century,
/// region by region, a "Who am I?" quiz and Suggest.
class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  int? _century;
  Region? _region;

  Future<void> _refresh() async {
    ref.invalidate(peopleProvider);
    await ref.read(peopleProvider.future).catchError((_) => <PsEntry>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<PsEntry>> async = ref.watch(peopleProvider);
    final List<PsEntry>? all = async.value;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(peopleProvider),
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
        title: Text(CultureCategory.people.label(l10n)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.psAllTales,
            icon: const Icon(Icons.search),
            onPressed: () => context.push(AppRoutes.talesList(search: true)),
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

  Widget _list(List<PsEntry> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime today = ref.watch(todayProvider);
    final ReadingState reading = ref.watch(readingProgressProvider);
    final List<PsEntry> shelf = books(all);
    final List<PsEntry> people = persons(all);
    final List<TaleRef> tales = allTales(all);
    final TaleRef? daily = taleOfDay(tales, today);
    final List<TaleRef> short = shortTales(tales);
    final PsEntry? personDaily = personOfDay(people, today);
    final List<PsRole> roles = rolesPresent(all);
    final List<int> centuries = centuriesPresent(all);
    final int? century = _century ?? centuries.lastOrNull;
    final List<Region> regions = <Region>[
      for (final Region r in Region.values)
        if (inRegion(all, r).isNotEmpty) r,
    ];
    final Region? region = _region ?? regions.firstOrNull;
    final TaleProgress? current = reading.current;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          tales: tales.length,
          people: people.length,
          onQuiz: buildQuiz(all).isEmpty
              ? null
              : () => context.push(AppRoutes.peopleQuiz),
        ),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.people.icon,
              title: l10n.psEmptyTitle,
              message: l10n.psEmptyBody,
            ),
          )
        else ...<Widget>[
          if (current != null) ...<Widget>[
            _section(l10n.psContinueTitle),
            Padding(
              padding: _side,
              child: _ContinueCard(progress: current),
            ),
          ],
          if (daily != null) ...<Widget>[
            _section(l10n.psTaleOfDayTitle, body: l10n.psTaleOfDayBody),
            Padding(
              padding: _side,
              child: _DailyTale(tale: daily, read: reading.finished(daily.id)),
            ),
          ],
          if (shelf.isNotEmpty) ...<Widget>[
            _section(
              l10n.psBooksTitle,
              body: l10n.psBooksBody,
              onAll: () => context.push(AppRoutes.talesList()),
            ),
            _BookShelf(books: shelf),
          ],
          if (short.isNotEmpty) ...<Widget>[
            _section(l10n.psShortTitle, body: l10n.psShortBody),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: _side,
                itemCount: short.length.clamp(0, 24),
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (BuildContext context, int i) =>
                    TaleCard(tale: short[(i * 7 + today.day) % short.length]),
              ),
            ),
          ],
          if (reading.finishedCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.local_fire_department_outlined,
                    color: AppColors.terracotta,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    l10n.psFinishedCount(reading.finishedCount),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
          if (people.isNotEmpty) ...<Widget>[
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.xl),
              child: GSCraftBand(pattern: CraftPattern.bandhani, height: 10),
            ),
            _section(
              l10n.psPeopleTitle,
              body: l10n.psPeopleBody,
              onAll: () => context.push(AppRoutes.peopleList()),
            ),
            if (personDaily != null)
              Padding(
                padding: _side,
                child: _PersonOfDay(entry: personDaily),
              ),
            if (roles.isNotEmpty) ...<Widget>[
              _section(l10n.psRolesTitle),
              Padding(
                padding: _side,
                child: _RoleGrid(all: all, roles: roles),
              ),
            ],
            if (centuries.length > 1 && century != null) ...<Widget>[
              _section(l10n.psAgesTitle, body: l10n.psAgesBody),
              _CenturyBeads(
                centuries: centuries,
                chosen: century,
                counts: <int>[
                  for (final int c in centuries) bornInCentury(all, c).length,
                ],
                onChosen: (int c) => setState(() => _century = c),
              ),
              _PeopleRow(
                people: bornInCentury(all, century),
                onAll: () =>
                    context.push(AppRoutes.peopleList(century: century)),
              ),
            ],
            if (regions.length > 1 && region != null) ...<Widget>[
              _section(l10n.psRegionsTitle),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: _side,
                  itemCount: regions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.xs),
                  itemBuilder: (BuildContext context, int i) => ChoiceChip(
                    label: Text(regions[i].label(l10n)),
                    selected: regions[i] == region,
                    onSelected: (_) => setState(() => _region = regions[i]),
                  ),
                ),
              ),
              _PeopleRow(people: inRegion(all, region)),
            ],
          ],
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

class _Hero extends StatelessWidget {
  const _Hero({required this.tales, required this.people, this.onQuiz});

  final int tales;
  final int people;
  final VoidCallback? onQuiz;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (tales > 0) l10n.psStatTales(tales),
      if (people > 0) l10n.psStatPeople(people),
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
        color: const Color(0xFF1E1A33),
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
                GSVartaScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 24),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.lippan, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.psHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.psHeroBody,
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
                        context.push(AppRoutes.talesList(search: true)),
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
                              l10n.psSearchHint,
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
                    if (tales > 0)
                      _HeroButton(
                        icon: Icons.auto_stories_outlined,
                        label: l10n.psAllTales,
                        onTap: () => context.push(AppRoutes.talesList()),
                      ),
                    if (people > 0)
                      _HeroButton(
                        icon: Icons.groups_2_outlined,
                        label: l10n.psAllPeople,
                        onTap: () => context.push(AppRoutes.peopleList()),
                      ),
                    if (onQuiz != null)
                      _HeroButton(
                        icon: Icons.quiz_outlined,
                        label: l10n.psQuizTitle,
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
      foregroundColor: const Color(0xFF1E1A33),
    ),
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label),
  );
}

/// The tale being read, with how far.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.progress});

  final TaleProgress progress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int pct = (progress.fraction * 100).round();
    return Material(
      color: AppColors.lightMaroon,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => context.push(AppRoutes.storyItem(progress.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    CircularProgressIndicator(
                      value: progress.fraction,
                      strokeWidth: 5,
                      color: AppColors.maroon,
                      backgroundColor: AppColors.warmWhite,
                    ),
                    Text(
                      psNum(context, pct),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.maroon,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      progress.title.resolve(locale),
                      style: AppTextStyles.heritageH3,
                    ),
                    Text(
                      <String>[
                        if (progress.bookTitle != null)
                          progress.bookTitle!.resolve(locale),
                        l10n.psPercentRead(pct),
                      ].join(' · '),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_arrow_rounded, color: AppColors.maroon),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's tale on a page of handmade paper.
class _DailyTale extends StatelessWidget {
  const _DailyTale({required this.tale, required this.read});

  final TaleRef tale;
  final bool read;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF1DC),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.8)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.deepBrown.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.ajrakh, height: 8),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.local_fire_department,
                      color: AppColors.terracotta,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        tale.bookTitle?.resolve(locale) ?? '',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ),
                    if (tale.minutes case final int m)
                      Text(
                        l10n.psMinutes(m),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.terracotta,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  tale.title.resolve(locale),
                  style: AppTextStyles.heritageH2.copyWith(
                    color: AppColors.maroon,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.storyItem(tale.id)),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(read ? l10n.psReadAgain : l10n.psRead),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The books of tales as cloth-wrapped pothis on a shelf.
class _BookShelf extends StatelessWidget {
  const _BookShelf({required this.books});

  final List<PsEntry> books;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1, 1.4);
    return SizedBox(
      height: 214 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: _side,
        itemCount: books.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) {
          final PsEntry b = books[i];
          return Semantics(
            button: true,
            label:
                '${b.title.resolve(locale)}, ${l10n.psBookTales(b.tales.length)}',
            child: ExcludeSemantics(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => context.push(AppRoutes.cultureItem(b.id)),
                child: Column(
                  children: <Widget>[
                    GSPothiCover(
                      title: b.title.resolve(locale),
                      subtitle: b.info.year == null
                          ? null
                          : psNum(context, b.info.year!),
                      index: i,
                      height: 176 * scale,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.psBookTales(b.tales.length),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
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

class _PersonOfDay extends StatelessWidget {
  const _PersonOfDay({required this.entry});

  final PsEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? fact = (entry.info.facts.firstOrNull ?? entry.item.about)
        ?.resolve(locale);
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => context.push(AppRoutes.cultureItem(entry.id)),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GSPersonSeal(entry: entry, size: 72),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.psPersonOfDayTitle,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.terracotta,
                      ),
                    ),
                    Text(
                      entry.title.resolve(locale),
                      style: AppTextStyles.heritageH2.copyWith(
                        color: AppColors.maroon,
                      ),
                    ),
                    Text(
                      personSubtitle(context, entry),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                    if (fact != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        fact,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tile for each role, with how many people.
class _RoleGrid extends StatelessWidget {
  const _RoleGrid({required this.all, required this.roles});

  final List<PsEntry> all;
  final List<PsRole> roles;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double scale = MediaQuery.textScalerOf(context).scale(1);
        final int cols = c.maxWidth / scale > 360 ? 3 : 2;
        final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final PsRole r in roles)
              SizedBox(
                width: w,
                child: Material(
                  color: Color.lerp(roleColour(r), Colors.white, 0.9),
                  borderRadius: AppRadius.cardBorder,
                  child: InkWell(
                    borderRadius: AppRadius.cardBorder,
                    onTap: () => context.push(AppRoutes.peopleList(role: r)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                        horizontal: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.cardBorder,
                        border: Border.all(
                          color: roleColour(r).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          Icon(roleIcon(r), color: roleColour(r)),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            r.label(l10n),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepBrown,
                            ),
                          ),
                          Text(
                            psNum(context, withRole(all, r).length),
                            style: AppTextStyles.caption.copyWith(
                              color: roleColour(r),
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

/// A string of beads, one per century, glowing with how many people.
class _CenturyBeads extends StatelessWidget {
  const _CenturyBeads({
    required this.centuries,
    required this.chosen,
    required this.counts,
    required this.onChosen,
  });

  final List<int> centuries;
  final int chosen;
  final List<int> counts;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int most = counts.fold(1, (int a, int b) => a > b ? a : b);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 92 * scale.clamp(1.0, 1.6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: _side,
        itemCount: centuries.length,
        controller: ScrollController(
          initialScrollOffset:
              (centuries.indexOf(chosen) - 3).clamp(0, centuries.length) * 70.0,
        ),
        itemBuilder: (BuildContext context, int i) {
          final int c = centuries[i];
          final bool on = c == chosen;
          final double glow = counts[i] / most;
          final String label = centuryLabel(context, c);
          return Semantics(
            button: true,
            selected: on,
            label: '$label, ${l10n.psStatPeople(counts[i])}',
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () => onChosen(c),
                borderRadius: BorderRadius.circular(AppSpacing.md),
                child: SizedBox(
                  width: 70,
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 42,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            Container(height: 2, color: AppColors.gold),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: on ? 38 : 28,
                              height: on ? 38 : 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.lerp(
                                  const Color(0xFFF3E2BE),
                                  AppColors.maroon,
                                  glow * 0.8,
                                ),
                                border: Border.all(
                                  color: on
                                      ? AppColors.gold
                                      : AppColors.warmWhite,
                                  width: on ? 3 : 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                psNum(context, counts[i]),
                                style: AppTextStyles.caption.copyWith(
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
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: AppTextStyles.caption.copyWith(
                          color: on ? AppColors.maroon : AppColors.mutedBrown,
                          fontWeight: on ? FontWeight.w700 : FontWeight.w400,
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

class _PeopleRow extends StatelessWidget {
  const _PeopleRow({required this.people, this.onAll});

  final List<PsEntry> people;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (people.isEmpty) return const SizedBox.shrink();
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1, 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: 170 * scale,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: _side,
            itemCount: people.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (BuildContext context, int i) =>
                PersonCard(entry: people[i]),
          ),
        ),
        if (onAll != null && people.length > 3)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: _side,
              child: TextButton(onPressed: onAll, child: Text(l10n.herSeeAll)),
            ),
          ),
      ],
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
            l10n.psSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.psSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.herSuggestButton),
          ),
        ],
      ),
    );
  }
}
