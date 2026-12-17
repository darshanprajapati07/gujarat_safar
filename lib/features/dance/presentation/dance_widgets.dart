import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../events/application/events_providers.dart';
import '../../events/presentation/event_format.dart';
import '../application/dance_progress.dart';
import 'dance_art.dart';

/// Nine lamps in a row: one lights for each day of practice.
class NineLamps extends StatelessWidget {
  const NineLamps({super.key, required this.lit, this.height = 40});

  final int lit;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _LampsPainter(lit)),
    ),
  );
}

class _LampsPainter extends CustomPainter {
  const _LampsPainter(this.lit);
  final int lit;

  @override
  void paint(Canvas canvas, Size size) {
    const int n = DanceProgress.lamps;
    final double gap = size.width / n;
    final double r = (gap * 0.34).clamp(4.0, size.height * 0.36);
    for (int i = 0; i < n; i++) {
      paintDiya(
        canvas,
        Offset(gap * (i + 0.5), size.height - r * 0.3),
        r,
        lit: i < lit,
      );
    }
  }

  @override
  bool shouldRepaint(_LampsPainter old) => old.lit != lit;
}

/// A clay lamp (diya) resting on [base], [r] its half-width.
void paintDiya(Canvas canvas, Offset base, double r, {required bool lit}) {
  if (lit) {
    final Offset glow = base - Offset(0, r * 1.1);
    canvas.drawCircle(
      glow,
      r * 1.7,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            MotifColors.haldi.withValues(alpha: 0.65),
            MotifColors.haldi.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: glow, radius: r * 1.7)),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(base.dx - r, base.dy - r * 0.62)
      ..quadraticBezierTo(base.dx - r * 0.7, base.dy, base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + r * 0.7,
        base.dy,
        base.dx + r,
        base.dy - r * 0.62,
      )
      ..quadraticBezierTo(
        base.dx,
        base.dy - r * 0.3,
        base.dx - r,
        base.dy - r * 0.62,
      )
      ..close(),
    Paint()..color = lit ? MotifColors.mud : const Color(0xFF9B8577),
  );
  if (lit) {
    paintFlame(canvas, base - Offset(0, r * 0.5), r * 1.35);
  } else {
    canvas.drawLine(
      base - Offset(0, r * 0.5),
      base - Offset(0, r * 0.85),
      Paint()
        ..color = const Color(0xFF6E5A4E)
        ..strokeWidth = r * 0.16
        ..strokeCap = StrokeCap.round,
    );
  }
}

/// Practice progress, and the way into practising.
class PracticeCard extends ConsumerWidget {
  const PracticeCard({super.key, this.showButton = true});

  final bool showButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DanceProgress p = ref.watch(danceProgressProvider);
    final int lit = p.litLamps;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF1B2347), Color(0xFF42234A)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l10n.danceLampsTitle,
              style: AppTextStyles.heritageH3.copyWith(
                color: AppColors.warmWhite,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            lit == DanceProgress.lamps
                ? l10n.danceLampsDone
                : l10n.danceLampsBody,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightGold),
          ),
          const SizedBox(height: AppSpacing.sm),
          NineLamps(lit: lit, height: 46),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.danceLampsCount(lit),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.lightGold),
          ),
          if (showButton) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: MotifColors.haldi,
                foregroundColor: AppColors.deepBrown,
              ),
              onPressed: () => context.push(AppRoutes.dancePractice()),
              icon: const Icon(Icons.graphic_eq_rounded),
              label: Text(l10n.dancePractise),
            ),
          ],
        ],
      ),
    );
  }
}

/// One festival: date, name, and how long until it starts.
class DanceEventTile extends ConsumerWidget {
  const DanceEventTile({super.key, required this.event});

  final FestivalEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? place = event.location?.resolve(locale);
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.eventItem(event.id)),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              EventDateBlock(event: event),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      event.title.resolve(locale),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      <String>[
                        ?place,
                        eventCountdown(l10n, event, ref.watch(todayProvider)),
                      ].join(' · '),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.maroon),
            ],
          ),
        ),
      ),
    );
  }
}
