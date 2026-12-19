import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/place_info.dart';

const Color _seaBlue = Color(0xFF2E7D9A);
const Color _seaDeep = Color(0xFF1F5E78);
const Color _sand = Color(0xFFF1D9A6);
const Color _salt = Color(0xFFF7F4EC);
const Color _hill = Color(0xFF6E7F4E);
const Color _hillFar = Color(0xFF9FAE84);
const Color _ink = Color(0xFF3B2618);
const Color _maroon = Color(0xFF8B1E2D);
const Color _gold = Color(0xFFD4A72C);
const Color _flamingo = Color(0xFFF08A9A);

/// Gujarat in one sweep, from west to east: the Arabian Sea with a
/// sailing vahan, the white Rann with a camel crossing it, a lion on a
/// rock, and hills crowned by a temple with its flag. Flamingos fly over.
/// Still when animations are turned off.
class GSSafarScene extends StatefulWidget {
  const GSSafarScene({super.key, this.animate = true});

  final bool animate;

  @override
  State<GSSafarScene> createState() => _GSSafarSceneState();
}

class _GSSafarSceneState extends State<GSSafarScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GSSafarScene old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final bool run = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (run && !_c.isAnimating) {
      _c.repeat();
    } else if (!run) {
      _c
        ..stop()
        ..value = 0.35;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (BuildContext context, _) =>
            CustomPaint(painter: _SafarPainter(_c.value), size: Size.infinite),
      ),
    ),
  );
}

class _SafarPainter extends CustomPainter {
  _SafarPainter(this.t);

  /// 0 to 1, round and round.
  final double t;

  double get _wave => math.sin(t * 2 * math.pi * 6);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double ground = h * 0.66;

    // A morning sky.
    final Rect sky = Rect.fromLTWH(0, 0, w, ground);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF6B26B), Color(0xFFFCE3B0)],
        ).createShader(sky),
    );
    // The sun, rising and setting a little.
    final Offset sun = Offset(
      w * 0.52,
      h * 0.26 - math.sin(t * 2 * math.pi) * h * 0.04,
    );
    canvas.drawCircle(
      sun,
      h * 0.22,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF1C4).withValues(alpha: 0.85),
            const Color(0xFFFFF1C4).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: h * 0.22)),
    );
    canvas.drawCircle(sun, h * 0.07, Paint()..color = const Color(0xFFFFF4D6));

    _hills(canvas, w, h, ground);
    _sea(canvas, w, h, ground);
    _rann(canvas, w, h, ground);
    _lion(canvas, Offset(w * 0.74, ground - h * 0.02), h * 0.11);
    _camel(canvas, w, h, ground);
    _flamingos(canvas, w, h);

    // A strip of earth along the bottom.
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.94, w, h * 0.06),
      Paint()..color = const Color(0xFFC98E4A),
    );
  }

  void _hills(Canvas canvas, double w, double h, double ground) {
    final Path far = Path()
      ..moveTo(w * 0.55, ground)
      ..quadraticBezierTo(
        w * 0.66,
        ground - h * 0.22,
        w * 0.76,
        ground - h * 0.12,
      )
      ..quadraticBezierTo(
        w * 0.86,
        ground - h * 0.42,
        w * 0.95,
        ground - h * 0.18,
      )
      ..lineTo(w, ground - h * 0.2)
      ..lineTo(w, ground)
      ..close();
    canvas.drawPath(far, Paint()..color = _hillFar);
    final Path near = Path()
      ..moveTo(w * 0.62, ground)
      ..quadraticBezierTo(w * 0.8, ground - h * 0.2, w, ground - h * 0.08)
      ..lineTo(w, ground)
      ..close();
    canvas.drawPath(near, Paint()..color = _hill);
    // A temple on the high peak, its flag in the wind.
    final Offset top = Offset(w * 0.865, ground - h * 0.345);
    final double s = h * 0.05;
    final Path shikhara = Path()
      ..moveTo(top.dx - s * 0.6, top.dy + s * 0.8)
      ..lineTo(top.dx - s * 0.45, top.dy)
      ..quadraticBezierTo(top.dx, top.dy - s * 0.9, top.dx + s * 0.45, top.dy)
      ..lineTo(top.dx + s * 0.6, top.dy + s * 0.8)
      ..close();
    canvas.drawPath(shikhara, Paint()..color = const Color(0xFFF3E2BE));
    final Offset mast = Offset(top.dx, top.dy - s * 0.7);
    canvas.drawLine(
      mast,
      mast.translate(0, -s * 0.9),
      Paint()
        ..color = _ink
        ..strokeWidth = 1.2,
    );
    final double flap = _wave * s * 0.12;
    final Path flag = Path()
      ..moveTo(mast.dx, mast.dy - s * 0.9)
      ..quadraticBezierTo(
        mast.dx + s * 0.4,
        mast.dy - s * 0.85 + flap,
        mast.dx + s * 0.8,
        mast.dy - s * 0.7,
      )
      ..lineTo(mast.dx, mast.dy - s * 0.5)
      ..close();
    canvas.drawPath(flag, Paint()..color = const Color(0xFFE85D2A));
  }

  void _sea(Canvas canvas, double w, double h, double ground) {
    final Rect water = Rect.fromLTWH(0, ground - h * 0.02, w * 0.3, h);
    canvas.drawRect(
      water,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_seaBlue, _seaDeep],
        ).createShader(water),
    );
    // Waves drifting.
    final Paint foam = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (int row = 0; row < 4; row++) {
      final double y = ground + h * (0.04 + row * 0.07);
      final double shift = (t * 60 + row * 17) % 24;
      final Path p = Path();
      for (double x = -24 + shift; x < w * 0.3; x += 24) {
        p
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 6, y - 3, x + 12, y);
      }
      canvas.drawPath(p, foam);
    }
    // The beach meeting the sea.
    final Path beach = Path()
      ..moveTo(w * 0.26, ground - h * 0.02)
      ..quadraticBezierTo(w * 0.3, ground + h * 0.15, w * 0.24, h)
      ..lineTo(w * 0.36, h)
      ..lineTo(w * 0.36, ground - h * 0.02)
      ..close();
    canvas.drawPath(beach, Paint()..color = _sand);
    // A vahan, rocking on the water.
    final Offset boat = Offset(w * 0.13, ground + h * 0.1 + _wave * 2);
    canvas.save();
    canvas.translate(boat.dx, boat.dy);
    canvas.rotate(_wave * 0.05);
    final double b = h * 0.09;
    final Path hull = Path()
      ..moveTo(-b, 0)
      ..lineTo(b, 0)
      ..lineTo(b * 0.7, b * 0.35)
      ..lineTo(-b * 0.75, b * 0.35)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFF7A4A21));
    canvas.drawLine(
      Offset.zero,
      Offset(0, -b * 1.4),
      Paint()
        ..color = _ink
        ..strokeWidth = 1.4,
    );
    final Path sail = Path()
      ..moveTo(0, -b * 1.35)
      ..quadraticBezierTo(b * 0.9, -b * 0.8, b * 0.75, -b * 0.1)
      ..lineTo(0, -b * 0.1)
      ..close();
    canvas.drawPath(sail, Paint()..color = const Color(0xFFFFF8E8));
    canvas.drawPath(
      sail,
      Paint()
        ..color = _maroon
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();
  }

  void _rann(Canvas canvas, double w, double h, double ground) {
    final Rect salt = Rect.fromLTRB(w * 0.34, ground - h * 0.02, w, h);
    canvas.drawRect(salt, Paint()..color = _salt);
    // The salt cracks into hexagons, smaller towards the horizon.
    final Paint crack = Paint()
      ..color = const Color(0xFFD9D2C0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (int row = 0; row < 4; row++) {
      final double y = ground + h * (0.03 + row * row * 0.025 + row * 0.03);
      final double r = 5 + row * 4.0;
      for (double x = w * 0.36 + (row.isOdd ? r : 0); x < w; x += r * 2.4) {
        final Path hex = Path();
        for (int k = 0; k < 6; k++) {
          final double a = math.pi / 3 * k;
          final Offset p = Offset(
            x + r * math.cos(a),
            y + r * 0.45 * math.sin(a),
          );
          k == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
        }
        hex.close();
        canvas.drawPath(hex, crack);
      }
    }
  }

  void _lion(Canvas canvas, Offset at, double s) {
    // The rock.
    final Path rock = Path()
      ..moveTo(at.dx - s * 1.4, at.dy + s * 0.5)
      ..quadraticBezierTo(at.dx - s, at.dy - s * 0.1, at.dx, at.dy)
      ..quadraticBezierTo(
        at.dx + s * 1.1,
        at.dy - s * 0.1,
        at.dx + s * 1.5,
        at.dy + s * 0.5,
      )
      ..close();
    canvas.drawPath(rock, Paint()..color = const Color(0xFF8C7A5B));
    final Paint body = Paint()..color = const Color(0xFFC98E2E);
    final Paint mane = Paint()..color = const Color(0xFF7A4A21);
    // Lying down, facing west to the sea.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(at.dx - s * 0.6, at.dy - s * 0.5, s * 1.3, s * 0.5),
        Radius.circular(s * 0.25),
      ),
      body,
    );
    canvas.drawCircle(
      Offset(at.dx - s * 0.6, at.dy - s * 0.55),
      s * 0.38,
      mane,
    );
    canvas.drawCircle(
      Offset(at.dx - s * 0.68, at.dy - s * 0.5),
      s * 0.22,
      body,
    );
    // The tail, flicking.
    final double flick = _wave * s * 0.08;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx + s * 0.7, at.dy - s * 0.3)
        ..quadraticBezierTo(
          at.dx + s * 1.05,
          at.dy - s * 0.6 + flick,
          at.dx + s * 1.0,
          at.dy - s * 0.85 + flick,
        ),
      Paint()
        ..color = const Color(0xFFC98E2E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _camel(Canvas canvas, double w, double h, double ground) {
    // Crossing the salt from the beach towards the hills, and again.
    final double x = w * (0.36 + 0.36 * t);
    final double y = ground + h * 0.12;
    final double s = h * 0.08;
    final double step = math.sin(t * 2 * math.pi * 40) * s * 0.12;
    final Paint p = Paint()..color = const Color(0xFF8A5A2B);
    final Paint leg = Paint()
      ..color = const Color(0xFF8A5A2B)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(x - s * 0.5, y),
      Offset(x - s * 0.5 + step, y + s),
      leg,
    );
    canvas.drawLine(
      Offset(x + s * 0.4, y),
      Offset(x + s * 0.4 - step, y + s),
      leg,
    );
    final Path body = Path()
      ..moveTo(x - s * 0.8, y + s * 0.05)
      ..quadraticBezierTo(x - s * 0.2, y - s * 0.9, x + s * 0.6, y)
      ..lineTo(x - s * 0.8, y + s * 0.05)
      ..close();
    canvas.drawPath(body, p);
    // Neck and head, facing the way it walks.
    final Path neck = Path()
      ..moveTo(x + s * 0.5, y - s * 0.05)
      ..quadraticBezierTo(x + s * 0.95, y - s * 0.1, x + s * 0.95, y - s * 0.65)
      ..lineTo(x + s * 1.25, y - s * 0.6)
      ..lineTo(x + s * 1.2, y - s * 0.75)
      ..lineTo(x + s * 0.85, y - s * 0.8)
      ..quadraticBezierTo(x + s * 0.8, y - s * 0.25, x + s * 0.4, y - s * 0.2)
      ..close();
    canvas.drawPath(neck, p);
    // A red saddle cloth with a gold edge.
    final Rect cloth = Rect.fromCenter(
      center: Offset(x - s * 0.15, y - s * 0.42),
      width: s * 0.6,
      height: s * 0.28,
    );
    canvas.drawRect(cloth, Paint()..color = _maroon);
    canvas.drawRect(
      cloth,
      Paint()
        ..color = _gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _flamingos(Canvas canvas, double w, double h) {
    final Paint pink = Paint()
      ..color = _flamingo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final double phase = (t + i * 0.07) % 1;
      final double x = w * (1.1 - phase * 1.3) + i * 14;
      final double y = h * (0.12 + i * 0.05) + math.sin(phase * 10) * 3;
      final double flap = math.sin(t * 2 * math.pi * 30 + i) * 4;
      canvas.drawLine(Offset(x - 9, y), Offset(x + 9, y), pink);
      canvas.drawLine(Offset(x - 3, y), Offset(x - 8, y - flap), pink);
      canvas.drawLine(Offset(x + 1, y), Offset(x - 4, y - flap), pink);
    }
  }

  @override
  bool shouldRepaint(_SafarPainter old) => old.t != t;
}

/// A small picture for a kind of place, in [ink], [size] square.
class GSPlMotif extends StatelessWidget {
  const GSPlMotif({
    super.key,
    required this.motif,
    required this.ink,
    this.size = 48,
  });

  final PlMotif motif;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _MotifPainter(motif, ink),
    ),
  );
}

class _MotifPainter extends CustomPainter {
  _MotifPainter(this.motif, this.ink);

  final PlMotif motif;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final Paint fill = Paint()..color = ink;
    final Paint soft = Paint()..color = ink.withValues(alpha: 0.28);
    final Paint line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset o(double x, double y) => Offset(x * s, y * s);
    Path waves(double y) {
      final Path p = Path()..moveTo(s * 0.1, y * s);
      for (double x = 0.1; x < 0.9; x += 0.2) {
        p.quadraticBezierTo(
          (x + 0.05) * s,
          (y - 0.05) * s,
          (x + 0.1) * s,
          y * s,
        );
        p.quadraticBezierTo(
          (x + 0.15) * s,
          (y + 0.05) * s,
          (x + 0.2) * s,
          y * s,
        );
      }
      return p;
    }

    switch (motif) {
      case PlMotif.sea:
        canvas.drawCircle(o(0.7, 0.3), s * 0.12, soft);
        canvas.drawLine(o(0.4, 0.2), o(0.4, 0.62), line);
        canvas.drawPath(
          Path()
            ..moveTo(0.42 * s, 0.22 * s)
            ..quadraticBezierTo(0.66 * s, 0.4 * s, 0.6 * s, 0.58 * s)
            ..lineTo(0.42 * s, 0.58 * s)
            ..close(),
          fill,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0.22 * s, 0.64 * s)
            ..lineTo(0.62 * s, 0.64 * s)
            ..lineTo(0.55 * s, 0.72 * s)
            ..lineTo(0.28 * s, 0.72 * s)
            ..close(),
          fill,
        );
        canvas.drawPath(waves(0.84), line);
      case PlMotif.island:
        canvas.drawPath(waves(0.82), line);
        canvas.drawOval(
          Rect.fromLTRB(0.2 * s, 0.62 * s, 0.8 * s, 0.78 * s),
          soft,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0.5 * s, 0.7 * s)
            ..quadraticBezierTo(0.48 * s, 0.45 * s, 0.56 * s, 0.3 * s),
          line,
        );
        for (final double a in <double>[-2.6, -1.9, -1.2, -0.5]) {
          canvas.drawLine(
            o(0.56, 0.3),
            o(0.56 + 0.2 * math.cos(a), 0.3 + 0.16 * math.sin(a) + 0.1),
            line,
          );
        }
      case PlMotif.hill:
        canvas.drawPath(
          Path()
            ..moveTo(0.05 * s, 0.85 * s)
            ..lineTo(0.38 * s, 0.4 * s)
            ..lineTo(0.55 * s, 0.6 * s)
            ..lineTo(0.7 * s, 0.32 * s)
            ..lineTo(0.95 * s, 0.85 * s)
            ..close(),
          fill,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0.65 * s, 0.32 * s)
            ..quadraticBezierTo(0.7 * s, 0.14 * s, 0.75 * s, 0.32 * s)
            ..close(),
          fill,
        );
        canvas.drawLine(o(0.7, 0.18), o(0.7, 0.06), line);
        canvas.drawPath(
          Path()
            ..moveTo(0.7 * s, 0.06 * s)
            ..lineTo(0.84 * s, 0.1 * s)
            ..lineTo(0.7 * s, 0.14 * s)
            ..close(),
          fill,
        );
      case PlMotif.waterfall:
        canvas.drawRect(
          Rect.fromLTRB(0.1 * s, 0.15 * s, 0.4 * s, 0.75 * s),
          fill,
        );
        canvas.drawRect(
          Rect.fromLTRB(0.6 * s, 0.25 * s, 0.9 * s, 0.75 * s),
          fill,
        );
        for (final double x in <double>[0.45, 0.5, 0.55]) {
          canvas.drawLine(o(x, 0.2), o(x, 0.72), line..strokeWidth = s * 0.035);
        }
        line.strokeWidth = s * 0.05;
        canvas.drawOval(
          Rect.fromLTRB(0.2 * s, 0.72 * s, 0.8 * s, 0.9 * s),
          soft,
        );
      case PlMotif.lake:
        canvas.drawOval(
          Rect.fromLTRB(0.08 * s, 0.45 * s, 0.92 * s, 0.85 * s),
          soft,
        );
        canvas.drawPath(waves(0.62), line);
        canvas.drawPath(waves(0.74), line);
        for (int i = 0; i < 3; i++) {
          canvas.drawRect(
            Rect.fromLTWH(
              (0.3 + i * 0.06) * s,
              (0.38 - i * 0.07) * s,
              (0.4 - i * 0.12) * s,
              0.07 * s,
            ),
            fill,
          );
        }
      case PlMotif.dam:
        canvas.drawRect(
          Rect.fromLTRB(0.05 * s, 0.3 * s, 0.95 * s, 0.5 * s),
          soft,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0.05 * s, 0.5 * s)
            ..lineTo(0.95 * s, 0.5 * s)
            ..lineTo(0.95 * s, 0.85 * s)
            ..lineTo(0.05 * s, 0.85 * s)
            ..close(),
          fill,
        );
        for (int i = 0; i < 5; i++) {
          final double x = 0.14 + i * 0.17;
          canvas.drawRect(
            Rect.fromLTWH(x * s, 0.56 * s, 0.08 * s, 0.24 * s),
            Paint()..color = Colors.white.withValues(alpha: 0.7),
          );
        }
      case PlMotif.lion:
        final Path mane = Path();
        for (int k = 0; k < 16; k++) {
          final double a = math.pi * 2 * k / 16;
          final double r = k.isEven ? 0.4 : 0.32;
          final Offset p = o(0.5 + r * math.cos(a), 0.52 + r * math.sin(a));
          k == 0 ? mane.moveTo(p.dx, p.dy) : mane.lineTo(p.dx, p.dy);
        }
        mane.close();
        canvas.drawPath(mane, fill);
        canvas.drawCircle(
          o(0.5, 0.54),
          s * 0.22,
          Paint()..color = const Color(0xFFE8B34A),
        );
        canvas.drawCircle(o(0.42, 0.48), s * 0.03, fill);
        canvas.drawCircle(o(0.58, 0.48), s * 0.03, fill);
        canvas.drawPath(
          Path()
            ..moveTo(0.45 * s, 0.6 * s)
            ..lineTo(0.55 * s, 0.6 * s)
            ..lineTo(0.5 * s, 0.66 * s)
            ..close(),
          fill,
        );
      case PlMotif.deer:
        canvas.drawOval(
          Rect.fromLTRB(0.36 * s, 0.42 * s, 0.64 * s, 0.86 * s),
          fill,
        );
        for (final double side in <double>[-1, 1]) {
          final Path horn = Path()..moveTo((0.5 + side * 0.08) * s, 0.45 * s);
          for (int k = 1; k <= 4; k++) {
            horn.lineTo(
              (0.5 + side * (0.08 + k * 0.035) + (k.isEven ? side * 0.04 : 0)) *
                  s,
              (0.45 - k * 0.1) * s,
            );
          }
          canvas.drawPath(horn, line);
        }
        canvas.drawCircle(
          o(0.44, 0.58),
          s * 0.025,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          o(0.56, 0.58),
          s * 0.025,
          Paint()..color = Colors.white,
        );
      case PlMotif.flamingo:
        canvas.drawOval(
          Rect.fromLTRB(0.3 * s, 0.4 * s, 0.75 * s, 0.6 * s),
          fill,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0.35 * s, 0.45 * s)
            ..cubicTo(0.15 * s, 0.35 * s, 0.4 * s, 0.1 * s, 0.25 * s, 0.1 * s),
          line,
        );
        canvas.drawLine(o(0.25, 0.1), o(0.16, 0.18), line);
        canvas.drawLine(o(0.52, 0.6), o(0.52, 0.92), line);
        canvas.drawPath(
          Path()
            ..moveTo(0.52 * s, 0.72 * s)
            ..lineTo(0.64 * s, 0.68 * s)
            ..lineTo(0.6 * s, 0.8 * s),
          line,
        );
      case PlMotif.desert:
        canvas.drawCircle(o(0.72, 0.25), s * 0.13, soft);
        canvas.drawCircle(
          o(0.77, 0.21),
          s * 0.11,
          Paint()..color = Colors.white,
        );
        for (int row = 0; row < 2; row++) {
          for (int i = 0; i < 3; i++) {
            final double cx = 0.2 + i * 0.3 + (row.isOdd ? 0.15 : 0);
            final double cy = 0.58 + row * 0.2;
            final Path hex = Path();
            for (int k = 0; k < 6; k++) {
              final double a = math.pi / 3 * k;
              final Offset p = o(
                cx + 0.12 * math.cos(a),
                cy + 0.07 * math.sin(a),
              );
              k == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
            }
            canvas.drawPath(hex..close(), line);
          }
        }
      case PlMotif.temple:
        canvas.drawPath(
          Path()
            ..moveTo(0.22 * s, 0.88 * s)
            ..lineTo(0.3 * s, 0.4 * s)
            ..quadraticBezierTo(0.5 * s, 0.12 * s, 0.7 * s, 0.4 * s)
            ..lineTo(0.78 * s, 0.88 * s)
            ..close(),
          fill,
        );
        canvas.drawLine(o(0.5, 0.22), o(0.5, 0.06), line);
        canvas.drawPath(
          Path()
            ..moveTo(0.5 * s, 0.06 * s)
            ..lineTo(0.68 * s, 0.1 * s)
            ..lineTo(0.5 * s, 0.15 * s)
            ..close(),
          Paint()..color = const Color(0xFFE85D2A),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(0.42 * s, 0.66 * s, 0.58 * s, 0.88 * s),
            Radius.circular(s * 0.08),
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.7),
        );
      case PlMotif.city:
        canvas.drawRect(
          Rect.fromLTRB(0.08 * s, 0.45 * s, 0.28 * s, 0.88 * s),
          fill,
        );
        canvas.drawRect(
          Rect.fromLTRB(0.7 * s, 0.3 * s, 0.9 * s, 0.88 * s),
          fill,
        );
        canvas.drawRect(
          Rect.fromLTRB(0.32 * s, 0.55 * s, 0.68 * s, 0.88 * s),
          soft,
        );
        canvas.drawArc(
          Rect.fromLTRB(0.34 * s, 0.38 * s, 0.66 * s, 0.7 * s),
          math.pi,
          math.pi,
          true,
          fill,
        );
        canvas.drawLine(o(0.5, 0.38), o(0.5, 0.28), line);
        canvas.drawLine(o(0.05, 0.88), o(0.95, 0.88), line);
      case PlMotif.village:
        canvas.drawCircle(o(0.5, 0.66), s * 0.24, soft);
        canvas.drawRect(
          Rect.fromLTRB(0.28 * s, 0.56 * s, 0.72 * s, 0.88 * s),
          soft,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0.18 * s, 0.56 * s)
            ..lineTo(0.5 * s, 0.18 * s)
            ..lineTo(0.82 * s, 0.56 * s)
            ..close(),
          fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(0.44 * s, 0.66 * s, 0.56 * s, 0.88 * s),
            Radius.circular(s * 0.06),
          ),
          fill,
        );
        for (final double x in <double>[0.34, 0.66]) {
          canvas.drawCircle(o(x, 0.72), s * 0.03, fill);
        }
      case PlMotif.museum:
        canvas.drawPath(
          Path()
            ..moveTo(0.1 * s, 0.36 * s)
            ..lineTo(0.5 * s, 0.14 * s)
            ..lineTo(0.9 * s, 0.36 * s)
            ..close(),
          fill,
        );
        for (int i = 0; i < 4; i++) {
          final double x = 0.18 + i * 0.2;
          canvas.drawRect(
            Rect.fromLTWH(x * s, 0.42 * s, 0.08 * s, 0.38 * s),
            fill,
          );
        }
        canvas.drawRect(
          Rect.fromLTRB(0.08 * s, 0.8 * s, 0.92 * s, 0.88 * s),
          fill,
        );
      case PlMotif.garden:
        canvas.drawCircle(o(0.5, 0.38), s * 0.24, fill);
        canvas.drawCircle(o(0.32, 0.46), s * 0.15, fill);
        canvas.drawCircle(o(0.68, 0.46), s * 0.15, fill);
        canvas.drawRect(
          Rect.fromLTRB(0.46 * s, 0.55 * s, 0.54 * s, 0.85 * s),
          fill,
        );
        for (final double x in <double>[0.18, 0.82]) {
          canvas.drawCircle(
            o(x, 0.82),
            s * 0.06,
            Paint()..color = const Color(0xFFE85D2A),
          );
        }
        canvas.drawLine(o(0.05, 0.88), o(0.95, 0.88), line);
      case PlMotif.landmark:
        canvas.drawPath(
          Path()
            ..moveTo(0.05 * s, 0.7 * s)
            ..quadraticBezierTo(0.5 * s, 0.25 * s, 0.95 * s, 0.7 * s),
          line,
        );
        canvas.drawLine(o(0.05, 0.7), o(0.95, 0.7), line);
        for (final double x in <double>[0.25, 0.4, 0.6, 0.75]) {
          canvas.drawLine(
            o(x, 0.7),
            o(x, 0.7 - (0.22 - (x - 0.5).abs() * 0.5)),
            line,
          );
        }
        canvas.drawPath(waves(0.84), line);
    }
  }

  @override
  bool shouldRepaint(_MotifPainter old) => old.motif != motif || old.ink != ink;
}
