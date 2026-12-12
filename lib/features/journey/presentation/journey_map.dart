import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../journey_constants.dart';
import 'journey_map_layout.dart';

/// The journey map: six appliqué cloth patches, one per region (see
/// [JourneyMapLayout]; an illustration, not a geographic map). Explored
/// regions are coloured and stitched in gold; a running-stitch thread joins
/// them in the order they were explored and draws itself in; small knots
/// count the places marked "I've been here". Tapping a patch opens it.
class JourneyMap extends StatefulWidget {
  const JourneyMap({
    super.key,
    required this.exploredInOrder,
    required this.visitedCounts,
    required this.onOpen,
  });

  /// Explored regions, first explored first.
  final List<Region> exploredInOrder;

  /// Places marked visited, per region (regions without any can be absent).
  final Map<Region, int> visitedCounts;

  final ValueChanged<Region> onOpen;

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

class _JourneyMapState extends State<JourneyMap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: JourneyConstants.threadDraw,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _draw,
    curve: AppMotion.curveInOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.status == AnimationStatus.dismissed) _start();
  }

  @override
  void didUpdateWidget(JourneyMap old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.exploredInOrder, widget.exploredInOrder)) _start();
  }

  void _start() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _draw.value = 1;
    } else {
      _draw.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<Region> explored = widget.exploredInOrder.toSet();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final Size size = Size(
          c.maxWidth,
          c.maxWidth * JourneyMapLayout.aspect,
        );
        return SizedBox.fromSize(
          size: size,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _PatchPainter(
                        explored: explored,
                        visitedCounts: widget.visitedCounts,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _ThreadPainter(
                        order: widget.exploredInOrder,
                        progress: _progress,
                      ),
                    ),
                  ),
                ),
              ),
              for (final MapEntry<Region, RegionPatch> e
                  in JourneyMapLayout.patches.entries)
                _label(context, l10n, size, e.key, e.value, explored),
            ],
          ),
        );
      },
    );
  }

  Widget _label(
    BuildContext context,
    AppLocalizations l10n,
    Size size,
    Region region,
    RegionPatch patch,
    Set<Region> explored,
  ) {
    final bool isExplored = explored.contains(region);
    final int visited = widget.visitedCounts[region] ?? 0;
    final String name = region.label(l10n);
    final Color ink = isExplored ? AppColors.cream : AppColors.deepBrown;
    final double width = patch.rect.width * size.width - 12;
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final Color cloth = isExplored ? patch.color : _unexploredFill(patch);
    final TextStyle style = _fitWords(
      name,
      // Measure with the font the screen really uses.
      DefaultTextStyle.of(context).style.merge(
        AppTextStyles.body.copyWith(
          color: ink,
          fontSize: (size.width * 0.042).clamp(11.0, 16.0),
          fontWeight: FontWeight.w700,
          height: 1.2,
          // A halo in the cloth colour lifts the name off the thread.
          shadows: <Shadow>[
            for (int i = 0; i < 3; i++) Shadow(color: cloth, blurRadius: 4),
          ],
        ),
      ),
      width,
      scaler,
    );
    return Positioned(
      left: patch.rect.left * size.width,
      top: patch.rect.top * size.height,
      width: patch.rect.width * size.width,
      height: patch.rect.height * size.height,
      child: Semantics(
        button: true,
        label: <String>[
          name,
          isExplored ? l10n.journeyRegionExplored : l10n.journeyMapNotYet,
          if (visited > 0) l10n.journeyVisitedCount(visited),
        ].join(', '),
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => widget.onOpen(region),
            // Name in the upper part; knots and the thread node sit below.
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                6,
                6,
                6,
                patch.rect.height * size.height * (1 - _labelBottom),
              ),
              child: Center(
                // Wraps at the patch's width; shrinks only if still too tall.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: width,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          name,
                          textAlign: TextAlign.center,
                          textScaler: scaler,
                          style: style,
                        ),
                        if (isExplored)
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: AppColors.gold,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Unexplored cloth: warm white with a faint tint of the colour to unlock.
Color _unexploredFill(RegionPatch p) =>
    Color.alphaBlend(p.color.withValues(alpha: 0.08), AppColors.warmWhite);

/// Lowers [style]'s font size until every word of [text] fits on one line
/// of [maxWidth], so a name wraps between words, never inside one.
TextStyle _fitWords(
  String text,
  TextStyle style,
  double maxWidth,
  TextScaler scaler,
) {
  final List<String> words = text.split(' ');
  double size = style.fontSize ?? 14;
  while (size > 8) {
    final TextStyle s = style.copyWith(fontSize: size);
    final bool fits = words.every((String w) {
      final TextPainter p = TextPainter(
        text: TextSpan(text: w, style: s),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final bool ok = p.width <= maxWidth;
      p.dispose();
      return ok;
    });
    if (fits) return s;
    size -= 0.5;
  }
  return style.copyWith(fontSize: size);
}

/// Fractions of a patch's height: the name sits above [_labelBottom], the
/// visited knots at [_knotsAt], the thread passes through at [_threadAt].
const double _labelBottom = 0.60;
const double _knotsAt = 0.70;
const double _threadAt = 0.85;

Offset _at(RegionPatch p, Size size, double f) => Offset(
  p.rect.center.dx * size.width,
  (p.rect.top + p.rect.height * f) * size.height,
);

/// Where the thread passes through a patch: below its name.
Offset _anchor(RegionPatch p, Size size) => _at(p, size, _threadAt);

class _PatchPainter extends CustomPainter {
  const _PatchPainter({required this.explored, required this.visitedCounts});

  final Set<Region> explored;
  final Map<Region, int> visitedCounts;

  static const int _maxKnots = 6;

  @override
  void paint(Canvas canvas, Size size) {
    for (final MapEntry<Region, RegionPatch> e
        in JourneyMapLayout.patches.entries) {
      final RegionPatch patch = e.value;
      final Path outline = patch.outline(size);
      final bool on = explored.contains(e.key);

      // Cloth thickness: a soft darker copy underneath.
      canvas.drawPath(
        outline.shift(const Offset(0, 2.5)),
        Paint()
          ..color = AppColors.deepBrown.withValues(alpha: on ? 0.22 : 0.08),
      );
      canvas.drawPath(
        outline,
        Paint()..color = on ? patch.color : _unexploredFill(patch),
      );

      // Stitches just inside the edge.
      final Rect b = outline.getBounds();
      const double inset = 5;
      final Matrix4 shrink = Matrix4.identity()
        ..translateByDouble(b.center.dx, b.center.dy, 0, 1)
        ..scaleByDouble(
          (b.width - 2 * inset) / b.width,
          (b.height - 2 * inset) / b.height,
          1,
          1,
        )
        ..translateByDouble(-b.center.dx, -b.center.dy, 0, 1);
      _dashed(
        canvas,
        outline.transform(shrink.storage),
        Paint()
          ..color = on
              ? AppColors.gold
              : AppColors.mutedBrown.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = on ? 1.6 : 1.2
          ..strokeCap = StrokeCap.round,
        dash: 5,
        gap: 4,
      );

      // Knots for visited places.
      final int knots = (visitedCounts[e.key] ?? 0).clamp(0, _maxKnots);
      if (knots > 0) {
        final Offset a = _at(patch, size, _knotsAt);
        const double step = 9;
        final double start = a.dx - (knots - 1) * step / 2;
        final double y = a.dy;
        for (int i = 0; i < knots; i++) {
          final Offset o = Offset(start + i * step, y);
          canvas.drawCircle(o, 3.6, Paint()..color = AppColors.deepBrown);
          canvas.drawCircle(o, 2.4, Paint()..color = AppColors.cream);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PatchPainter old) =>
      !setEquals(old.explored, explored) ||
      !mapEquals(old.visitedCounts, visitedCounts);
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter({required this.order, required this.progress})
    : super(repaint: progress);

  final List<Region> order;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (order.length < 2) return;
    final List<Offset> points = <Offset>[
      for (final Region r in order) _anchor(JourneyMapLayout.patches[r]!, size),
    ];
    final Path full = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final Offset a = points[i - 1];
      final Offset b = points[i];
      // A gentle sag, like thread between two stitches.
      final Offset mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + 18);
      full.quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
    }

    final Path drawn = Path();
    final List<PathMetric> metrics = full.computeMetrics().toList();
    final double total = metrics.fold<double>(
      0,
      (double t, PathMetric m) => t + m.length,
    );
    double left = total * progress.value;
    for (final PathMetric m in metrics) {
      if (left <= 0) break;
      drawn.addPath(m.extractPath(0, left.clamp(0, m.length)), Offset.zero);
      left -= m.length;
    }

    // A pale underlay keeps the thread visible on every patch colour.
    _dashed(
      canvas,
      drawn,
      Paint()
        ..color = AppColors.cream
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
      dash: 8,
      gap: 5,
    );
    _dashed(
      canvas,
      drawn,
      Paint()
        ..color = AppColors.deepBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
      dash: 8,
      gap: 5,
    );
    for (final Offset p in points) {
      canvas.drawCircle(p, 5, Paint()..color = AppColors.cream);
      canvas.drawCircle(p, 3, Paint()..color = AppColors.deepBrown);
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) => !listEquals(old.order, order);
}

void _dashed(
  Canvas canvas,
  Path path,
  Paint paint, {
  required double dash,
  required double gap,
}) {
  for (final PathMetric m in path.computeMetrics()) {
    double d = 0;
    while (d < m.length) {
      canvas.drawPath(m.extractPath(d, (d + dash).clamp(0, m.length)), paint);
      d += dash + gap;
    }
  }
}
