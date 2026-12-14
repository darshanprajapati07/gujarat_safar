import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motif_colors.dart';

/// Abhla (shisha) mirror work: small round mirrors held by a ring of
/// stitches, as in Kutch and Saurashtra embroidery.
abstract final class AbhlaPainter {
  /// Paints one mirror at [c] with radius [r]. [glint] 0..1 sweeps a light
  /// streak across the glass; null draws a still highlight.
  static void paintMirror(
    Canvas canvas,
    Offset c,
    double r, {
    Color ring = MotifColors.maroon,
    double? glint,
  }) {
    if (r <= 0.5) return;
    // Buttonhole-stitch ring: short spokes around the glass.
    final Paint spoke = Paint()
      ..color = ring
      ..strokeWidth = math.max(0.8, r * 0.16)
      ..strokeCap = StrokeCap.round;
    final int spokes = math.max(8, (r * 2.2).round());
    for (int i = 0; i < spokes; i++) {
      final double a = 2 * math.pi * i / spokes;
      final Offset d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * (r * 1.02), c + d * (r * 1.42), spoke);
    }
    canvas.drawCircle(
      c,
      r * 1.08,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.7, r * 0.14),
    );
    // Glass.
    canvas.drawCircle(c, r, Paint()..color = MotifColors.mirror);
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    if (glint == null) {
      canvas.drawCircle(
        c + Offset(-r * 0.35, -r * 0.35),
        r * 0.38,
        Paint()..color = MotifColors.mirrorLight,
      );
    } else {
      // A diagonal streak travelling across the glass.
      final double x = -r * 1.6 + glint * r * 3.2;
      final Path streak = Path()
        ..moveTo(c.dx + x - r * 0.3, c.dy - r * 1.2)
        ..lineTo(c.dx + x + r * 0.25, c.dy - r * 1.2)
        ..lineTo(c.dx + x - r * 0.45, c.dy + r * 1.2)
        ..lineTo(c.dx + x - r * 1.0, c.dy + r * 1.2)
        ..close();
      canvas.drawPath(
        streak,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
    canvas.restore();
  }
}

/// A single decorative mirror.
class GSAbhla extends StatelessWidget {
  const GSAbhla({super.key, this.size = 18, this.ring = MotifColors.maroon});

  final double size;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _OneMirror(ring)),
      ),
    );
  }
}

class _OneMirror extends CustomPainter {
  const _OneMirror(this.ring);
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.shortestSide / 2 / 1.45;
    AbhlaPainter.paintMirror(canvas, size.center(Offset.zero), r, ring: ring);
  }

  @override
  bool shouldRepaint(_OneMirror old) => old.ring != ring;
}

/// Plays a mirror glint with a small burst of sparkles around [child] each
/// time [active] turns true (for example when an item is saved or a stamp
/// is earned). Nothing plays when the user has turned animations off.
class GSMirrorShine extends StatefulWidget {
  const GSMirrorShine({
    super.key,
    required this.active,
    required this.child,
    this.color = MotifColors.gold,
  });

  final bool active;
  final Widget child;
  final Color color;

  @override
  State<GSMirrorShine> createState() => _GSMirrorShineState();
}

class _GSMirrorShineState extends State<GSMirrorShine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(GSMirrorShine old) {
    super.didUpdateWidget(old);
    if (widget.active &&
        !old.active &&
        !MediaQuery.disableAnimationsOf(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = _c.value;
        final bool running = _c.isAnimating;
        // A small pop of the icon itself.
        final double scale = running ? 1 + 0.18 * math.sin(t * math.pi) : 1;
        return CustomPaint(
          foregroundPainter: running ? _Sparkles(t, widget.color) : null,
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }
}

class _Sparkles extends CustomPainter {
  const _Sparkles(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double base = size.shortestSide * 0.45;
    final double fade = 1 - t;
    for (int i = 0; i < 8; i++) {
      final double a = 2 * math.pi * i / 8 + math.pi / 8;
      final double dist = base + base * 0.7 * Curves.easeOut.transform(t);
      final Offset p = c + Offset(math.cos(a), math.sin(a)) * dist;
      final double r = (i.isEven ? 2.6 : 1.8) * fade + 0.4;
      if (i.isEven) {
        AbhlaPainter.paintMirror(canvas, p, r, ring: color, glint: t);
      } else {
        canvas.drawCircle(p, r, Paint()..color = color.withValues(alpha: fade));
      }
    }
  }

  @override
  bool shouldRepaint(_Sparkles old) => old.t != t;
}
