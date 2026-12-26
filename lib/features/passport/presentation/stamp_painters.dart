import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

/// Same id, same tilt and wear every time.
int stampSeed(String id) {
  int h = 17;
  for (final int c in id.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

/// A slight tilt, as if pressed by hand: -10° to 10°.
double stampTilt(String id) => ((stampSeed(id) % 21) - 10) * math.pi / 180;

/// Ink worn away in small specks, like a real rubber stamp.
void _wear(Canvas canvas, Size size, int seed) {
  final math.Random r = math.Random(seed);
  final Paint erase = Paint()..blendMode = BlendMode.dstOut;
  for (int i = 0; i < 26; i++) {
    erase.color = Colors.black.withValues(alpha: 0.25 + r.nextDouble() * 0.5);
    canvas.drawCircle(
      Offset(r.nextDouble() * size.width, r.nextDouble() * size.height),
      0.6 + r.nextDouble() * 1.6,
      erase,
    );
  }
}

void _icon(Canvas canvas, IconData icon, Offset center, double size, Color c) {
  final TextPainter tp = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: size,
        color: c,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
}

void _text(
  Canvas canvas,
  String s,
  Offset center,
  double size,
  Color c, {
  double maxWidth = 200,
  FontWeight weight = FontWeight.w700,
  double spacing = 0,
}) {
  final TextPainter tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontSize: size,
        color: c,
        fontWeight: weight,
        letterSpacing: spacing,
        height: 1.1,
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: 2,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
}

/// A rough ring: arcs with small gaps where the ink didn't take.
void _roughRing(
  Canvas canvas,
  Offset c,
  double radius,
  Paint p,
  math.Random r,
) {
  double a = r.nextDouble() * math.pi * 2;
  final double end = a + math.pi * 2;
  final Rect rect = Rect.fromCircle(center: c, radius: radius);
  while (a < end) {
    final double sweep = math.min(0.6 + r.nextDouble() * 1.4, end - a);
    canvas.drawArc(rect, a, sweep, false, p);
    a += sweep + 0.03 + r.nextDouble() * 0.06;
  }
}

/// A round tradition stamp: rough outer ring, dotted inner ring, the
/// category's icon and the date.
class TraditionStampPainter extends CustomPainter {
  TraditionStampPainter({
    required this.color,
    required this.icon,
    required this.date,
    required this.seed,
    this.faded = false,
  });

  final Color color;
  final IconData icon;
  final String date;
  final int seed;
  final bool faded;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random r = math.Random(seed);
    final Offset c = size.center(Offset.zero);
    final double R = size.shortestSide / 2 - 2;
    final Color ink = color.withValues(alpha: faded ? 0.35 : 0.88);
    canvas.saveLayer(Offset.zero & size, Paint());
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink
      ..strokeCap = StrokeCap.round;
    _roughRing(canvas, c, R, ring..strokeWidth = 3, r);
    _roughRing(canvas, c, R - 6, ring..strokeWidth = 1.2, r);
    // Dotted inner ring.
    final Paint dot = Paint()..color = ink;
    const int dots = 36;
    for (int i = 0; i < dots; i++) {
      final double a = i * math.pi * 2 / dots;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * (R - 12),
        1,
        dot,
      );
    }
    _icon(canvas, icon, c - Offset(0, R * 0.14), R * 0.62, ink);
    _text(
      canvas,
      date,
      c + Offset(0, R * 0.4),
      R * 0.19,
      ink,
      maxWidth: R * 1.3,
      spacing: 0.5,
    );
    _wear(canvas, size, seed);
    canvas.restore();
  }

  @override
  bool shouldRepaint(TraditionStampPainter old) =>
      old.color != color || old.date != date || old.faded != faded;
}

/// A postmark for a place visited in person: scalloped edge, a pin, the
/// date, and wavy cancel lines.
class VisitStampPainter extends CustomPainter {
  VisitStampPainter({
    required this.color,
    required this.date,
    required this.seed,
    this.remembered = false,
  });

  final Color color;
  final String date;
  final int seed;

  /// Added from memory: faint ink and no cancel lines, so it reads as a
  /// lighter stamp than a check-in.
  final bool remembered;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random r = math.Random(seed);
    final Offset c = size.center(Offset.zero);
    final double R = size.shortestSide / 2 - 3;
    final Color ink = color.withValues(alpha: remembered ? 0.42 : 0.9);
    canvas.saveLayer(Offset.zero & size, Paint());
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = ink;
    // Scalloped edge.
    final Path edge = Path();
    const int bumps = 18;
    for (int i = 0; i <= bumps * 4; i++) {
      final double a = i * math.pi * 2 / (bumps * 4);
      final double rr = R - 2.5 + 2.5 * math.cos(a * bumps);
      final Offset o = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? edge.moveTo(o.dx, o.dy) : edge.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(edge, p);
    _roughRing(canvas, c, R - 9, p..strokeWidth = 1.4, r);
    _icon(canvas, Icons.place_rounded, c - Offset(0, R * 0.2), R * 0.55, ink);
    _text(
      canvas,
      date,
      c + Offset(0, R * 0.36),
      R * 0.2,
      ink,
      maxWidth: R * 1.4,
      spacing: 0.5,
    );
    if (remembered) {
      _wear(canvas, size, seed + 1);
      canvas.restore();
      return;
    }
    // Cancel lines running off to the right.
    final Paint wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = ink.withValues(alpha: 0.6);
    for (int k = -1; k <= 1; k++) {
      final Path w = Path();
      final double y = c.dy + k * 7.0 + R * 0.72;
      for (double x = c.dx - R * 0.2; x <= size.width; x += 2) {
        final Offset o = Offset(x, y + math.sin(x / 4) * 1.8);
        x == c.dx - R * 0.2 ? w.moveTo(o.dx, o.dy) : w.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(w, wave);
    }
    _wear(canvas, size, seed + 1);
    canvas.restore();
  }

  @override
  bool shouldRepaint(VisitStampPainter old) =>
      old.color != color || old.date != date || old.remembered != remembered;
}

/// A region's entry visa: a double-ruled box with the region's name, the
/// word for entry and the date. Empty visas are faint dashed outlines.
class VisaPainter extends CustomPainter {
  VisaPainter({
    required this.color,
    required this.name,
    required this.entryLabel,
    required this.date,
    required this.seed,
  });

  final Color color;
  final String name;
  final String entryLabel;

  /// Null when not yet explored.
  final String? date;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = (Offset.zero & size).deflate(3);
    final RRect outer = RRect.fromRectAndRadius(box, const Radius.circular(8));
    if (date == null) {
      final Paint dash = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: 0.35);
      final Path path = Path()..addRRect(outer);
      for (final PathMetric m in path.computeMetrics()) {
        for (double d = 0; d < m.length; d += 9) {
          canvas.drawPath(m.extractPath(d, d + 5), dash);
        }
      }
      _text(
        canvas,
        name,
        box.center,
        13,
        color.withValues(alpha: 0.45),
        maxWidth: box.width - 16,
        weight: FontWeight.w600,
      );
      return;
    }
    final Color ink = color.withValues(alpha: 0.9);
    canvas.saveLayer(Offset.zero & size, Paint());
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink;
    canvas.drawRRect(outer, p..strokeWidth = 2.6);
    canvas.drawRRect(outer.deflate(5), p..strokeWidth = 1);
    _text(
      canvas,
      entryLabel,
      Offset(box.center.dx, box.top + 17),
      10,
      ink,
      maxWidth: box.width - 16,
      spacing: 1.5,
    );
    _text(
      canvas,
      name,
      box.center + const Offset(0, 1),
      14,
      ink,
      maxWidth: box.width - 18,
    );
    _text(
      canvas,
      date!,
      Offset(box.center.dx, box.bottom - 16),
      10,
      ink,
      maxWidth: box.width - 16,
      spacing: 0.5,
    );
    _wear(canvas, size, seed);
    canvas.restore();
  }

  @override
  bool shouldRepaint(VisaPainter old) =>
      old.date != date || old.name != name || old.color != color;
}

/// An empty slot still to be earned: dashed circle with a plus.
class EmptyStampPainter extends CustomPainter {
  EmptyStampPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double R = size.shortestSide / 2 - 3;
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color.withValues(alpha: 0.4);
    const int n = 28;
    for (int i = 0; i < n; i++) {
      final double a = i * math.pi * 2 / n;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: R),
        a,
        math.pi / n,
        false,
        p,
      );
    }
    _icon(canvas, Icons.add_rounded, c, R * 0.7, color.withValues(alpha: 0.5));
  }

  @override
  bool shouldRepaint(EmptyStampPainter old) => old.color != color;
}
