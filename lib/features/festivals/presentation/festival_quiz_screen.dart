import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_info.dart';
import '../application/festival_providers.dart';
import '../domain/festival.dart';
import 'festival_art.dart';
import 'festival_presentation.dart';

/// "Which month?": see a festival, pick its Gujarati month from four.
class FestivalQuizScreen extends ConsumerStatefulWidget {
  const FestivalQuizScreen({super.key, this.random});

  /// For tests: a fixed shuffle.
  final math.Random? random;

  @override
  ConsumerState<FestivalQuizScreen> createState() => _QuizState();
}

class _QuizState extends ConsumerState<FestivalQuizScreen> {
  List<MonthQuestion>? _qs;
  int _at = 0;
  int _right = 0;
  GujMonth? _picked;

  void _start(List<FestEntry> all) {
    setState(() {
      _qs = monthQuiz(all, widget.random ?? math.Random());
      _at = 0;
      _right = 0;
      _picked = null;
    });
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
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      if (_qs == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _qs == null) _start(all);
        });
      }
      final List<MonthQuestion> qs = _qs ?? const <MonthQuestion>[];
      if (qs.length < 4) {
        body = Center(
          child: GSEmptyState(
            icon: Icons.quiz_outlined,
            title: l10n.festEmptyTitle,
            message: l10n.festEmptyBody,
          ),
        );
      } else if (_at >= qs.length) {
        body = _Done(
          right: _right,
          total: qs.length,
          onAgain: () => _start(all),
        );
      } else {
        body = _question(qs[_at], qs.length);
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.festQuizTitle)),
      body: body,
    );
  }

  Widget _question(MonthQuestion q, int total) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = festInk(q.festival);
    final String name = q.festival.title.resolve(locale);
    final bool answered = _picked != null;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
      children: <Widget>[
        LinearProgressIndicator(
          value: (_at + (answered ? 1 : 0)) / total,
          color: ink,
          backgroundColor: AppColors.border,
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: GSFestMotif(motif: q.festival.info.motif, ink: ink, size: 96),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.festQuizQuestion(name),
          textAlign: TextAlign.center,
          style: AppTextStyles.heritageH3,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final GujMonth m in q.options)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _Option(
              label: '${m.label(l10n)} · ${m.ritu.label(l10n)}',
              state: !answered
                  ? null
                  : m == q.answer
                  ? true
                  : m == _picked
                  ? false
                  : null,
              onTap: answered
                  ? null
                  : () => setState(() {
                      _picked = m;
                      if (m == q.answer) _right++;
                    }),
            ),
          ),
        if (answered) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              _picked == q.answer
                  ? l10n.festQuizRight
                  : l10n.festQuizWrong(q.answer.label(l10n)),
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                color: _picked == q.answer ? AppColors.green : AppColors.maroon,
              ),
            ),
          ),
          if (tithiText(q.festival.info, l10n, locale) case final String t)
            Text(
              t,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: ink),
            ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: () => setState(() {
              _at++;
              _picked = null;
            }),
            child: Text(l10n.festQuizNext),
          ),
        ],
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.state, this.onTap});

  final String label;

  /// true: the right answer; false: picked and wrong; null: neither.
  final bool? state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color edge = switch (state) {
      true => AppColors.green,
      false => AppColors.maroon,
      null => AppColors.border,
    };
    return Material(
      color: switch (state) {
        true => AppColors.green.withValues(alpha: 0.12),
        false => AppColors.lightMaroon,
        null => AppColors.warmWhite,
      },
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: edge, width: state == null ? 1 : 2),
      ),
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(child: Text(label, style: AppTextStyles.title)),
              if (state == true)
                const Icon(Icons.check_circle, color: AppColors.green),
              if (state == false)
                const Icon(Icons.cancel, color: AppColors.maroon),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const GSFestMotif(
              motif: FestMotif.diya,
              ink: AppColors.maroon,
              size: 96,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.festQuizScore(right, total),
              style: AppTextStyles.heritageH2,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.festQuizDone,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAgain,
              icon: const Icon(Icons.replay),
              label: Text(l10n.festQuizAgain),
            ),
          ],
        ),
      ),
    );
  }
}
