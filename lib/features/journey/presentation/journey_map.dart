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

/// The journey map: a hand-stitched Gujarat (see [GujaratMapGeometry]; an
/// artistic illustration, not survey data) whose six regions are cloth
/// pieces. Explored regions take their colour and gold stitching; a
/// running-stitch thread joins them in the order they were explored and
/// draws itself in; small knots count the places marked "I've been here".
/// Tapping a region opens it.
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
          c.maxWidth * GujaratMapGeometry.aspect,
        );
        final GujaratMapShapes shapes = GujaratMapShapes.of(size);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Screen readers use each region's own labelled button instead.
          excludeFromSemantics: true,
          onTapUp: (TapUpDetails d) {
            final Region? r = shapes.regionAt(d.localPosition);
            if (r != null) widget.onOpen(r);
          },
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _MapPainter(
                          shapes: shapes,
                          explored: explored,
                          visitedCounts: widget.visitedCounts,
                          seaName: l10n.journeyMapSea,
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
                          shapes: shapes,
                          order: widget.exploredInOrder,
                          progress: _progress,
                        ),
                      ),
                    ),
                  ),
                ),
                for (final Region r in Region.values)
                  _label(context, l10n, shapes, r, explored.contains(r)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _label(
    BuildContext context,
    AppLocalizations l10n,
    GujaratMapShapes shapes,
    Region region,
    bool isExplored,
  ) {
    final RegionMarks marks = GujaratMapGeometry.marks[region]!;
    final Size size = shapes.size;
    final int visited = widget.visitedCounts[region] ?? 0;
    final String name = region.label(l10n);
    final Color cloth = isExplored ? marks.color : _unexploredFill(marks.color);
    final Color ink = isExplored ? AppColors.cream : AppColors.deepBrown;
    final double width = marks.labelWidth * size.width;
    // Each name is also a button, so keep it at least a 48 px target.
    final double boxWidth = width < 48 ? 48 : width;
    final double height = size.height * 0.16 < 48 ? 48 : size.height * 0.16;
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final TextStyle style = _fitWords(
      name,
      // Measure with the font the screen really uses.
      DefaultTextStyle.of(context).style.merge(
        AppTextStyles.body.copyWith(
          color: ink,
          fontSize: (size.width * 0.036).clamp(10.0, 15.0),
          fontWeight: FontWeight.w700,
          height: 1.15,
          // A halo in the cloth colour lifts the name off the thread.
          shadows: <Shadow>[
            for (int i = 0; i < 3; i++) Shadow(color: cloth, blurRadius: 3),
          ],
        ),
      ),
      width,
      scaler,
    );
    final Offset at = shapes.at(marks.label);
    return Positioned(
      left: at.dx - boxWidth / 2,
      top: at.dy - height / 2,
      width: boxWidth,
      height: height,
      child: Semantics(
        button: true,
        label: <String>[
          name,
          isExplored ? l10n.journeyRegionExplored : l10n.journeyMapNotYet,
          if (visited > 0) l10n.journeyVisitedCount(visited),
        ].join(', '),
        onTap: () => widget.onOpen(region),
        excludeSemantics: true,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: width,
              child: Text(
                name,
                textAlign: TextAlign.center,
                textScaler: scaler,
                style: style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Unexplored cloth: warm white with a faint tint of the colour to unlock.
Color _unexploredFill(Color c) =>
    Color.alphaBlend(c.withValues(alpha: 0.16), AppColors.warmWhite);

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

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.shapes,
    required this.explored,
    required this.visitedCounts,
    required this.seaName,
  });

  final GujaratMapShapes shapes;
  final Set<Region> explored;
  final Map<Region, int> visitedCounts;
  final String seaName;

  static const int _maxKnots = 6;

  @override
  void paint(Canvas canvas, Size size) {
    _sea(canvas, size);

    // Cloth thickness: a soft shadow under the whole state.
    canvas.drawPath(
      shapes.outline.shift(const Offset(0, 3)),
      Paint()
        ..color = AppColors.deepBrown.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    for (final MapEntry<Region, Path> e in shapes.regions.entries) {
      final RegionMarks marks = GujaratMapGeometry.marks[e.key]!;
      final bool on = explored.contains(e.key);
      final Path piece = e.value;
      canvas.drawPath(
        piece,
        Paint()..color = on ? marks.color : _unexploredFill(marks.color),
      );
      // Running stitch just inside each piece's edge; explored cloth also
      // gets a light Bandhani (tie-dye) dot pattern.
      canvas.save();
      canvas.clipPath(piece);
      if (on) _bandhani(canvas, piece.getBounds(), size.width);
      _dashed(
        canvas,
        piece,
        Paint()
          ..color = on
              ? AppColors.gold
              : AppColors.mutedBrown.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = on ? 3.2 : 2.4
          ..strokeCap = StrokeCap.round,
        dash: 4,
        gap: 3.5,
      );
      canvas.restore();
    }

    // Seams between pieces, then the outer edge.
    for (final Path piece in shapes.regions.values) {
      canvas.drawPath(
        piece,
        Paint()
          ..color = AppColors.cream
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    canvas.drawPath(
      shapes.outline,
      Paint()
        ..color = AppColors.deepBrown.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round,
    );

    // Knots for visited places.
    for (final MapEntry<Region, int> e in visitedCounts.entries) {
      final int knots = e.value.clamp(0, _maxKnots);
      if (knots == 0) continue;
      final Offset a = shapes.at(GujaratMapGeometry.marks[e.key]!.knots);
      const double step = 8;
      final double start = a.dx - (knots - 1) * step / 2;
      for (int i = 0; i < knots; i++) {
        final Offset o = Offset(start + i * step, a.dy);
        canvas.drawCircle(o, 3.4, Paint()..color = AppColors.deepBrown);
        canvas.drawCircle(o, 2.2, Paint()..color = AppColors.cream);
      }
    }
  }

  void _bandhani(Canvas canvas, Rect bounds, double mapWidth) {
    final double step = (mapWidth * 0.03).clamp(7.0, 14.0);
    final Paint dot = Paint()..color = AppColors.cream.withValues(alpha: 0.22);
    int row = 0;
    for (double y = bounds.top; y <= bounds.bottom; y += step * 0.866) {
      final double shift = row.isOdd ? step / 2 : 0;
      for (double x = bounds.left + shift; x <= bounds.right; x += step) {
        canvas.drawCircle(Offset(x, y), 1.1, dot);
      }
      row++;
    }
  }

  /// Hand-drawn wave marks and the sea's name.
  void _sea(Canvas canvas, Size size) {
    final Paint wave = Paint()
      ..color = AppColors.blue.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    final double w = size.width * 0.022;
    for (final Offset lonLat in GujaratMapGeometry.waves) {
      final Offset c = shapes.at(lonLat);
      for (int row = 0; row < 2; row++) {
        final Offset o = c + Offset(row * w * 0.9, row * w * 0.9);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - w * 1.5, o.dy)
            ..quadraticBezierTo(o.dx - w * 0.75, o.dy - w * 0.8, o.dx, o.dy)
            ..quadraticBezierTo(
              o.dx + w * 0.75,
              o.dy + w * 0.8,
              o.dx + w * 1.5,
              o.dy,
            ),
          wave,
        );
      }
    }
    final TextPainter label = TextPainter(
      text: TextSpan(
        text: seaName,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.blue.withValues(alpha: 0.7),
          fontSize: (size.width * 0.03).clamp(9.0, 13.0),
          fontStyle: FontStyle.italic,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(
      canvas,
      shapes.at(GujaratMapGeometry.seaLabel) -
          Offset(label.width / 2, label.height / 2),
    );
    label.dispose();
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.shapes != shapes ||
      old.seaName != seaName ||
      !setEquals(old.explored, explored) ||
      !mapEquals(old.visitedCounts, visitedCounts);
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter({
    required this.shapes,
    required this.order,
    required this.progress,
  }) : super(repaint: progress);

  final GujaratMapShapes shapes;
  final List<Region> order;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (order.length < 2) return;
    final List<Offset> points = <Offset>[
      for (final Region r in order)
        shapes.at(GujaratMapGeometry.marks[r]!.thread),
    ];
    final Path full = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final Offset a = points[i - 1];
      final Offset b = points[i];
      // A gentle sag, like thread between two stitches.
      final Offset mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + 14);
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

    // A pale underlay keeps the thread visible on every cloth colour.
    _dashed(
      canvas,
      drawn,
      Paint()
        ..color = AppColors.cream
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4
        ..strokeCap = StrokeCap.round,
      dash: 7,
      gap: 4.5,
    );
    _dashed(
      canvas,
      drawn,
      Paint()
        ..color = AppColors.deepBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
      dash: 7,
      gap: 4.5,
    );
    for (final Offset p in points) {
      canvas.drawCircle(p, 4.6, Paint()..color = AppColors.cream);
      canvas.drawCircle(p, 2.8, Paint()..color = AppColors.deepBrown);
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.shapes != shapes || !listEquals(old.order, order);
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
