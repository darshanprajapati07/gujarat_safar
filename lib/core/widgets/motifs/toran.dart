import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'abhla.dart';
import 'motif_colors.dart';

/// A toran: the hanging over a Gujarati doorway that welcomes guests.
/// Mango-leaf pennants on a beaded cord, each set with a small mirror.
///
/// With [animate] the pennants drop in one by one, the way a toran is hung.
/// Decorative, so hidden from screen readers.
class GSToran extends StatefulWidget {
  const GSToran({
    super.key,
    this.height = 34,
    this.animate = false,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1100),
    this.onDone,
  });

  final double height;
  final bool animate;
  final Duration delay;
  final Duration duration;
  final VoidCallback? onDone;

  @override
  State<GSToran> createState() => _GSToranState();
}

class _GSToranState extends State<GSToran> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: widget.animate ? 0 : 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.animate) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => widget.onDone?.call(),
      );
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (!mounted) return;
      _c.forward().whenComplete(() {
        if (mounted) widget.onDone?.call();
      });
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _c,
            builder: (BuildContext context, Widget? child) =>
                CustomPaint(painter: ToranPainter(progress: _c.value)),
          ),
        ),
      ),
    );
  }
}

/// Paints a toran across the full width. [progress] 0..1 drops the
/// pennants in from the left; 1 is fully hung.
class ToranPainter extends CustomPainter {
  const ToranPainter({this.progress = 1});

  final double progress;

  static const double _cordY = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    // About one pennant per 30 logical px, always an odd number so one
    // hangs at the centre.
    int count = (w / 30).round();
    if (count.isEven) count += 1;
    count = math.max(count, 3);
    final double step = w / count;
    final double sag = h * 0.12;

    double cordAt(double x) {
      final double t = x / w;
      return _cordY + sag * 4 * t * (1 - t);
    }

    // Cord.
    final Path cord = Path()..moveTo(0, _cordY);
    for (double x = 0; x <= w; x += 6) {
      cord.lineTo(x, cordAt(x));
    }
    canvas.drawPath(
      cord,
      Paint()
        ..color = MotifColors.maroon
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final Paint stitch = Paint()
      ..color = MotifColors.cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (int i = 0; i < count; i++) {
      // Stagger: pennant i starts at i/count of the way and takes 35%.
      final double start = (i / count) * 0.65;
      final double local = ((progress - start) / 0.35).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final double eased = Curves.easeOutBack.transform(local);

      final double cx = step * (i + 0.5);
      final double top = cordAt(cx);
      // Centre pennant is longest, edges shorter: like a real toran.
      final double centreness = 1 - (2 * (i + 0.5) / count - 1).abs();
      final double len = (h - top - 2) * (0.72 + 0.28 * centreness) * eased;
      final double half = step * 0.36;
      if (len < 1) continue;

      final Color color = MotifColors.toran[i % MotifColors.toran.length];

      // Mango leaf: round shoulders, pointed tip.
      final Path leaf = Path()
        ..moveTo(cx - half, top)
        ..cubicTo(
          cx - half * 1.15,
          top + len * 0.45,
          cx - half * 0.35,
          top + len * 0.8,
          cx,
          top + len,
        )
        ..cubicTo(
          cx + half * 0.35,
          top + len * 0.8,
          cx + half * 1.15,
          top + len * 0.45,
          cx + half,
          top,
        )
        ..close();
      canvas.drawPath(leaf, Paint()..color = color);

      // Running stitch just inside the edge.
      final Path inner = Path()
        ..moveTo(cx - half * 0.7, top + 2)
        ..cubicTo(
          cx - half * 0.8,
          top + len * 0.45,
          cx - half * 0.25,
          top + len * 0.72,
          cx,
          top + len * 0.86,
        )
        ..cubicTo(
          cx + half * 0.25,
          top + len * 0.72,
          cx + half * 0.8,
          top + len * 0.45,
          cx + half * 0.7,
          top + 2,
        );
      _dashed(canvas, inner, stitch, 2.2, 1.8);

      // Mirror in the middle of the leaf.
      if (len > 12) {
        AbhlaPainter.paintMirror(
          canvas,
          Offset(cx, top + len * 0.4),
          math.min(half * 0.42, len * 0.14),
          ring: MotifColors.gold,
        );
      }

      // Bead between pennants.
      if (i < count - 1 && local >= 1) {
        final double bx = step * (i + 1);
        canvas.drawCircle(
          Offset(bx, cordAt(bx) + 1.5),
          1.9,
          Paint()..color = MotifColors.gold,
        );
      }
    }
  }

  static void _dashed(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final PathMetric m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(ToranPainter old) => old.progress != progress;
}
