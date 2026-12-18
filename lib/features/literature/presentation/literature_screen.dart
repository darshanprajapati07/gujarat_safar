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
import '../../../models/literature_info.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/literature_providers.dart';
import '../domain/literature.dart';
import 'literature_art.dart';
import 'literature_widgets.dart';

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → Literature: a lamplit book whose letters rise, today's line,
/// a walk through the ages, the writers and the classics, the firsts, the
/// forms, the awards, a quiz and the user's own shelf.
class LiteratureScreen extends ConsumerStatefulWidget {
  const LiteratureScreen({super.key});

  @override
  ConsumerState<LiteratureScreen> createState() => _LiteratureScreenState();
}

class _LiteratureScreenState extends ConsumerState<LiteratureScreen> {
  LitEra _era = LitEra.bhakti;

  Future<void> _refresh() async {
    ref.invalidate(literatureProvider);
    await ref.read(literatureProvider.future).catchError((_) => <LitEntry>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<LitEntry>> async = ref.watch(literatureProvider);
    final List<LitEntry>? all = async.value;

    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(literatureProvider),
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
      appBar: AppBar(title: Text(CultureCategory.literature.label(l10n))),
      body: body,
    );
  }

  Widget _list(List<LitEntry> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<LitEntry> writers = ofKind(all, LitKind.writer);
    final List<LitEntry> works = ofKind(all, LitKind.work);
    final List<LitEntry> forms = ofKind(all, LitKind.form);
    final List<LitEntry> awards = ofKind(all, LitKind.award);
    final List<LitEntry> institutions = ofKind(all, LitKind.institution);
    final List<LitEntry> firstList = firsts(all);
    final LitQuote? quote = ref.watch(quoteOfDayProvider);
    final LiteratureShelf shelf = ref.watch(literatureShelfProvider);
    final List<LitEntry> toRead = <LitEntry>[
      for (final LitEntry w in works)
        if (shelf.has(ShelfMark.toRead, w.id)) w,
    ];
    // Featured writers first; else one from each age, so the shelf spans
    // the centuries.
    final List<LitEntry> shelfWriters = <LitEntry>[
      ...writers.where((LitEntry w) => w.featured),
      for (final LitEra e in LitEra.values)
        ...writers.where((LitEntry w) => w.era == e && !w.featured).take(2),
    ].take(14).toList();
    final List<LitEntry> classics = <LitEntry>[
      ...works.where((LitEntry w) => w.featured),
      ...works.where((LitEntry w) => !w.featured),
    ].take(14).toList();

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
                actionLabel: onAll == null ? null : l10n.litSeeAll,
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
          writers: writers.length,
          works: works.length,
          onWriters: writers.isEmpty
              ? null
              : () => context.push(AppRoutes.literatureList(LitKind.writer)),
          onWorks: works.isEmpty
              ? null
              : () => context.push(AppRoutes.literatureList(LitKind.work)),
          onQuiz: writers.length < 4
              ? null
              : () => context.push(AppRoutes.literatureQuiz),
        ),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.literature.icon,
              title: l10n.litEmptyTitle,
              message: l10n.litEmptyBody,
            ),
          )
        else ...<Widget>[
          if (quote != null)
            Padding(
              padding: _side.copyWith(top: AppSpacing.lg),
              child: LineOfDayCard(quote: quote),
            ),
          section(l10n.litJourneyTitle, body: l10n.litJourneyBody),
          EraJourney(
            all: all,
            chosen: _era,
            onChosen: (LitEra e) => setState(() => _era = e),
          ),
          if (shelfWriters.isNotEmpty) ...<Widget>[
            section(
              l10n.litWriters,
              onAll: () =>
                  context.push(AppRoutes.literatureList(LitKind.writer)),
            ),
            WriterShelf(writers: shelfWriters, padding: _side),
          ],
          if (classics.isNotEmpty) ...<Widget>[
            section(
              l10n.litClassicsTitle,
              onAll: () => context.push(AppRoutes.literatureList(LitKind.work)),
            ),
            BookShelf(works: classics, padding: _side),
          ],
          if (firstList.isNotEmpty) ...<Widget>[
            section(l10n.litFirstsTitle, body: l10n.litFirstsBody),
            Padding(
              padding: _side.copyWith(right: AppSpacing.screenHorizontal),
              child: FirstsTimeline(entries: firstList),
            ),
          ],
          if (forms.isNotEmpty) ...<Widget>[
            section(l10n.litFormsTitle, body: l10n.litFormsBody),
            Padding(
              padding: _side,
              child: _FormGrid(forms: forms),
            ),
          ],
          if (writers.length >= 4)
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: const _QuizCard(),
            ),
          if (awards.isNotEmpty) ...<Widget>[
            section(l10n.litAwardsTitle),
            for (final LitEntry a in awards)
              Padding(
                padding: _side,
                child: LitTile(entry: a),
              ),
          ],
          if (institutions.isNotEmpty) ...<Widget>[
            section(l10n.litInstitutionsTitle),
            for (final LitEntry a in institutions)
              Padding(
                padding: _side,
                child: LitTile(entry: a),
              ),
          ],
          section(l10n.litShelfTitle),
          Padding(
            padding: _side,
            child: _ShelfCard(shelf: shelf, toRead: toRead),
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

/// The lamplit book, with a toran over it.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.writers,
    required this.works,
    this.onWriters,
    this.onWorks,
    this.onQuiz,
  });

  final int writers;
  final int works;
  final VoidCallback? onWriters;
  final VoidCallback? onWorks;
  final VoidCallback? onQuiz;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (writers > 0) l10n.litStatWriters(writers),
      if (works > 0) l10n.litStatWorks(works),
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
        color: const Color(0xFF1C1F3A),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 236,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSPothiScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 26, animate: true),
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
                    l10n.litHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.litHeroBody,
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
                    _HeroButton(
                      icon: Icons.edit_note_rounded,
                      label: l10n.litWriters,
                      onTap: onWriters,
                    ),
                    _HeroButton(
                      icon: Icons.menu_book_rounded,
                      label: l10n.litWorks,
                      onTap: onWorks,
                    ),
                    _HeroButton(
                      icon: Icons.quiz_outlined,
                      label: l10n.litQuiz,
                      onTap: onQuiz,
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
  const _HeroButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return const SizedBox.shrink();
    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: const Color(0xFF1C1F3A),
      ),
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

/// Forms grouped by family: verse, fiction, stage, prose, folk, scholarship.
class _FormGrid extends StatelessWidget {
  const _FormGrid({required this.forms});

  final List<LitEntry> forms;

  @override
  Widget build(BuildContext context) {
    final List<LitEntry> sorted = List<LitEntry>.of(forms)
      ..sort((LitEntry a, LitEntry b) {
        final int fa = a.info.form?.index ?? 999;
        final int fb = b.info.form?.index ?? 999;
        return fa.compareTo(fb);
      });
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int cols = c.maxWidth < 330 * scale ? 2 : 3;
        final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final LitEntry f in sorted)
              SizedBox(
                width: w,
                child: FormTile(entry: f),
              ),
          ],
        );
      },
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
          colors: <Color>[Color(0xFF3B3F8C), Color(0xFF24527A)],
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
                  l10n.litQuizCardTitle,
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.warmWhite,
                  ),
                ),
                Text(
                  l10n.litQuizCardBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: const Color(0xFF1C1F3A),
            ),
            onPressed: () => context.push(AppRoutes.literatureQuiz),
            child: Text(l10n.litQuizStart),
          ),
        ],
      ),
    );
  }
}

/// How much the user has read, and what waits to be read.
class _ShelfCard extends StatelessWidget {
  const _ShelfCard({required this.shelf, required this.toRead});

  final LiteratureShelf shelf;
  final List<LitEntry> toRead;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> counts = <String>[
      l10n.litShelfRead(shelf.count(ShelfMark.read)),
      l10n.litShelfToRead(shelf.count(ShelfMark.toRead)),
      l10n.litShelfLoved(shelf.count(ShelfMark.loved)),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            counts.join(' · '),
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (toRead.isEmpty)
            Text(
              l10n.litShelfEmpty,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            )
          else
            BookShelf(works: toRead),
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
            l10n.litSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.litSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.litSuggestButton),
          ),
        ],
      ),
    );
  }
}
