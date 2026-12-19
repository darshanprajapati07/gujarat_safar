import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/people_info.dart';
import '../application/people_providers.dart';
import '../domain/people.dart';
import 'people_presentation.dart';

/// "Who am I?": read the clues (remembered for, born in, born when) and
/// pick the person from four.
class PeopleQuizScreen extends ConsumerStatefulWidget {
  const PeopleQuizScreen({super.key, this.seed});

  /// For tests: a fixed round.
  final int? seed;

  @override
  ConsumerState<PeopleQuizScreen> createState() => _QuizState();
}

class _QuizState extends ConsumerState<PeopleQuizScreen> {
  List<PsQuestion>? _qs;
  int _at = 0;
  int _right = 0;
  String? _picked;

  void _start(List<PsEntry> all) {
    setState(() {
      _qs = buildQuiz(all, seed: widget.seed ?? math.Random().nextInt(1 << 20));
      _at = 0;
      _right = 0;
      _picked = null;
    });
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
      final List<PsQuestion> qs = _qs ?? const <PsQuestion>[];
      if (qs.isEmpty) {
        body = Center(
          child: GSEmptyState(
            icon: Icons.quiz_outlined,
            title: l10n.psEmptyTitle,
            message: l10n.psEmptyBody,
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
      appBar: AppBar(title: Text(l10n.psQuizTitle)),
      body: body,
    );
  }

  Widget _question(PsQuestion q, int total) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final PeopleInfo info = q.answer.info;
    final bool answered = _picked != null;
    final bool right = _picked == q.answer.id;
    final List<String> clues = <String>[
      l10n.psClueRoles(info.roles.map((PsRole r) => r.label(l10n)).join(', ')),
      if (info.birthplace case final b?) l10n.psClueBornIn(b.resolve(locale)),
      if (info.born case final int y) l10n.psClueBorn(psNum(context, y)),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
      children: <Widget>[
        LinearProgressIndicator(
          value: (_at + (answered ? 1 : 0)) / total,
          color: AppColors.maroon,
          backgroundColor: AppColors.border,
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF1DC),
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.psQuizBody,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final String c in clues)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Icon(
                          Icons.local_fire_department,
                          size: 16,
                          color: AppColors.terracotta,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(child: Text(c, style: AppTextStyles.title)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final PsEntry e in q.choices)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _Option(
              label: e.title.resolve(locale),
              state: !answered
                  ? null
                  : e.id == q.answer.id
                  ? true
                  : e.id == _picked
                  ? false
                  : null,
              onTap: answered
                  ? null
                  : () => setState(() {
                      _picked = e.id;
                      if (e.id == q.answer.id) _right++;
                    }),
            ),
          ),
        if (answered) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              right
                  ? l10n.psQuizRight
                  : l10n.psQuizWrong(q.answer.title.resolve(locale)),
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                color: right ? AppColors.green : AppColors.maroon,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push(AppRoutes.cultureItem(q.answer.id)),
                  child: Text(l10n.psQuizOpen),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: () => setState(() {
                    _at++;
                    _picked = null;
                  }),
                  child: Text(l10n.psQuizNext),
                ),
              ),
            ],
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
            const Icon(
              Icons.emoji_events_outlined,
              size: 72,
              color: AppColors.gold,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.psQuizScore(right, total),
              style: AppTextStyles.heritageH2,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAgain,
              icon: const Icon(Icons.replay),
              label: Text(l10n.psQuizAgain),
            ),
          ],
        ),
      ),
    );
  }
}
