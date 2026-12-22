import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A painted wooden *pataro* (the chest a Gujarati home keeps its treasures
/// in), lacquered in Sankheda bands with brass corners. Each time the page
/// opens the lid lifts, a warm glow comes from inside and small treasures
/// (a kite, a diya, a pothi, a bandhani square) rise and settle above it.
/// It plays once, then rests; shown already open when the system asks for
/// less motion.
class GSPataroScene extends StatefulWidget {
  const GSPataroScene({super.key, this.animate = true, this.empty = false});

  final bool animate;

  /// Nothing saved yet: the lid is closed and nothing rises.
  final bool empty;

  @override
  State<GSPataroScene> createState() => _GSPataroSceneState();
}

class _GSPataroSceneState extends State<GSPataroScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GSPataroScene old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final bool run = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (run) {
      if (_c.value == 0 && !_c.isAnimating) _c.forward();
    } else {
      _c
        ..stop()
        ..value = 1;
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
          painter: PataroPainter(_c.value, empty: widget.empty),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

class PataroPainter extends CustomPainter {
  PataroPainter(this.t, {this.empty = false});

  /// 0 (closed) to 1 (open, treasures settled).
  final double t;
  final bool empty;

  static const Color wood = Color(0xFF7A3B1E);
  static const Color woodDark = Color(0xFF4E2413);
  static const Color maroon = Color(0xFF8B1E2D);
  static const Color gold = Color(0xFFD4A72C);
  static const Color green = Color(0xFF236B55);
  static const Color brass = Color(0xFFC9963A);
  static const Color cream = Color(0xFFFFF8E8);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double a = t * 2 * math.pi;

    // A whitewashed wall with lippan mirror work, and a rug on the floor.
    final Rect wall = Rect.fromLTWH(0, 0, w, h * 0.78);
    canvas.drawRect(
      wall,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF7E7CB), Color(0xFFEFD6AE)],
        ).createShader(wall),
    );
    _lippan(canvas, Offset(w * 0.12, h * 0.26), h * 0.11, a);
    _lippan(canvas, Offset(w * 0.88, h * 0.26), h * 0.11, a + 1);
    final Rect floor = Rect.fromLTWH(0, h * 0.78, w, h * 0.22);
    canvas.drawRect(floor, Paint()..color = const Color(0xFF9C4A2A));
    final Paint rugLine = Paint()
      ..color = gold.withValues(alpha: 0.7)
      ..strokeWidth = 2;
    for (double x = 6; x < w; x += 14) {
      canvas.drawLine(Offset(x, h * 0.8), Offset(x + 7, h * 0.84), rugLine);
      canvas.drawLine(
        Offset(x + 7, h * 0.84),
        Offset(x + 14, h * 0.8),
        rugLine,
      );
    }

    // The chest.
    final double cw = math.min(w * 0.42, h * 0.8);
    final double ch = cw * 0.5;
    final double cx = w / 2;
    final double base = h * 0.86;
    final Rect body = Rect.fromLTWH(cx - cw / 2, base - ch, cw, ch);
    // Shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, base + 2),
        width: cw * 1.1,
        height: 10,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );

    final double open = empty
        ? 0
        : Curves.easeOutBack.transform((t * 2.5).clamp(0.0, 1.0));
    final double lidH = ch * 0.34;

    if (open <= 0.02) {
      // Closed: the domed lid sits on the chest.
      final RRect lid = RRect.fromRectAndCorners(
        Rect.fromLTWH(body.left - 3, body.top - lidH, cw + 6, lidH),
        topLeft: Radius.circular(lidH * 0.6),
        topRight: Radius.circular(lidH * 0.6),
      );
      canvas.drawRRect(lid, Paint()..color = wood);
      _bands(canvas, lid.outerRect.deflate(4), vertical: false);
      canvas.drawRRect(
        lid,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = woodDark,
      );
    } else {
      // Open: the lid swings back, and we see its painted inside face
      // standing behind the chest, a little narrower at the top.
      final double rise = lidH * (1 + 1.3 * open.clamp(0.0, 1.2));
      final double inset = cw * 0.06 * open.clamp(0.0, 1.0);
      final Path face = Path()
        ..moveTo(body.left - 3, body.top)
        ..lineTo(body.left - 3 + inset, body.top - rise)
        ..lineTo(body.right + 3 - inset, body.top - rise)
        ..lineTo(body.right + 3, body.top)
        ..close();
      canvas.drawPath(face, Paint()..color = woodDark);
      final Rect panel = Rect.fromLTRB(
        body.left + inset + 6,
        body.top - rise + 6,
        body.right - inset - 6,
        body.top - 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(panel, const Radius.circular(3)),
        Paint()..color = maroon,
      );
      // A painted gold flower in the middle of the lid's inside.
      final Offset f = panel.center;
      final double pr = math.min(panel.height, panel.width) * 0.32;
      final Paint petal = Paint()..color = gold;
      for (int k = 0; k < 8; k++) {
        final double ang = k * math.pi / 4;
        canvas.drawCircle(
          f + Offset(math.cos(ang), math.sin(ang)) * pr * 0.7,
          pr * 0.28,
          petal,
        );
      }
      canvas.drawCircle(f, pr * 0.3, Paint()..color = green);
      canvas.drawPath(
        face,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = woodDark,
      );

      // Glow from inside the chest.
      final double glow = open.clamp(0.0, 1.0);
      final Offset mouth = Offset(cx, body.top);
      canvas.drawCircle(
        mouth,
        cw * 0.7,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              const Color(0xFFFFE9A8).withValues(alpha: 0.7 * glow),
              const Color(0xFFFFE9A8).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: mouth, radius: cw * 0.7)),
      );
      _treasures(canvas, body, a);
    }

    // Body.
    final RRect bodyR = RRect.fromRectAndRadius(body, const Radius.circular(4));
    canvas.drawRRect(bodyR, Paint()..color = wood);
    _bands(canvas, body.deflate(6), vertical: true);
    canvas.drawRRect(
      bodyR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = woodDark,
    );
    // Brass corners and straps.
    final Paint brassP = Paint()..color = brass;
    for (final Offset c in <Offset>[
      body.topLeft,
      body.topRight,
      body.bottomLeft,
      body.bottomRight,
    ]) {
      final double dx = c.dx < cx ? 1 : -1;
      final double dy = c.dy < base - ch / 2 ? 1 : -1;
      final Path p = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + dx * 16, c.dy)
        ..lineTo(c.dx, c.dy + dy * 16)
        ..close();
      canvas.drawPath(p, brassP);
      canvas.drawCircle(
        Offset(c.dx + dx * 5, c.dy + dy * 5),
        1.6,
        Paint()..color = woodDark,
      );
    }
    // The lock: a brass plate with a keyhole.
    final Rect plate = Rect.fromCenter(
      center: Offset(cx, body.top + ch * 0.28),
      width: cw * 0.12,
      height: ch * 0.3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plate, const Radius.circular(4)),
      brassP,
    );
    canvas.drawCircle(
      plate.center.translate(0, -2),
      2.4,
      Paint()..color = woodDark,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: plate.center.translate(0, 3),
        width: 1.6,
        height: 6,
      ),
      Paint()..color = woodDark,
    );
    // Feet.
    for (final double fx in <double>[body.left + 10, body.right - 10]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(fx, base + 3), width: 14, height: 7),
          const Radius.circular(3),
        ),
        Paint()..color = woodDark,
      );
    }
  }

  /// Sankheda lacquer: maroon, gold and green bands with a leaf row.
  void _bands(Canvas canvas, Rect r, {required bool vertical}) {
    final Paint p = Paint();
    if (vertical) {
      final double bh = r.height / 7;
      final List<Color> colours = <Color>[
        maroon,
        gold,
        maroon,
        green,
        maroon,
        gold,
        maroon,
      ];
      for (int i = 0; i < colours.length; i++) {
        p.color = colours[i].withValues(alpha: i.isEven ? 0.9 : 0.85);
        canvas.drawRect(Rect.fromLTWH(r.left, r.top + i * bh, r.width, bh), p);
      }
      // Gold leaves on the green band.
      final double y = r.top + 3.5 * bh;
      final Paint leaf = Paint()..color = gold;
      for (double x = r.left + 8; x < r.right - 4; x += 14) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 8, height: bh * 0.55),
          leaf,
        );
      }
    } else {
      p.color = maroon.withValues(alpha: 0.9);
      canvas.drawRect(r, p);
      final Paint dot = Paint()..color = gold;
      for (double x = r.left + 6; x < r.right - 2; x += 10) {
        canvas.drawCircle(Offset(x, r.center.dy), 2, dot);
      }
    }
  }

  void _lippan(Canvas canvas, Offset c, double r, double a) {
    final Paint clay = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFFD9BC8C);
    canvas.drawCircle(c, r, clay);
    for (int i = 0; i < 8; i++) {
      final double ang = i * math.pi / 4;
      final Offset m = c + Offset(math.cos(ang), math.sin(ang)) * r * 0.62;
      final double shine = 0.5 + 0.5 * math.sin(a * 2 + i);
      canvas.drawCircle(
        m,
        r * 0.13,
        Paint()
          ..color = Color.lerp(const Color(0xFFB9C6CC), Colors.white, shine)!,
      );
    }
    canvas.drawCircle(c, r * 0.18, Paint()..color = const Color(0xFFCFDADF));
  }

  /// Treasures rising from the chest one after another, settling in an arc.
  void _treasures(Canvas canvas, Rect body, double a) {
    for (int k = 0; k < 4; k++) {
      final double phase = ((t - 0.25 - k * 0.1) / 0.4).clamp(0.0, 1.0);
      if (phase == 0) continue;
      final double rise = Curves.easeOutCubic.transform(phase);
      final double fade = (phase * 3).clamp(0.0, 1.0);
      final double arc = (k == 1 || k == 2) ? 0.5 : 0.2;
      final double x =
          body.center.dx +
          (k - 1.5) * body.width * (k == 1 || k == 2 ? 0.24 : 0.72) * rise;
      final double y = body.top - 6 - rise * body.height * arc;
      final Offset c = Offset(x, y);
      final double s = body.width * 0.09;
      canvas.saveLayer(
        Rect.fromCircle(center: c, radius: s * 2.5),
        Paint()..color = Colors.white.withValues(alpha: fade.clamp(0, 1)),
      );
      switch (k) {
        case 0:
          _kite(canvas, c, s);
        case 1:
          _diya(canvas, c, s, a);
        case 2:
          _pothi(canvas, c, s);
        default:
          _bandhani(canvas, c, s);
      }
      canvas.restore();
    }
  }

  void _kite(Canvas canvas, Offset c, double s) {
    final Path p = Path()
      ..moveTo(c.dx, c.dy - s)
      ..lineTo(c.dx + s * 0.8, c.dy)
      ..lineTo(c.dx, c.dy + s)
      ..lineTo(c.dx - s * 0.8, c.dy)
      ..close();
    canvas.drawPath(p, Paint()..color = maroon);
    canvas.drawLine(
      Offset(c.dx, c.dy - s),
      Offset(c.dx, c.dy + s),
      Paint()
        ..color = gold
        ..strokeWidth = 1.4,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy + s)
        ..lineTo(c.dx - s * 0.25, c.dy + s * 1.4)
        ..lineTo(c.dx + s * 0.25, c.dy + s * 1.4)
        ..close(),
      Paint()..color = gold,
    );
  }

  void _diya(Canvas canvas, Offset c, double s, double a) {
    final Path bowl = Path()
      ..moveTo(c.dx - s, c.dy)
      ..quadraticBezierTo(c.dx, c.dy + s * 1.1, c.dx + s, c.dy)
      ..close();
    canvas.drawPath(bowl, Paint()..color = const Color(0xFFC0602D));
    final double flicker = 1 + 0.12 * math.sin(a * 6);
    final Path flame = Path()
      ..moveTo(c.dx, c.dy - s * 1.1 * flicker)
      ..quadraticBezierTo(c.dx + s * 0.35, c.dy - s * 0.3, c.dx, c.dy)
      ..quadraticBezierTo(
        c.dx - s * 0.35,
        c.dy - s * 0.3,
        c.dx,
        c.dy - s * 1.1 * flicker,
      );
    canvas.drawPath(flame, Paint()..color = const Color(0xFFFFB23F));
  }

  void _pothi(Canvas canvas, Offset c, double s) {
    final Rect r = Rect.fromCenter(center: c, width: s * 2, height: s * 0.9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(2)),
      Paint()..color = cream,
    );
    canvas.drawRect(
      Rect.fromCenter(center: c, width: s * 0.5, height: s * 0.9),
      Paint()..color = maroon,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = gold
        ..strokeWidth = 1.2,
    );
  }

  void _bandhani(Canvas canvas, Offset c, double s) {
    final Rect r = Rect.fromCenter(center: c, width: s * 1.6, height: s * 1.6);
    canvas.drawRect(r, Paint()..color = const Color(0xFFC2185B));
    final Paint dot = Paint()..color = cream;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        canvas.drawCircle(
          Offset(r.left + s * (0.3 + 0.5 * i), r.top + s * (0.3 + 0.5 * j)),
          s * 0.09,
          dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PataroPainter old) => old.t != t || old.empty != empty;
}
