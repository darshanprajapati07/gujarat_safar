import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../application/literature_providers.dart';
import '../domain/literature.dart';
import 'literature_art.dart';
import 'literature_widgets.dart';

/// "Who wrote it?": eight questions built from published works, lines and
/// pen names, four writers to choose from each time.
class LiteratureQuizScreen extends ConsumerStatefulWidget {
  const LiteratureQuizScreen({super.key, this.random});

  /// For tests.
  final math.Random? random;

  @override
  ConsumerState<LiteratureQuizScreen> createState() =>
      _LiteratureQuizScreenState();
}

class _LiteratureQuizScreenState extends ConsumerState<LiteratureQuizScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  List<QuizQuestion>? _questions;
  int _at = 0;
  int _right = 0;
  String? _picked;

  void _start(List<LitEntry> all) {
    setState(() {
      _questions = buildQuiz(all, random: _random);
      _at = 0;
      _right = 0;
      _picked = null;
    });
  }

  void _pick(QuizQuestion q, String id) {
    if (_picked != null) return;
    setState(() {
      _picked = id;
      if (id == q.answer.id) _right++;
    });
  }

  void _next() => setState(() {
    _at++;
    _picked = null;
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<LitEntry>? all = ref.watch(literatureProvider).value;
    if (all != null && _questions == null) {
      // Built once the entries arrive; again only on "play again".
      _questions = buildQuiz(all, random: _random);
    }
    final List<QuizQuestion>? qs = _questions;
    Widget body;
    if (all == null || qs == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else if (qs.isEmpty) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.quiz_outlined,
          title: l10n.litQuizTooFew,
        ),
      );
    } else if (_at >= qs.length) {
      body = _Done(right: _right, total: qs.length, onAgain: () => _start(all));
    } else {
      body = _Question(
        question: qs[_at],
        index: _at,
        total: qs.length,
        picked: _picked,
        onPick: (String id) => _pick(qs[_at], id),
        onNext: _next,
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.litQuizTitle)),
      body: AnimatedSwitcher(
        duration: AppMotion.resolve(context, AppMotion.standard),
        child: KeyedSubtree(
          key: ValueKey<String>('$_at-${qs?.length}'),
          child: body,
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({
    required this.question,
    required this.index,
    required this.total,
    required this.picked,
    required this.onPick,
    required this.onNext,
  });

  final QuizQuestion question;
  final int index;
  final int total;
  final String? picked;
  final ValueChanged<String> onPick;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final QuizQuestion q = question;
    final String ask = switch (q.ask) {
      QuizAsk.wroteWork => l10n.litQuizAskWork,
      QuizAsk.saidLine => l10n.litQuizAskLine,
      QuizAsk.penName => l10n.litQuizAskPen,
    };
    final bool answered = picked != null;
    final bool right = picked == q.answer.id;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < total; i++)
              Expanded(
                child: Container(
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i <= index ? AppColors.maroon : AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.litQuizProgress(index + 1, total),
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF1DA),
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.gold, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                ask,
                style: AppTextStyles.overline.copyWith(
                  color: AppColors.terracotta,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (q.work case final LitEntry w) ...<Widget>[
                    GSBookCover(entry: w, width: 54, showTitle: false),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      // A line is always shown as written.
                      q.ask == QuizAsk.saidLine
                          ? q.subject.gu
                          : q.subject.resolve(locale),
                      style: const TextStyle(
                        fontFamily: AppFontFamilies.serifGujarati,
                        fontSize: 21,
                        height: 1.6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBrown,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final LitEntry c in q.choices)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _Choice(
              writer: c,
              state: !answered
                  ? _ChoiceState.open
                  : c.id == q.answer.id
                  ? _ChoiceState.right
                  : c.id == picked
                  ? _ChoiceState.wrong
                  : _ChoiceState.faded,
              onTap: () => onPick(c.id),
            ),
          ),
        if (answered) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              right
                  ? l10n.litQuizRight
                  : l10n.litQuizWrong(q.answer.title.resolve(locale)),
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                color: right ? AppColors.green : AppColors.maroon,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              if (q.work case final LitEntry w)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => openLit(context, w.id),
                    child: Text(l10n.litQuizOpen),
                  ),
                ),
              if (q.work != null) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: FilledButton(
                  onPressed: onNext,
                  child: Text(l10n.litQuizNext),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

enum _ChoiceState { open, right, wrong, faded }

class _Choice extends StatelessWidget {
  const _Choice({
    required this.writer,
    required this.state,
    required this.onTap,
  });

  final LitEntry writer;
  final _ChoiceState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final (Color bg, Color edge, IconData? mark) = switch (state) {
      _ChoiceState.open => (AppColors.warmWhite, AppColors.border, null),
      _ChoiceState.right => (
        AppColors.green.withValues(alpha: 0.12),
        AppColors.green,
        Icons.check_circle_rounded,
      ),
      _ChoiceState.wrong => (
        AppColors.lightMaroon,
        AppColors.maroon,
        Icons.cancel_rounded,
      ),
      _ChoiceState.faded => (
        AppColors.warmWhite.withValues(alpha: 0.6),
        AppColors.border,
        null,
      ),
    };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: edge, width: 1.5),
      ),
      child: InkWell(
        customBorder: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
        ),
        onTap: state == _ChoiceState.open ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              GSWriterSeal(entry: writer, size: 44),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  writer.title.resolve(locale),
                  style: AppTextStyles.title,
                ),
              ),
              if (mark != null) Icon(mark, color: edge),
            ],
          ),
        ),
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.right,
    required this.total,
    required this.onAgain,
  });

  final int right;
  final int total;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double share = total == 0 ? 0 : right / total;
    final String praise = share >= 0.75
        ? l10n.litQuizPraiseHigh
        : share >= 0.4
        ? l10n.litQuizPraiseMid
        : l10n.litQuizPraiseLow;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(
              width: 240,
              height: 160,
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                child: GSPothiScene(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.litQuizDone, style: AppTextStyles.heritageH1),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.litQuizScore(right, total),
              style: AppTextStyles.h3.copyWith(color: AppColors.maroon),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              praise,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAgain,
              icon: const Icon(Icons.replay_rounded),
              label: Text(l10n.litQuizAgain),
            ),
          ],
        ),
      ),
    );
  }
}
