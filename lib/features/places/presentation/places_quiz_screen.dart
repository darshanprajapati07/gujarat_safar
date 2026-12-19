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
import '../../../models/place_info.dart';
import '../../../models/localized_text.dart';
import '../application/places_providers.dart';
import '../domain/places.dart';
import 'places_art.dart';
import 'places_presentation.dart';
import 'places_widgets.dart';

/// "Which district?": see a place, pick its district from four.
class PlacesQuizScreen extends ConsumerStatefulWidget {
  const PlacesQuizScreen({super.key, this.random});

  /// For tests: a fixed shuffle.
  final math.Random? random;

  @override
  ConsumerState<PlacesQuizScreen> createState() => _PlQuizState();
}

class _PlQuizState extends ConsumerState<PlacesQuizScreen> {
  List<DistrictQuestion>? _qs;
  int _at = 0;
  int _right = 0;
  LocalizedText? _picked;

  void _start(List<PlEntry> all) {
    setState(() {
      _qs = districtQuiz(all, widget.random ?? math.Random());
      _at = 0;
      _right = 0;
      _picked = null;
    });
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
      final List<DistrictQuestion> qs = _qs ?? const <DistrictQuestion>[];
      if (qs.length < 4) {
        body = Center(
          child: GSEmptyState(
            icon: Icons.quiz_outlined,
            title: l10n.plEmptyTitle,
            message: l10n.plEmptyBody,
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
      appBar: AppBar(title: Text(l10n.plQuizTitle)),
      body: body,
    );
  }

  Widget _question(DistrictQuestion q, int total) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = plInk(q.place);
    final String name = q.place.title.resolve(locale);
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
          child: GSPlMotif(motif: plMotif(q.place), ink: ink, size: 96),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.plQuizQuestion(name),
          textAlign: TextAlign.center,
          style: AppTextStyles.heritageH3,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final LocalizedText m in q.options)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _Option(
              label: m.resolve(locale),
              state: !answered
                  ? null
                  : m.gu == q.answer.gu
                  ? true
                  : m.gu == _picked?.gu
                  ? false
                  : null,
              onTap: answered
                  ? null
                  : () => setState(() {
                      _picked = m;
                      if (m.gu == q.answer.gu) _right++;
                    }),
            ),
          ),
        if (answered) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              _picked?.gu == q.answer.gu
                  ? l10n.herQuizRight
                  : l10n.plQuizWrong(q.answer.resolve(locale)),
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                color: _picked?.gu == q.answer.gu
                    ? AppColors.green
                    : AppColors.maroon,
              ),
            ),
          ),
          if (plLine(q.place, locale) case final String t)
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
            child: Text(l10n.herQuizNext),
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
            const GSPlMotif(
              motif: PlMotif.hill,
              ink: AppColors.maroon,
              size: 96,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.herQuizScore(right, total),
              style: AppTextStyles.heritageH2,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.plQuizDone,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAgain,
              icon: const Icon(Icons.replay),
              label: Text(l10n.herQuizAgain),
            ),
          ],
        ),
      ),
    );
  }
}
