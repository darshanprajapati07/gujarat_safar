import 'dart:math' as math;

import 'package:flutter/material.dart';

const Color _cream = Color(0xFFFFF8E8);
const Color _lime = Color(0xFFF3E6CF);
const Color _gold = Color(0xFFD4A72C);
const Color _indigo = Color(0xFF1F3463);
const Color _madder = Color(0xFFA8322D);
const Color _teak = Color(0xFF7A4A21);
const Color _clay = Color(0xFFB5603A);
const Color _mud = Color(0xFFC9A27A);

/// A craft courtyard in Kutch at dusk: a whitewashed bhunga with lippan
/// mirror work, a potter's wheel turning with a pot rising on it, a pit
/// loom whose shuttle runs across the warp, and an ajrakh cloth drying on
/// a line. Still when animations are turned off.
class GSWorkshopScene extends StatefulWidget {
  const GSWorkshopScene({super.key, this.animate = true});

  final bool animate;

  @override
  State<GSWorkshopScene> createState() => _GSWorkshopSceneState();
}

class _GSWorkshopSceneState extends State<GSWorkshopScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  int _loops = 0;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((AnimationStatus s) {
      if (s == AnimationStatus.completed && ++_loops < 3) _c.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool run = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (run && !_c.isAnimating && _loops == 0) {
      _c.forward();
    } else if (!run) {
      _c
        ..stop()
        ..value = 0.6;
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
        builder: (BuildContext context, _) => CustomPaint(
          painter: WorkshopPainter(_c.value),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

class WorkshopPainter extends CustomPainter {
  WorkshopPainter(this.t);

  /// 0 to 1 through the loop.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double a = t * 2 * math.pi;

    // Dusk sky over the Rann.
    final Rect sky = Offset.zero & size;
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF3B2A5A),
            Color(0xFFE38B5A),
            Color(0xFFF6C990),
          ],
          stops: <double>[0, 0.62, 1],
        ).createShader(sky),
    );
    final Offset sun = Offset(w * 0.18, h * 0.5);
    canvas.drawCircle(sun, h * 0.09, Paint()..color = const Color(0xFFFFE2A8));

    // Courtyard floor, plastered with mud.
    final double ground = h * 0.74;
    canvas.drawRect(
      Rect.fromLTWH(0, ground, w, h - ground),
      Paint()..color = _mud,
    );
    canvas.drawLine(
      Offset(0, ground),
      Offset(w, ground),
      Paint()
        ..color = _teak.withValues(alpha: 0.35)
        ..strokeWidth = 1.2,
    );

    _bhunga(canvas, Offset(w * 0.5, ground), h * 0.5);
    _line(canvas, w, h, a);
    _loom(
      canvas,
      Rect.fromLTWH(w * 0.66, ground - h * 0.3, w * 0.3, h * 0.36),
      t,
    );
    _wheel(canvas, Offset(w * 0.2, ground + h * 0.12), h * 0.11, t);
  }

  /// A round mud house with a cone roof and mirror-work round its door.
  void _bhunga(Canvas canvas, Offset base, double ht) {
    final double r = ht * 0.42;
    final Rect wall = Rect.fromLTWH(
      base.dx - r,
      base.dy - ht * 0.6,
      r * 2,
      ht * 0.6,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        wall,
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()..color = _lime,
    );
    final Path roof = Path()
      ..moveTo(base.dx - r * 1.25, wall.top + 2)
      ..lineTo(base.dx, wall.top - ht * 0.42)
      ..lineTo(base.dx + r * 1.25, wall.top + 2)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF8C6239));
    for (int i = 0; i < 6; i++) {
      final double f = i / 6;
      canvas.drawLine(
        Offset(base.dx - r * 1.25 * (1 - f) + r * 1.25 * f * 0, wall.top + 2),
        Offset(base.dx, wall.top - ht * 0.42),
        Paint()
          ..color = const Color(0xFF6B4627)
          ..strokeWidth = 0.8,
      );
    }
    // Door with a lippan border of little mirrors.
    final Rect door = Rect.fromCenter(
      center: Offset(base.dx, base.dy - ht * 0.2),
      width: r * 0.62,
      height: ht * 0.4,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        door,
        topLeft: Radius.circular(door.width / 2),
        topRight: Radius.circular(door.width / 2),
      ),
      Paint()..color = _teak,
    );
    final Paint clay = Paint()..color = _clay;
    final Paint mirror = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (int i = 0; i < 9; i++) {
      final double ang = math.pi + i * math.pi / 8;
      final Offset c =
          Offset(door.center.dx, door.top + door.width / 2) +
          Offset(math.cos(ang), math.sin(ang)) * (door.width / 2 + 5);
      canvas.drawCircle(c, 2.6, clay);
      canvas.drawCircle(c, 1.2, mirror);
    }
    for (int i = 0; i < 5; i++) {
      final Offset c = Offset(
        wall.left + 8 + i * (wall.width - 16) / 4,
        wall.top + 8,
      );
      canvas.drawCircle(c, 2.4, clay);
      canvas.drawCircle(c, 1.1, mirror);
    }
  }

  /// An ajrakh cloth and a bandhani dupatta drying, swaying a little.
  void _line(Canvas canvas, double w, double h, double a) {
    final Offset p1 = Offset(w * 0.02, h * 0.3);
    final Offset p2 = Offset(w * 0.34, h * 0.34);
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = _teak
        ..strokeWidth = 1,
    );
    final double sway = math.sin(a) * 3;
    // Ajrakh: indigo with madder lozenges.
    final Rect aj = Rect.fromLTWH(w * 0.04, h * 0.305, w * 0.14, h * 0.24);
    final Path ajPath = Path()
      ..moveTo(aj.left, aj.top)
      ..lineTo(aj.right, aj.top + 2)
      ..lineTo(aj.right + sway, aj.bottom)
      ..lineTo(aj.left + sway, aj.bottom - 2)
      ..close();
    canvas.drawPath(ajPath, Paint()..color = _indigo);
    canvas.save();
    canvas.clipPath(ajPath);
    final Paint m = Paint()..color = _madder;
    for (double y = aj.top + 6; y < aj.bottom; y += 10) {
      for (double x = aj.left + 5; x < aj.right + 6; x += 10) {
        final Path d = Path()
          ..moveTo(x + sway * (y - aj.top) / aj.height, y - 3)
          ..lineTo(x + 3, y)
          ..lineTo(x, y + 3)
          ..lineTo(x - 3, y)
          ..close();
        canvas.drawPath(d, m);
      }
    }
    canvas.restore();
    // Bandhani: red with white dots.
    final Rect bd = Rect.fromLTWH(w * 0.2, h * 0.325, w * 0.11, h * 0.2);
    final Path bdPath = Path()
      ..moveTo(bd.left, bd.top)
      ..lineTo(bd.right, bd.top + 1)
      ..lineTo(bd.right - sway, bd.bottom)
      ..lineTo(bd.left - sway, bd.bottom)
      ..close();
    canvas.drawPath(bdPath, Paint()..color = const Color(0xFFC62E3A));
    canvas.save();
    canvas.clipPath(bdPath);
    final Paint dot = Paint()..color = _cream;
    for (double y = bd.top + 4; y < bd.bottom; y += 6) {
      for (double x = bd.left + 3; x < bd.right + 4; x += 6) {
        canvas.drawCircle(
          Offset(x - sway * (y - bd.top) / bd.height, y),
          1,
          dot,
        );
      }
    }
    canvas.restore();
  }

  /// A pit loom: the warp stretched tight, the shuttle running across.
  void _loom(Canvas canvas, Rect r, double t) {
    final Paint wood = Paint()
      ..color = _teak
      ..strokeWidth = 3;
    canvas.drawLine(r.topLeft, r.bottomLeft, wood);
    canvas.drawLine(r.topRight, r.bottomRight, wood);
    canvas.drawLine(r.topLeft, r.topRight, wood);
    final Rect cloth = Rect.fromLTRB(
      r.left + 4,
      r.top + r.height * 0.45,
      r.right - 4,
      r.bottom - 4,
    );
    final Paint warp = Paint()
      ..color = _cream.withValues(alpha: 0.85)
      ..strokeWidth = 0.7;
    for (double x = cloth.left; x <= cloth.right; x += 3) {
      canvas.drawLine(Offset(x, r.top + 6), Offset(x, cloth.top), warp);
    }
    // Woven part grows with the loop: stripes in madder, indigo and gold.
    final double woven = cloth.height * (0.35 + 0.6 * t);
    const List<Color> bands = <Color>[_madder, _gold, _indigo, _gold];
    double y = cloth.bottom;
    int i = 0;
    while (y > cloth.bottom - woven) {
      final double hh = math.min(5, y - (cloth.bottom - woven));
      canvas.drawRect(
        Rect.fromLTRB(cloth.left, y - hh, cloth.right, y),
        Paint()..color = bands[i % bands.length],
      );
      y -= 5;
      i++;
    }
    // The reed beam, and the shuttle going back and forth.
    final double beamY = cloth.bottom - woven - 3;
    canvas.drawLine(
      Offset(r.left, beamY),
      Offset(r.right, beamY),
      Paint()
        ..color = const Color(0xFF5A3517)
        ..strokeWidth = 2.5,
    );
    final double s = (math.sin(t * 2 * math.pi * 4) + 1) / 2;
    final double sx = cloth.left + s * (cloth.width - 14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sx, beamY - 6, 14, 4),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFE9C46A),
    );
  }

  /// A potter's wheel turning, a pot rising on it.
  void _wheel(Canvas canvas, Offset c, double r, double t) {
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 2.4, height: r * 0.7),
      Paint()..color = const Color(0xFF5A3517),
    );
    // Spokes painted on the wheel's rim, turning.
    final Paint spoke = Paint()
      ..color = _gold.withValues(alpha: 0.8)
      ..strokeWidth = 1.2;
    for (int i = 0; i < 6; i++) {
      final double ang = t * 2 * math.pi * 6 + i * math.pi / 3;
      canvas.drawLine(
        c,
        c + Offset(math.cos(ang) * r * 1.15, math.sin(ang) * r * 0.32),
        spoke,
      );
    }
    // The pot, taller as the loop goes on.
    final double ph = r * (0.6 + 0.7 * t);
    final double pw = r * 0.9;
    final double top = c.dy - r * 0.12 - ph;
    final Path pot = Path()
      ..moveTo(c.dx - pw * 0.3, c.dy - r * 0.12)
      ..quadraticBezierTo(
        c.dx - pw,
        c.dy - r * 0.12 - ph * 0.5,
        c.dx - pw * 0.28,
        top,
      )
      ..lineTo(c.dx + pw * 0.28, top)
      ..quadraticBezierTo(
        c.dx + pw,
        c.dy - r * 0.12 - ph * 0.5,
        c.dx + pw * 0.3,
        c.dy - r * 0.12,
      )
      ..close();
    canvas.drawPath(pot, Paint()..color = _clay);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, top), width: pw * 0.56, height: 4),
      Paint()..color = const Color(0xFF7A3B22),
    );
    // A turning highlight on the pot's belly.
    final double hx = c.dx + math.sin(t * 2 * math.pi * 6) * pw * 0.35;
    canvas.drawLine(
      Offset(hx, top + ph * 0.25),
      Offset(hx, top + ph * 0.8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(WorkshopPainter old) => old.t != t;
}
