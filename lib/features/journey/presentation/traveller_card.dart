import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../passport/application/passport_provider.dart';
import '../domain/traveller_level.dart';

String travellerLevelName(AppLocalizations l10n, int level) => switch (level) {
  0 => l10n.travellerLevel0,
  1 => l10n.travellerLevel1,
  2 => l10n.travellerLevel2,
  3 => l10n.travellerLevel3,
  4 => l10n.travellerLevel4,
  _ => l10n.travellerLevel5,
};

/// The Journey tab's header: the traveller's level, points towards the
/// next one, and rings for regions, categories and visits.
class TravellerCard extends ConsumerWidget {
  const TravellerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TravellerProgress p = ref.watch(travellerProvider);
    final String name = travellerLevelName(l10n, p.level);
    final bool still = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xl)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.maroon, AppColors.darkMaroon],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.maroon.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSToran(height: 26),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.xs,
              0,
            ),
            child: Row(
              children: <Widget>[
                _LevelBadge(level: p.level),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    container: true,
                    label:
                        '${l10n.travellerLevelLabel(p.level + 1)}: $name, '
                        '${l10n.travellerPoints(p.points)}',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.travellerLevelLabel(p.level + 1).toUpperCase(),
                          style: AppTextStyles.overline.copyWith(
                            color: AppColors.gold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          name,
                          style: AppTextStyles.heritageH2.copyWith(
                            color: AppColors.warmWhite,
                            height: 1.25,
                          ),
                        ),
                        Text(
                          l10n.travellerPoints(p.points),
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.lightGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.travellerHowTitle,
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.lightGold,
                  ),
                  onPressed: () => showTravellerHelp(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpacing.sm),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: p.levelFraction),
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double v, _) => ClipRRect(
                    borderRadius: AppRadius.pillBorder,
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      color: AppColors.gold,
                      backgroundColor: AppColors.warmWhite.withValues(
                        alpha: 0.18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  p.isTop
                      ? l10n.travellerMax
                      : l10n.travellerNext(
                          p.toNext,
                          travellerLevelName(l10n, p.level + 1),
                        ),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
          Container(
            color: AppColors.darkMaroon.withValues(alpha: 0.55),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: ProgressRing(
                    value: p.regions,
                    goal: TravellerProgress.regionsGoal,
                    label: l10n.ringRegions,
                    icon: Icons.map_outlined,
                  ),
                ),
                Expanded(
                  child: ProgressRing(
                    value: p.categories,
                    goal: TravellerProgress.categoriesGoal,
                    label: l10n.ringCategories,
                    icon: Icons.palette_outlined,
                  ),
                ),
                Expanded(
                  child: ProgressRing(
                    value: p.visits,
                    goal: TravellerProgress.visitsGoal,
                    label: l10n.ringVisits,
                    icon: Icons.where_to_vote_outlined,
                    showGoal: false,
                  ),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 8),
        ],
      ),
    );
  }
}

/// The level number on a cream disc ringed in gold, with a small mirror.
class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 64,
        height: 64,
        child: Stack(
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cream,
                border: Border.all(color: AppColors.gold, width: 3),
              ),
              child: Text(
                '${level + 1}',
                style: AppTextStyles.heritageH1.copyWith(
                  color: AppColors.maroon,
                  height: 1.1,
                ),
              ),
            ),
            const Positioned(right: 0, bottom: 0, child: GSAbhla(size: 20)),
          ],
        ),
      ),
    );
  }
}

/// A gold ring filling towards [goal], with the count inside and a label.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.goal,
    required this.label,
    required this.icon,
    this.showGoal = true,
  });

  final int value;
  final int goal;
  final String label;
  final IconData icon;

  /// False for open-ended counts (visits): the ring still fills towards
  /// [goal], but only the count is written.
  final bool showGoal;

  @override
  Widget build(BuildContext context) {
    final double fraction = goal == 0 ? 0 : (value / goal).clamp(0.0, 1.0);
    final bool still = MediaQuery.disableAnimationsOf(context);
    final String count = showGoal ? '$value/$goal' : '$value';
    return Semantics(
      container: true,
      label: '$label: $count',
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: fraction),
            duration: still
                ? Duration.zero
                : const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double v, Widget? child) =>
                CustomPaint(painter: _RingPainter(v), child: child),
            child: SizedBox(
              width: 64,
              height: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 16, color: AppColors.gold),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      count,
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.warmWhite,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.lightGold),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = math.min(size.width, size.height) / 2 - 3;
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = AppColors.warmWhite.withValues(alpha: 0.16);
    canvas.drawCircle(c, r, track);
    // Running stitch just inside, like the cloth patches on the map.
    final Paint stitch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.gold.withValues(alpha: 0.35);
    const int n = 28;
    for (int i = 0; i < n; i += 2) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - 6),
        i * 2 * math.pi / n,
        math.pi / n,
        false,
        stitch,
      );
    }
    if (fraction <= 0) return;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.gold;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

/// How points are earned, and the levels.
Future<void> showTravellerHelp(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  Widget rule(IconData icon, String text, int pts) => ListTile(
    dense: true,
    leading: Icon(icon, color: AppColors.terracotta),
    title: Text(text, style: AppTextStyles.body),
    trailing: Text(
      '+$pts',
      style: AppTextStyles.title.copyWith(color: AppColors.green),
    ),
  );
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.warmWhite,
    builder: (BuildContext sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.travellerHowTitle, style: AppTextStyles.heritageH3),
            const SizedBox(height: AppSpacing.xs),
            rule(
              Icons.map_outlined,
              l10n.travellerHowRegion,
              TravellerProgress.regionPoints,
            ),
            rule(
              Icons.where_to_vote_outlined,
              l10n.travellerHowVisit,
              TravellerProgress.visitPoints,
            ),
            rule(
              Icons.palette_outlined,
              l10n.travellerHowCategory,
              TravellerProgress.categoryPoints,
            ),
            rule(
              Icons.menu_book_outlined,
              l10n.travellerHowPage,
              TravellerProgress.pagePoints,
            ),
            const Divider(),
            for (int i = 0; i < TravellerProgress.thresholds.length; i++)
              ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.lightMaroon,
                  child: Text(
                    '${i + 1}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.maroon,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(
                  travellerLevelName(l10n, i),
                  style: AppTextStyles.body,
                ),
                trailing: Text(
                  l10n.travellerPoints(TravellerProgress.thresholds[i]),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.travellerHowNote,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
