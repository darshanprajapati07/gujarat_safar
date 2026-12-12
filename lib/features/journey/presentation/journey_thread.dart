import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../journey_constants.dart';

/// A decorative thread through the six regions, in a fixed zigzag. It is NOT
/// a map: nothing here is placed geographically. A segment is stitched only
/// between two neighbouring regions the user has explored.
///
/// Needs a Material ancestor (for the label ink).
class JourneyThread extends StatefulWidget {
  const JourneyThread({
    super.key,
    required this.explored,
    required this.onOpen,
  });

  final Set<Region> explored;
  final ValueChanged<Region> onOpen;

  @override
  State<JourneyThread> createState() => _JourneyThreadState();
}

class _JourneyThreadState extends State<JourneyThread>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final Animation<double> _progress =
  CurvedAnimation(parent: _controller, curve: AppMotion.curveInOut);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Zero duration when the user turned animations off.
    _controller.duration =
        AppMotion.resolve(context, JourneyConstants.threadDraw);
    if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(JourneyThread old) {
    super.didUpdateWidget(old);
    if (!setEquals(old.explored, widget.explored)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const List<Region> regions = Region.values;
    final double rowHeight = math.max(
      JourneyConstants.rowMinHeight,
      MediaQuery.textScalerOf(context).scale(JourneyConstants.rowTextReference),
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final List<Offset> centers = <Offset>[
          for (int i = 0; i < regions.length; i++)
            Offset(
              width *
                  (i.isEven
                      ? JourneyConstants.leftFraction
                      : JourneyConstants.rightFraction),
              rowHeight * (i + 0.5),
            ),
        ];
        final List<bool> explored = <bool>[
          for (final Region r in regions) widget.explored.contains(r),
        ];
        const double reach =
            JourneyConstants.ringRadius + JourneyConstants.labelGap;

        return SizedBox(
          height: rowHeight * regions.length,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (BuildContext context, Widget? _) => CustomPaint(
                      painter: _ThreadPainter(
                        centers: centers,
                        explored: explored,
                        progress: _progress.value,
                      ),
                    ),
                  ),
                ),
              ),
              for (int i = 0; i < regions.length; i++)
                Positioned(
                  top: rowHeight * i,
                  height: rowHeight,
                  left: i.isEven ? centers[i].dx + reach : 0,
                  right: i.isEven ? 0 : width - centers[i].dx + reach,
                  child: _RegionLabel(
                    region: regions[i],
                    explored: explored[i],
                    alignEnd: i.isOdd,
                    onTap: () => widget.onOpen(regions[i]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RegionLabel extends StatelessWidget {
  const _RegionLabel({
    required this.region,
    required this.explored,
    required this.alignEnd,
    required this.onTap,
  });

  final Region region;
  final bool explored;
  final bool alignEnd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = region.label(l10n);
    // State is stated in words, never by colour alone.
    final String state =
    explored ? l10n.journeyRegionExplored : l10n.journeyRegionPending;
    final TextAlign align = alignEnd ? TextAlign.right : TextAlign.left;

    return Semantics(
      button: true,
      label: '$name, $state',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: AppRadius.buttonBorder,
        onTap: onTap,
        child: Align(
          alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
              alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  textAlign: align,
                  style: AppTextStyles.heritageH3.copyWith(fontSize: 16),
                ),
                Text(
                  state,
                  textAlign: align,
                  style: AppTextStyles.caption.copyWith(
                    color: explored ? AppColors.maroon : AppColors.mutedBrown,
                    fontWeight: explored ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter({
    required this.centers,
    required this.explored,
    required this.progress,
  });

  final List<Offset> centers;
  final List<bool> explored;
  final double progress;

  static Path _segment(Offset a, Offset b) {
    final double mid = (a.dy + b.dy) / 2;
    return Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(a.dx, mid, b.dx, mid, b.dx, b.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = JourneyConstants.baseStroke
      ..color = AppColors.border;
    final Paint thread = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = JourneyConstants.threadStroke
      ..color = AppColors.maroon;

    final int segments = centers.length - 1;
    final List<Path> paths = <Path>[
      for (int i = 0; i < segments; i++) _segment(centers[i], centers[i + 1]),
    ];
    for (final Path p in paths) {
      canvas.drawPath(p, base);
    }

    // Stitched segments: both ends explored. They draw one after another.
    final List<int> active = <int>[
      for (int i = 0; i < segments; i++)
        if (explored[i] && explored[i + 1]) i,
    ];
    final double total = progress * active.length;
    for (int k = 0; k < active.length; k++) {
      final double fraction = (total - k).clamp(0.0, 1.0).toDouble();
      if (fraction <= 0) continue;
      for (final PathMetric metric in paths[active[k]].computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * fraction), thread);
      }
    }

    for (int i = 0; i < centers.length; i++) {
      if (explored[i]) {
        canvas
          ..drawCircle(
            centers[i],
            JourneyConstants.ringRadius,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = AppColors.gold,
          )
          ..drawCircle(
            centers[i],
            JourneyConstants.nodeRadius,
            Paint()..color = AppColors.maroon,
          )
          ..drawCircle(
            centers[i],
            JourneyConstants.innerDotRadius,
            Paint()..color = AppColors.cream,
          );
      } else {
        canvas
          ..drawCircle(
            centers[i],
            JourneyConstants.nodeRadius,
            Paint()..color = AppColors.warmWhite,
          )
          ..drawCircle(
            centers[i],
            JourneyConstants.nodeRadius,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = AppColors.mutedBrown,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.progress != progress ||
          !listEquals(old.centers, centers) ||
          !listEquals(old.explored, explored);
}