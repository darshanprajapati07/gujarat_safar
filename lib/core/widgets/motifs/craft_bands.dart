import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'abhla.dart';
import 'motif_colors.dart';

/// Gujarati craft patterns drawn as thin decorative bands. Each part of the
/// app wears a different one, so the whole app carries many traditions,
/// not one. They are decoration only: they never say which place or
/// community a craft belongs to.
enum CraftPattern {
  /// Tie-dye dots in four-dot clusters.
  bandhani,

  /// Double-ikat diamonds with soft, bleeding edges, as woven in Patola.
  patola,

  /// Block-printed lattice in indigo and madder red.
  ajrakh,

  /// White mud-relief zigzag with round mirrors.
  lippan,

  /// Turned-wood lacquer stripes in bright bands.
  sankheda,

  /// Kairi (mango / paisley) buds in a row.
  kairi,
}

/// A horizontal band of [pattern]. Decorative and hidden from screen
/// readers; painted once and cached by a [RepaintBoundary].
class GSCraftBand extends StatelessWidget {
  const GSCraftBand({super.key, required this.pattern, this.height = 14});

  final CraftPattern pattern;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: CraftBandPainter(pattern)),
        ),
      ),
    );
  }
}

class CraftBandPainter extends CustomPainter {
  const CraftBandPainter(this.pattern);

  final CraftPattern pattern;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    switch (pattern) {
      case CraftPattern.bandhani:
        _bandhani(canvas, size);
      case CraftPattern.patola:
        _patola(canvas, size);
      case CraftPattern.ajrakh:
        _ajrakh(canvas, size);
      case CraftPattern.lippan:
        _lippan(canvas, size);
      case CraftPattern.sankheda:
        _sankheda(canvas, size);
      case CraftPattern.kairi:
        _kairi(canvas, size);
    }
  }

  void _bandhani(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = MotifColors.kumkum);
    final double h = s.height;
    final double step = h * 1.1;
    final Paint dot = Paint()..color = MotifColors.haldi;
    final Paint white = Paint()..color = MotifColors.cream;
    final double d = h * 0.14;
    for (double x = step / 2; x < s.width + step; x += step) {
      final Offset c = Offset(x, h / 2);
      // Four-dot cluster (chaubundi) around a white centre.
      for (final Offset o in <Offset>[
        Offset(-d, 0),
        Offset(d, 0),
        Offset(0, -d),
        Offset(0, d),
      ]) {
        canvas.drawCircle(c + o, h * 0.075, dot);
      }
      canvas.drawCircle(c, h * 0.05, white);
      canvas.drawCircle(Offset(x + step / 2, h * 0.22), h * 0.04, white);
      canvas.drawCircle(Offset(x + step / 2, h * 0.78), h * 0.04, white);
    }
  }

  void _patola(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = MotifColors.maroon);
    final double h = s.height;
    final double w = h * 1.3;
    final List<Color> fills = <Color>[
      MotifColors.peacock,
      MotifColors.haldi,
      MotifColors.cream,
    ];
    int i = 0;
    for (double x = 0; x < s.width + w; x += w, i++) {
      final Offset c = Offset(x + w / 2, h / 2);
      Path diamond(double k) => Path()
        ..moveTo(c.dx, c.dy - h * 0.46 * k)
        ..lineTo(c.dx + w * 0.46 * k, c.dy)
        ..lineTo(c.dx, c.dy + h * 0.46 * k)
        ..lineTo(c.dx - w * 0.46 * k, c.dy)
        ..close();
      // Ikat look: the outline is broken into short steps, as if the dyed
      // threads slipped a little on the loom.
      final Paint edge = Paint()
        ..color = fills[i % 3]
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.12;
      for (final PathMetric m in diamond(1).computeMetrics()) {
        for (double d = 0; d < m.length; d += h * 0.22) {
          final Offset? p = m.getTangentForOffset(d)?.position;
          if (p == null) continue;
          final double jitter = ((d * 7 + i * 3) % 3 - 1) * h * 0.03;
          canvas.drawLine(
            p.translate(-h * 0.06 + jitter, 0),
            p.translate(h * 0.06 + jitter, 0),
            edge,
          );
        }
      }
      canvas.drawPath(diamond(0.45), Paint()..color = fills[(i + 1) % 3]);
    }
  }

  void _ajrakh(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = MotifColors.indigo);
    final double h = s.height;
    final double step = h;
    final Paint red = Paint()..color = MotifColors.kumkum;
    final Paint white = Paint()
      ..color = MotifColors.cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.07;
    // Thin white rules top and bottom, like a printed border.
    canvas.drawLine(Offset(0, h * 0.08), Offset(s.width, h * 0.08), white);
    canvas.drawLine(Offset(0, h * 0.92), Offset(s.width, h * 0.92), white);
    for (double x = step / 2; x < s.width + step; x += step) {
      final Offset c = Offset(x, h / 2);
      // Eight-point star block.
      final Path star = Path();
      for (int k = 0; k < 16; k++) {
        final double a = math.pi * k / 8;
        final double r = k.isEven ? h * 0.32 : h * 0.16;
        final Offset p = c + Offset(math.cos(a), math.sin(a)) * r;
        k == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      star.close();
      canvas.drawPath(star, red);
      canvas.drawCircle(c, h * 0.07, Paint()..color = MotifColors.cream);
    }
  }

  void _lippan(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = MotifColors.mud);
    final double h = s.height;
    final double step = h * 1.2;
    final Paint relief = Paint()
      ..color = MotifColors.lippanWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path zig = Path()..moveTo(0, h * 0.8);
    for (double x = 0; x < s.width + step; x += step) {
      zig
        ..lineTo(x + step / 2, h * 0.2)
        ..lineTo(x + step, h * 0.8);
    }
    canvas.drawPath(zig, relief);
    for (double x = step / 2; x < s.width + step; x += step) {
      AbhlaPainter.paintMirror(
        canvas,
        Offset(x, h * 0.66),
        h * 0.13,
        ring: MotifColors.lippanWhite,
      );
    }
  }

  void _sankheda(Canvas canvas, Size s) {
    final double h = s.height;
    final List<(double, Color)> stripes = <(double, Color)>[
      (0.18, MotifColors.maroon),
      (0.12, MotifColors.haldi),
      (0.4, MotifColors.peacock),
      (0.12, MotifColors.haldi),
      (0.18, MotifColors.maroon),
    ];
    double y = 0;
    for (final (double f, Color c) in stripes) {
      canvas.drawRect(Rect.fromLTWH(0, y, s.width, h * f), Paint()..color = c);
      y += h * f;
    }
    // Gold leaf-and-dot painting over the middle stripe.
    final Paint gold = Paint()..color = MotifColors.gold;
    for (double x = h * 0.6; x < s.width + h; x += h * 1.2) {
      final Path leaf = Path()
        ..moveTo(x - h * 0.3, h * 0.5)
        ..quadraticBezierTo(x, h * 0.3, x + h * 0.3, h * 0.5)
        ..quadraticBezierTo(x, h * 0.7, x - h * 0.3, h * 0.5)
        ..close();
      canvas.drawPath(leaf, gold);
      canvas.drawCircle(Offset(x + h * 0.6, h * 0.5), h * 0.05, gold);
    }
  }

  void _kairi(Canvas canvas, Size s) {
    final double h = s.height;
    final double step = h * 1.4;
    int i = 0;
    for (double x = step / 2; x < s.width + step; x += step, i++) {
      final Color c = MotifColors.toran[i % MotifColors.toran.length];
      canvas.drawPath(
        kairiPath(Offset(x, h / 2), h * 0.42),
        Paint()..color = c,
      );
      canvas.drawCircle(
        Offset(x - h * 0.06, h * 0.58),
        h * 0.08,
        Paint()..color = MotifColors.cream,
      );
    }
  }

  @override
  bool shouldRepaint(CraftBandPainter old) => old.pattern != pattern;
}

/// A kairi (mango, paisley) bud centred on [c] with radius about [r],
/// its tip curling up and to the right.
Path kairiPath(Offset c, double r) {
  return Path()
    ..moveTo(c.dx + r * 0.55, c.dy - r * 0.95)
    ..cubicTo(
      c.dx + r * 0.1,
      c.dy - r * 0.7,
      c.dx + r * 0.95,
      c.dy - r * 0.1,
      c.dx + r * 0.6,
      c.dy + r * 0.5,
    )
    ..cubicTo(
      c.dx + r * 0.25,
      c.dy + r * 1.05,
      c.dx - r * 0.75,
      c.dy + r * 0.95,
      c.dx - r * 0.8,
      c.dy + r * 0.2,
    )
    ..cubicTo(
      c.dx - r * 0.85,
      c.dy - r * 0.5,
      c.dx - r * 0.1,
      c.dy - r * 0.9,
      c.dx + r * 0.55,
      c.dy - r * 0.95,
    )
    ..close();
}

/// A small kairi bud, used before section titles.
class GSKairi extends StatelessWidget {
  const GSKairi({super.key, this.size = 16, this.color = MotifColors.marigold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _KairiPainter(color)),
      ),
    );
  }
}

class _KairiPainter extends CustomPainter {
  const _KairiPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide * 0.46;
    canvas.drawPath(kairiPath(c, r), Paint()..color = color);
    canvas.drawCircle(
      c.translate(-r * 0.1, r * 0.2),
      r * 0.22,
      Paint()..color = MotifColors.cream,
    );
    canvas.drawCircle(
      c.translate(-r * 0.1, r * 0.2),
      r * 0.1,
      Paint()..color = MotifColors.maroon,
    );
  }

  @override
  bool shouldRepaint(_KairiPainter old) => old.color != color;
}

/// A running (kantha-style) stitch around a rounded rectangle, used to
/// make a card look hand-finished. Paint it as a foreground on the card.
class StitchedBorderPainter extends CustomPainter {
  const StitchedBorderPainter({
    this.color = MotifColors.gold,
    this.radius = 16,
    this.inset = 5,
  });

  final Color color;
  final double radius;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect r = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(inset),
      Radius.circular(math.max(0, radius - inset)),
    );
    final Paint p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final PathMetric m in (Path()..addRRect(r)).computeMetrics()) {
      for (double d = 0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, math.min(d + 3.5, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(StitchedBorderPainter old) =>
      old.color != color || old.radius != radius || old.inset != inset;
}
