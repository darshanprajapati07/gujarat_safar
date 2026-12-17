import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'abhla.dart';
import 'motif_colors.dart';

/// Loading indicator: dancers turning in a garba circle around a mirror
/// (counter-clockwise, as garba is danced),
/// each skirt swirling as they step. Holds still (a calm ring) when the
/// user has turned animations off.
class GSGarbaLoader extends StatefulWidget {
  const GSGarbaLoader({super.key, this.size = 64, this.semanticsLabel});

  final double size;

  /// Read by screen readers; null hides the loader from them.
  final String? semanticsLabel;

  @override
  State<GSGarbaLoader> createState() => _GSGarbaLoaderState();
}

class _GSGarbaLoaderState extends State<GSGarbaLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget ring = RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (BuildContext context, Widget? child) =>
              CustomPaint(painter: GarbaPainter(_c.value)),
        ),
      ),
    );
    final String? label = widget.semanticsLabel;
    return label == null
        ? ExcludeSemantics(child: ring)
        : Semantics(
            label: label,
            liveRegion: true,
            child: ExcludeSemantics(child: ring),
          );
  }
}

class GarbaPainter extends CustomPainter {
  const GarbaPainter(this.t);

  /// 0..1 around the circle.
  final double t;

  static const int dancers = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double s = size.shortestSide;
    final double orbit = s * 0.34;

    // The floor circle the dancers follow.
    canvas.drawCircle(
      c,
      orbit,
      Paint()
        ..color = MotifColors.gold.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.015,
    );
    // Mirror (or garbo lamp) at the centre.
    AbhlaPainter.paintMirror(
      canvas,
      c,
      s * 0.07,
      ring: MotifColors.maroon,
      glint: (t * 2) % 1,
    );

    for (int i = 0; i < dancers; i++) {
      final double phase = i / dancers;
      final double a = 2 * math.pi * (phase - t) - math.pi / 2;
      // Garba step: a small bounce and a skirt swirl, twice per lap.
      final double step = math.sin(2 * math.pi * (t * 4 + phase));
      final Offset p = c + Offset(math.cos(a), math.sin(a)) * orbit;
      final double fig = s * 0.105;
      final Color skirt = MotifColors.toran[i % MotifColors.toran.length];

      canvas.save();
      canvas.translate(p.dx, p.dy - step.abs() * s * 0.025);
      // Skirt: a flared bell that widens as it swirls.
      final double flare = fig * (0.85 + 0.25 * step.abs());
      final Path chaniya = Path()
        ..moveTo(-fig * 0.22, -fig * 0.15)
        ..lineTo(fig * 0.22, -fig * 0.15)
        ..quadraticBezierTo(flare * 0.9, fig * 0.55, flare, fig * 0.75)
        ..quadraticBezierTo(0, fig * (0.95 + 0.1 * step), -flare, fig * 0.75)
        ..quadraticBezierTo(-flare * 0.9, fig * 0.55, -fig * 0.22, -fig * 0.15)
        ..close();
      canvas.drawPath(chaniya, Paint()..color = skirt);
      // Mirror dots on the skirt hem.
      canvas.drawCircle(
        Offset(-flare * 0.45, fig * 0.6),
        fig * 0.08,
        Paint()..color = MotifColors.mirrorLight,
      );
      canvas.drawCircle(
        Offset(flare * 0.45, fig * 0.6),
        fig * 0.08,
        Paint()..color = MotifColors.mirrorLight,
      );
      // Blouse and head.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -fig * 0.32),
            width: fig * 0.46,
            height: fig * 0.38,
          ),
          Radius.circular(fig * 0.12),
        ),
        Paint()..color = MotifColors.maroon,
      );
      canvas.drawCircle(
        Offset(0, -fig * 0.68),
        fig * 0.2,
        Paint()..color = const Color(0xFF6B4433),
      );
      // Raised arm: the clap of the garba.
      canvas.drawLine(
        Offset(0, -fig * 0.4),
        Offset(fig * 0.42 * (step >= 0 ? 1 : -1), -fig * 0.85),
        Paint()
          ..color = const Color(0xFF6B4433)
          ..strokeWidth = fig * 0.1
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(GarbaPainter old) => old.t != t;
}
