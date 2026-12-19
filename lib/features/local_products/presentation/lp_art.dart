import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/local_product_info.dart';

const Color _cream = Color(0xFFFFF8E8);
const Color _gold = Color(0xFFD4A72C);
const Color _indigo = Color(0xFF1F3463);
const Color _madder = Color(0xFFA8322D);
const Color _teak = Color(0xFF7A4A21);
const Color _clay = Color(0xFFB5603A);
const Color _mango = Color(0xFFF2A81D);
const Color _copper = Color(0xFFB87333);

/// A village haat in the morning: whitewashed bhungas behind, a stall
/// under an ajrakh awning, bandhani dupattas swaying on a line, a copper
/// bell swinging, pots and a basket of mangoes on the counter, kites in
/// the sky. Still when animations are turned off.
class GSHaatScene extends StatefulWidget {
  const GSHaatScene({super.key, this.animate = true});

  final bool animate;

  @override
  State<GSHaatScene> createState() => _GSHaatSceneState();
}

class _GSHaatSceneState extends State<GSHaatScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GSHaatScene old) {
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
        ..value = 0.2;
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
            CustomPaint(painter: HaatPainter(_c.value), size: Size.infinite),
      ),
    ),
  );
}

class HaatPainter extends CustomPainter {
  HaatPainter(this.t);

  /// 0 to 1 through the loop.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double a = t * 2 * math.pi;

    // Morning sky.
    final Rect sky = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF6C08A), Color(0xFFFCE8C6)],
        ).createShader(sky),
    );
    final Offset sun = Offset(w * 0.82, h * 0.2);
    canvas.drawCircle(
      sun,
      h * 0.2,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF3CF).withValues(alpha: 0.9),
            const Color(0xFFFFF3CF).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: h * 0.2)),
    );
    canvas.drawCircle(sun, h * 0.06, Paint()..color = const Color(0xFFFFF6DE));

    // Kites drifting, their strings trailing down.
    for (int k = 0; k < 2; k++) {
      final double kx = w * (0.1 + 0.22 * k) + math.sin(a + k * 2) * w * 0.02;
      final double ky = h * (0.12 + 0.06 * k) + math.cos(a * 2 + k) * h * 0.02;
      _kite(
        canvas,
        Offset(kx, ky),
        h * 0.07,
        k == 0 ? const Color(0xFFD81B60) : const Color(0xFF1E88E5),
        math.sin(a + k) * 0.2,
      );
      canvas.drawLine(
        Offset(kx, ky + h * 0.07),
        Offset(kx + w * 0.08, h * 0.55),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.6)
          ..strokeWidth = 0.8,
      );
    }

    // Bhungas: round whitewashed huts with thatch cones.
    final double ground = h * 0.78;
    for (final (double x, double r) in <(double, double)>[
      (0.06, 0.07),
      (0.2, 0.09),
      (0.94, 0.08),
    ]) {
      final double cx = w * x;
      final double rr = h * r * 1.4;
      final Rect wall = Rect.fromLTRB(
        cx - rr,
        ground - rr * 1.3,
        cx + rr,
        ground,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(wall, Radius.circular(rr * 0.3)),
        Paint()..color = const Color(0xFFF4EBDD),
      );
      // A lippan band of tiny mirrors round the wall.
      for (int m = 0; m < 5; m++) {
        canvas.drawCircle(
          Offset(wall.left + wall.width * (m + 0.5) / 5, wall.top + rr * 0.45),
          1.6,
          Paint()..color = const Color(0xFFB7C7D6),
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(cx - rr * 1.2, wall.top + 2)
          ..lineTo(cx, wall.top - rr * 1.1)
          ..lineTo(cx + rr * 1.2, wall.top + 2)
          ..close(),
        Paint()..color = const Color(0xFFB8893F),
      );
      canvas.drawRect(
        Rect.fromLTWH(cx - rr * 0.25, ground - rr * 0.8, rr * 0.5, rr * 0.8),
        Paint()..color = const Color(0xFF6B4A2B),
      );
    }

    // The ground.
    canvas.drawRect(
      Rect.fromLTRB(0, ground, w, h),
      Paint()..color = const Color(0xFFE2C08C),
    );

    // The stall: two teak posts and an ajrakh awning.
    final double left = w * 0.3;
    final double right = w * 0.84;
    final double awnTop = h * 0.3;
    final double awnBottom = h * 0.42;
    final Paint post = Paint()..color = _teak;
    canvas.drawRect(Rect.fromLTRB(left, awnTop, left + 5, ground), post);
    canvas.drawRect(Rect.fromLTRB(right - 5, awnTop, right, ground), post);
    final Rect awn = Rect.fromLTRB(left - 8, awnTop, right + 8, awnBottom);
    canvas.drawRect(awn, Paint()..color = _indigo);
    // Madder diamonds with white centres, as in an ajrakh border.
    final double step = awn.height * 0.9;
    for (double x = awn.left + step / 2; x < awn.right; x += step) {
      final Offset c = Offset(x, awn.center.dy);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - step * 0.38)
          ..lineTo(c.dx + step * 0.38, c.dy)
          ..lineTo(c.dx, c.dy + step * 0.38)
          ..lineTo(c.dx - step * 0.38, c.dy)
          ..close(),
        Paint()..color = _madder,
      );
      canvas.drawCircle(c, step * 0.09, Paint()..color = _cream);
    }
    // Scalloped edge.
    final int scallops = ((awn.width) / 16).floor();
    final double sw = awn.width / scallops;
    for (int i = 0; i < scallops; i++) {
      canvas.drawArc(
        Rect.fromLTWH(awn.left + sw * i, awnBottom - sw / 2, sw, sw),
        0,
        math.pi,
        true,
        Paint()..color = i.isEven ? _madder : _indigo,
      );
    }

    // A copper bell hanging from the awning, swinging.
    final Offset hook = Offset(left + (right - left) * 0.08, awnBottom + 4);
    canvas.save();
    canvas.translate(hook.dx, hook.dy);
    canvas.rotate(math.sin(a * 3) * 0.25);
    canvas.drawLine(
      Offset.zero,
      Offset(0, h * 0.06),
      Paint()
        ..color = _teak
        ..strokeWidth = 1.5,
    );
    _bell(canvas, Offset(0, h * 0.06), h * 0.08);
    canvas.restore();

    // Bandhani dupattas on a line, swaying in the breeze.
    final double lineY = awnBottom + h * 0.05;
    canvas.drawLine(
      Offset(left + (right - left) * 0.2, lineY),
      Offset(right - 4, lineY),
      Paint()
        ..color = _teak
        ..strokeWidth = 1.2,
    );
    const List<Color> cloths = <Color>[
      Color(0xFFC62828),
      Color(0xFF2E7D32),
      Color(0xFFF9A825),
      Color(0xFF6A1B9A),
      Color(0xFFD84315),
    ];
    final double span = (right - 4) - (left + (right - left) * 0.2);
    final double cw = span / cloths.length;
    for (int i = 0; i < cloths.length; i++) {
      final double x0 = left + (right - left) * 0.2 + cw * i + 3;
      final double sway = math.sin(a * 2 + i * 0.9) * cw * 0.12;
      final double len = h * (0.18 + 0.03 * (i % 2));
      final Path cloth = Path()
        ..moveTo(x0, lineY)
        ..lineTo(x0 + cw - 6, lineY)
        ..lineTo(x0 + cw - 6 + sway, lineY + len)
        ..lineTo(x0 + sway, lineY + len)
        ..close();
      canvas.drawPath(cloth, Paint()..color = cloths[i]);
      // Tie-dye dots in rows.
      final Paint dot = Paint()..color = Colors.white.withValues(alpha: 0.85);
      for (int r = 1; r <= 4; r++) {
        final double fy = r / 5;
        final double y = lineY + len * fy;
        final double s = sway * fy;
        for (int k = 1; k <= 3; k++) {
          canvas.drawCircle(Offset(x0 + s + (cw - 6) * k / 4, y), 1.3, dot);
        }
      }
    }

    // The counter, a block-printed cloth over it.
    final Rect counter = Rect.fromLTRB(
      left - 4,
      h * 0.7,
      right + 4,
      ground + 6,
    );
    canvas.drawRect(counter, Paint()..color = const Color(0xFF8E2C25));
    for (double x = counter.left + 6; x < counter.right; x += 12) {
      canvas.drawCircle(
        Offset(x, counter.center.dy),
        2,
        Paint()..color = _gold,
      );
    }
    // On it: pots, a basket of mangoes, a folded patola.
    final double top = counter.top;
    for (int i = 0; i < 3; i++) {
      final double px = left + (right - left) * (0.08 + 0.1 * i);
      final double pr = h * (0.055 - 0.008 * i);
      _pot(canvas, Offset(px, top - pr * 0.9), pr);
    }
    final Offset basket = Offset(left + (right - left) * 0.55, top);
    final double br = h * 0.07;
    for (int m = 0; m < 5; m++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            basket.dx - br * 0.7 + br * 0.35 * m,
            basket.dy - br * 0.45 - (m.isOdd ? br * 0.2 : 0),
          ),
          width: br * 0.55,
          height: br * 0.42,
        ),
        Paint()..color = m.isEven ? _mango : const Color(0xFFE88B1A),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(basket.dx - br, basket.dy - br * 0.45)
        ..lineTo(basket.dx + br, basket.dy - br * 0.45)
        ..lineTo(basket.dx + br * 0.75, basket.dy)
        ..lineTo(basket.dx - br * 0.75, basket.dy)
        ..close(),
      Paint()..color = const Color(0xFFA67B3D),
    );
    final Rect folded = Rect.fromLTWH(
      left + (right - left) * 0.75,
      top - h * 0.06,
      (right - left) * 0.2,
      h * 0.06,
    );
    canvas.drawRect(folded, Paint()..color = _madder);
    final double ds = folded.height * 0.5;
    for (double x = folded.left + ds / 2; x < folded.right; x += ds) {
      canvas.drawPath(
        Path()
          ..moveTo(x, folded.top + ds * 0.5)
          ..lineTo(x + ds * 0.3, folded.center.dy)
          ..lineTo(x, folded.bottom - ds * 0.5)
          ..lineTo(x - ds * 0.3, folded.center.dy)
          ..close(),
        Paint()..color = const Color(0xFFF2C14E),
      );
    }
  }

  static void _kite(Canvas c, Offset at, double s, Color col, double tilt) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(tilt);
    final Path p = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.8, 0)
      ..lineTo(0, s)
      ..lineTo(-s * 0.8, 0)
      ..close();
    c.drawPath(p, Paint()..color = col);
    c.drawLine(
      Offset(0, -s),
      Offset(0, s),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..strokeWidth = 1,
    );
    c.drawPath(
      Path()
        ..moveTo(0, s)
        ..lineTo(-s * 0.25, s * 1.35)
        ..lineTo(s * 0.25, s * 1.35)
        ..close(),
      Paint()..color = col,
    );
    c.restore();
  }

  static void _bell(Canvas c, Offset top, double s) {
    final Path p = Path()
      ..moveTo(top.dx - s * 0.2, top.dy)
      ..quadraticBezierTo(
        top.dx - s * 0.45,
        top.dy + s * 0.5,
        top.dx - s * 0.5,
        top.dy + s,
      )
      ..lineTo(top.dx + s * 0.5, top.dy + s)
      ..quadraticBezierTo(
        top.dx + s * 0.45,
        top.dy + s * 0.5,
        top.dx + s * 0.2,
        top.dy,
      )
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[Color(0xFF8A4B1F), _copper, Color(0xFFE0A066)],
        ).createShader(Rect.fromLTWH(top.dx - s / 2, top.dy, s, s)),
    );
    c.drawCircle(
      Offset(top.dx, top.dy + s * 1.05),
      s * 0.1,
      Paint()..color = _teak,
    );
  }

  static void _pot(Canvas c, Offset centre, double r) {
    c.drawOval(
      Rect.fromCenter(center: centre, width: r * 2, height: r * 1.8),
      Paint()..color = _clay,
    );
    c.drawRect(
      Rect.fromCenter(
        center: Offset(centre.dx, centre.dy - r * 0.95),
        width: r * 0.9,
        height: r * 0.3,
      ),
      Paint()..color = _clay,
    );
    final Paint white = Paint()
      ..color = _cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    c.drawLine(
      Offset(centre.dx - r * 0.8, centre.dy - r * 0.2),
      Offset(centre.dx + r * 0.8, centre.dy - r * 0.2),
      white,
    );
    for (int i = 0; i < 4; i++) {
      final double x = centre.dx - r * 0.6 + r * 0.4 * i;
      c.drawPath(
        Path()
          ..moveTo(x, centre.dy)
          ..lineTo(x + r * 0.2, centre.dy + r * 0.3)
          ..lineTo(x + r * 0.4, centre.dy),
        white,
      );
    }
  }

  @override
  bool shouldRepaint(HaatPainter old) => old.t != t;
}

/// A product's picture: its motif drawn in [ink], [size] square.
class GSLpMotif extends StatelessWidget {
  const GSLpMotif({
    super.key,
    required this.motif,
    required this.ink,
    this.size = 56,
  });

  final LpMotif motif;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: LpMotifPainter(motif, ink)),
    ),
  );
}

class LpMotifPainter extends CustomPainter {
  LpMotifPainter(this.motif, this.ink);

  final LpMotif motif;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final Offset c = size.center(Offset.zero);
    final Paint fill = Paint()..color = ink;
    final Paint light = Paint()..color = Color.lerp(ink, Colors.white, 0.75)!;
    final Paint line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.05
      ..strokeCap = StrokeCap.round;
    final Paint gold = Paint()..color = _gold;
    final Paint cream = Paint()..color = _cream;
    Rect sq(double f) =>
        Rect.fromCenter(center: c, width: s * f, height: s * f);

    switch (motif) {
      case LpMotif.ikat:
        // A square of cloth with blurred-edge diamonds.
        canvas.drawRRect(
          RRect.fromRectAndRadius(sq(0.86), Radius.circular(s * 0.06)),
          fill,
        );
        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 3; j++) {
            final Offset d = Offset(
              c.dx - s * 0.26 + s * 0.26 * i,
              c.dy - s * 0.26 + s * 0.26 * j,
            );
            final Paint p = (i + j).isEven ? gold : cream;
            canvas.drawPath(_diamond(d, s * 0.11), p);
            canvas.drawCircle(d, s * 0.03, fill);
          }
        }
      case LpMotif.bandhani:
        canvas.drawRRect(
          RRect.fromRectAndRadius(sq(0.86), Radius.circular(s * 0.06)),
          fill,
        );
        for (int i = 0; i < 4; i++) {
          for (int j = 0; j < 4; j++) {
            final Offset d = Offset(
              c.dx - s * 0.3 + s * 0.2 * i,
              c.dy - s * 0.3 + s * 0.2 * j,
            );
            for (final Offset o in <Offset>[
              Offset(-s * 0.03, 0),
              Offset(s * 0.03, 0),
              Offset(0, -s * 0.03),
              Offset(0, s * 0.03),
            ]) {
              canvas.drawCircle(d + o, s * 0.022, cream);
            }
          }
        }
      case LpMotif.ajrakh:
        canvas.drawRRect(
          RRect.fromRectAndRadius(sq(0.86), Radius.circular(s * 0.06)),
          Paint()..color = _indigo,
        );
        canvas.drawRect(sq(0.6), Paint()..color = _madder);
        canvas.drawPath(
          _star(c, s * 0.22, s * 0.1, 8),
          Paint()..color = _indigo,
        );
        canvas.drawCircle(c, s * 0.05, cream);
        for (int i = 0; i < 4; i++) {
          final double ang = math.pi / 4 + i * math.pi / 2;
          canvas.drawCircle(
            c + Offset(math.cos(ang), math.sin(ang)) * s * 0.36,
            s * 0.03,
            cream,
          );
        }
      case LpMotif.mirror:
        // A round mirror held by stitches, petals round it.
        for (int i = 0; i < 8; i++) {
          final double ang = i * math.pi / 4;
          canvas.drawOval(
            Rect.fromCenter(
              center: c + Offset(math.cos(ang), math.sin(ang)) * s * 0.28,
              width: s * 0.18,
              height: s * 0.18,
            ),
            i.isEven ? fill : Paint()
              ..color = _madder,
          );
        }
        canvas.drawCircle(c, s * 0.2, gold);
        canvas.drawCircle(
          c,
          s * 0.15,
          Paint()..color = const Color(0xFFCFD8E3),
        );
        canvas.drawCircle(
          c,
          s * 0.15,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.025,
        );
      case LpMotif.shawl:
        // A folded shawl: stripes and a tasselled end.
        final Rect r = Rect.fromLTRB(s * 0.1, s * 0.15, s * 0.9, s * 0.75);
        canvas.drawRect(r, fill);
        for (int i = 1; i < 5; i++) {
          canvas.drawRect(
            Rect.fromLTWH(
              r.left,
              r.top + r.height * i / 5 - s * 0.015,
              r.width,
              s * 0.03,
            ),
            i.isEven ? gold : cream,
          );
        }
        for (double x = r.left + s * 0.04; x < r.right; x += s * 0.07) {
          canvas.drawLine(
            Offset(x, r.bottom),
            Offset(x, r.bottom + s * 0.12),
            line,
          );
        }
      case LpMotif.block:
        // A carved teak block, its handle up, a print beside it.
        canvas.drawRect(
          Rect.fromLTRB(s * 0.15, s * 0.45, s * 0.85, s * 0.7),
          Paint()..color = _teak,
        );
        canvas.drawRect(
          Rect.fromLTRB(s * 0.42, s * 0.2, s * 0.58, s * 0.45),
          Paint()..color = const Color(0xFF9C6B3C),
        );
        canvas.drawCircle(
          Offset(c.dx, s * 0.2),
          s * 0.08,
          Paint()..color = const Color(0xFF9C6B3C),
        );
        for (int i = 0; i < 5; i++) {
          canvas.drawPath(
            _diamond(Offset(s * 0.22 + s * 0.14 * i, s * 0.84), s * 0.05),
            fill,
          );
        }
      case LpMotif.lacquer:
        // A turned leg in bright lacquer bands.
        const List<Color> bands = <Color>[
          Color(0xFFB71C1C),
          Color(0xFFF9A825),
          Color(0xFF1B5E20),
          Color(0xFF0D47A1),
        ];
        for (int i = 0; i < 8; i++) {
          final double y0 = s * 0.1 + s * 0.1 * i;
          final double wv = s * (0.18 + 0.1 * math.sin(i * 0.9).abs());
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(c.dx, y0 + s * 0.05),
                width: wv * 2,
                height: s * 0.1,
              ),
              Radius.circular(s * 0.04),
            ),
            Paint()..color = bands[i % bands.length],
          );
          canvas.drawLine(
            Offset(c.dx - wv, y0 + s * 0.1),
            Offset(c.dx + wv, y0 + s * 0.1),
            Paint()
              ..color = _gold
              ..strokeWidth = s * 0.015,
          );
        }
      case LpMotif.agate:
        // A polished agate with its bands.
        final Rect o = Rect.fromCenter(
          center: c,
          width: s * 0.8,
          height: s * 0.62,
        );
        canvas.drawOval(o, Paint()..color = const Color(0xFFC0582F));
        for (int i = 1; i < 4; i++) {
          canvas.drawOval(
            o.deflate(s * 0.07 * i),
            Paint()
              ..color = i.isEven
                  ? const Color(0xFFE8A87C)
                  : const Color(0xFFF6DCC4)
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * 0.03,
          );
        }
        canvas.drawCircle(c + Offset(-s * 0.18, -s * 0.12), s * 0.04, cream);
      case LpMotif.diamond:
        final Path g = Path()
          ..moveTo(c.dx - s * 0.36, c.dy - s * 0.12)
          ..lineTo(c.dx - s * 0.18, c.dy - s * 0.3)
          ..lineTo(c.dx + s * 0.18, c.dy - s * 0.3)
          ..lineTo(c.dx + s * 0.36, c.dy - s * 0.12)
          ..lineTo(c.dx, c.dy + s * 0.36)
          ..close();
        canvas.drawPath(g, light);
        canvas.drawPath(
          g,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.03,
        );
        canvas.drawLine(
          Offset(c.dx - s * 0.36, c.dy - s * 0.12),
          Offset(c.dx + s * 0.36, c.dy - s * 0.12),
          line,
        );
        canvas.drawLine(
          Offset(c.dx - s * 0.1, c.dy - s * 0.12),
          Offset(c.dx, c.dy + s * 0.36),
          line,
        );
        canvas.drawLine(
          Offset(c.dx + s * 0.1, c.dy - s * 0.12),
          Offset(c.dx, c.dy + s * 0.36),
          line,
        );
      case LpMotif.marble:
        // A white marble shrine top: a block and a small dome.
        canvas.drawRect(
          Rect.fromLTRB(s * 0.18, s * 0.5, s * 0.82, s * 0.85),
          Paint()..color = const Color(0xFFF5F3EE),
        );
        canvas.drawArc(
          Rect.fromLTRB(s * 0.28, s * 0.25, s * 0.72, s * 0.7),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFFFFFFFF),
        );
        canvas.drawLine(Offset(c.dx, s * 0.12), Offset(c.dx, s * 0.27), line);
        final Paint vein = Paint()
          ..color = const Color(0xFFB0B6BE)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.015;
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.22, s * 0.6)
            ..quadraticBezierTo(s * 0.45, s * 0.7, s * 0.78, s * 0.62),
          vein,
        );
        canvas.drawRect(
          Rect.fromLTRB(s * 0.18, s * 0.5, s * 0.82, s * 0.85),
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.025,
        );
      case LpMotif.mango:
        final Path m = Path()
          ..moveTo(c.dx, c.dy - s * 0.3)
          ..cubicTo(
            c.dx + s * 0.42,
            c.dy - s * 0.32,
            c.dx + s * 0.38,
            c.dy + s * 0.38,
            c.dx - s * 0.02,
            c.dy + s * 0.36,
          )
          ..cubicTo(
            c.dx - s * 0.36,
            c.dy + s * 0.34,
            c.dx - s * 0.32,
            c.dy - s * 0.1,
            c.dx,
            c.dy - s * 0.3,
          )
          ..close();
        canvas.drawPath(
          m,
          Paint()
            ..shader = const LinearGradient(
              colors: <Color>[Color(0xFFF9C74F), _mango, Color(0xFFE76F1A)],
            ).createShader(sq(0.8)),
        );
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy - s * 0.3)
            ..quadraticBezierTo(
              c.dx + s * 0.2,
              c.dy - s * 0.48,
              c.dx + s * 0.32,
              c.dy - s * 0.36,
            )
            ..quadraticBezierTo(
              c.dx + s * 0.12,
              c.dy - s * 0.3,
              c.dx,
              c.dy - s * 0.3,
            ),
          Paint()..color = const Color(0xFF2E7D32),
        );
      case LpMotif.wheat:
        canvas.drawLine(
          Offset(c.dx, s * 0.92),
          Offset(c.dx, s * 0.2),
          line..color = const Color(0xFF9C7A2E),
        );
        for (int i = 0; i < 5; i++) {
          final double y = s * 0.24 + s * 0.11 * i;
          for (final double side in <double>[-1, 1]) {
            canvas.save();
            canvas.translate(c.dx + side * s * 0.07, y);
            canvas.rotate(side * 0.5);
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset.zero,
                width: s * 0.1,
                height: s * 0.18,
              ),
              Paint()..color = const Color(0xFFD9A93A),
            );
            canvas.restore();
          }
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(c.dx, s * 0.16),
            width: s * 0.09,
            height: s * 0.16,
          ),
          Paint()..color = const Color(0xFFD9A93A),
        );
      case LpMotif.dates:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, s * 0.08)
            ..quadraticBezierTo(c.dx + s * 0.05, s * 0.3, c.dx, s * 0.4),
          line..color = const Color(0xFF8D6E3F),
        );
        for (int i = 0; i < 9; i++) {
          final double ang = math.pi * (0.15 + 0.7 * (i % 5) / 4);
          final double rr = s * (0.18 + 0.13 * (i ~/ 5));
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(
                c.dx + math.cos(ang) * rr,
                s * 0.4 + math.sin(ang) * rr,
              ),
              width: s * 0.12,
              height: s * 0.17,
            ),
            Paint()
              ..color = i.isEven
                  ? const Color(0xFFE8B321)
                  : const Color(0xFFC1440E),
          );
        }
      case LpMotif.chikoo:
        for (final Offset o in <Offset>[
          Offset(-s * 0.16, s * 0.06),
          Offset(s * 0.16, s * 0.08),
          Offset(0, -s * 0.12),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(center: c + o, width: s * 0.38, height: s * 0.34),
            Paint()..color = const Color(0xFF9C6B3C),
          );
          canvas.drawCircle(
            c + o + Offset(-s * 0.06, -s * 0.06),
            s * 0.03,
            Paint()..color = const Color(0xFFC49A6C),
          );
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(s * 0.1, -s * 0.3),
            width: s * 0.22,
            height: s * 0.1,
          ),
          Paint()..color = const Color(0xFF388E3C),
        );
      case LpMotif.seeds:
        // A brass bowl heaped with seeds.
        final Rect bowl = Rect.fromLTRB(s * 0.14, s * 0.48, s * 0.86, s * 0.86);
        final math.Random r = math.Random(7);
        for (int i = 0; i < 60; i++) {
          final double x = s * 0.2 + r.nextDouble() * s * 0.6;
          final double top =
              s * 0.5 - math.sin((x / s - 0.2) / 0.6 * math.pi) * s * 0.2;
          final double y = top + r.nextDouble() * (s * 0.52 - top);
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(r.nextDouble() * math.pi);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: s * 0.07,
              height: s * 0.025,
            ),
            Paint()
              ..color = i.isEven
                  ? const Color(0xFF7A6236)
                  : const Color(0xFF9A8450),
          );
          canvas.restore();
        }
        canvas.drawArc(
          bowl.translate(0, -s * 0.19),
          0,
          math.pi,
          true,
          Paint()..color = _gold,
        );
      case LpMotif.cotton:
        canvas.drawLine(
          Offset(c.dx, s * 0.92),
          Offset(c.dx, s * 0.55),
          line..color = const Color(0xFF6D4C2F),
        );
        for (final double ang in <double>[0, 2.1, 4.2]) {
          canvas.drawPath(
            Path()
              ..moveTo(c.dx, s * 0.6)
              ..lineTo(
                c.dx + math.cos(ang + 1.6) * s * 0.3,
                s * 0.6 + math.sin(ang + 1.6).abs() * s * 0.15,
              )
              ..lineTo(
                c.dx + math.cos(ang + 1.0) * s * 0.3,
                s * 0.6 + math.sin(ang + 1.0).abs() * s * 0.15,
              )
              ..close(),
            Paint()..color = const Color(0xFF6D4C2F),
          );
        }
        for (final Offset o in <Offset>[
          Offset(0, -s * 0.16),
          Offset(-s * 0.16, -s * 0.02),
          Offset(s * 0.16, -s * 0.02),
          Offset(-s * 0.08, s * 0.08),
          Offset(s * 0.08, s * 0.08),
        ]) {
          canvas.drawCircle(c + o + Offset(0, -s * 0.05), s * 0.13, cream);
          canvas.drawCircle(
            c + o + Offset(0, -s * 0.05),
            s * 0.13,
            Paint()
              ..color = const Color(0xFFD7CCB8)
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * 0.015,
          );
        }
      case LpMotif.pot:
        PainterBits.pot(canvas, c + Offset(0, s * 0.06), s * 0.34, ink);
      case LpMotif.horse:
        // A Pithora horse: a long body, an arched neck, dotted.
        final Paint h = Paint()..color = ink;
        canvas.drawOval(Rect.fromLTRB(s * 0.2, s * 0.4, s * 0.75, s * 0.62), h);
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.62, s * 0.45)
            ..quadraticBezierTo(s * 0.72, s * 0.2, s * 0.86, s * 0.22)
            ..lineTo(s * 0.84, s * 0.32)
            ..quadraticBezierTo(s * 0.75, s * 0.34, s * 0.72, s * 0.5)
            ..close(),
          h,
        );
        for (final double x in <double>[0.27, 0.38, 0.58, 0.68]) {
          canvas.drawLine(
            Offset(s * x, s * 0.58),
            Offset(s * x - s * 0.02, s * 0.86),
            line,
          );
        }
        canvas.drawLine(
          Offset(s * 0.2, s * 0.48),
          Offset(s * 0.08, s * 0.66),
          line,
        );
        for (int i = 0; i < 6; i++) {
          canvas.drawCircle(
            Offset(s * (0.28 + 0.08 * i), s * 0.51),
            s * 0.018,
            gold,
          );
        }
      case LpMotif.bell:
        PainterBits.bell(canvas, Offset(c.dx, s * 0.18), s * 0.62);
        canvas.drawLine(
          Offset(c.dx, s * 0.06),
          Offset(c.dx, s * 0.18),
          line..color = _teak,
        );
      case LpMotif.kite:
        canvas.save();
        canvas.translate(c.dx, c.dy - s * 0.06);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: s * 0.5, height: s * 0.5),
          fill,
        );
        canvas.drawRect(
          Rect.fromLTWH(0, 0, s * 0.25, s * 0.25),
          Paint()..color = _gold,
        );
        canvas.restore();
        canvas.drawLine(
          Offset(c.dx, c.dy - s * 0.4),
          Offset(c.dx, c.dy + s * 0.29),
          line..color = Colors.white,
        );
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy + s * 0.29)
            ..lineTo(c.dx - s * 0.08, c.dy + s * 0.42)
            ..lineTo(c.dx + s * 0.08, c.dy + s * 0.42)
            ..close(),
          fill,
        );
      case LpMotif.beads:
        // Strands of glass beads hanging from a bar, a toran.
        canvas.drawRect(
          Rect.fromLTRB(s * 0.08, s * 0.12, s * 0.92, s * 0.2),
          fill,
        );
        const List<Color> glass = <Color>[
          Color(0xFFD32F2F),
          Color(0xFFFFFFFF),
          Color(0xFF1976D2),
          Color(0xFFFBC02D),
          Color(0xFF388E3C),
        ];
        for (int k = 0; k < 6; k++) {
          final double x = s * (0.15 + 0.14 * k);
          final int n = 5 + (k.isEven ? 1 : 0);
          for (int i = 0; i < n; i++) {
            canvas.drawCircle(
              Offset(x, s * 0.28 + s * 0.1 * i),
              s * 0.04,
              Paint()..color = glass[(i + k) % glass.length],
            );
          }
          canvas.drawPath(
            _diamond(Offset(x, s * 0.3 + s * 0.1 * n), s * 0.05),
            gold,
          );
        }
      case LpMotif.mojari:
        // An embroidered leather shoe with an upturned toe.
        final Path shoe = Path()
          ..moveTo(s * 0.1, s * 0.62)
          ..quadraticBezierTo(s * 0.12, s * 0.42, s * 0.38, s * 0.42)
          ..lineTo(s * 0.6, s * 0.5)
          ..quadraticBezierTo(s * 0.82, s * 0.52, s * 0.9, s * 0.38)
          ..quadraticBezierTo(s * 0.94, s * 0.6, s * 0.82, s * 0.7)
          ..lineTo(s * 0.12, s * 0.72)
          ..close();
        canvas.drawPath(shoe, Paint()..color = const Color(0xFF8B5A2B));
        canvas.drawRect(
          Rect.fromLTRB(s * 0.1, s * 0.7, s * 0.84, s * 0.76),
          Paint()..color = const Color(0xFF4E2E16),
        );
        for (int i = 0; i < 4; i++) {
          canvas.drawCircle(
            Offset(s * (0.42 + 0.09 * i), s * 0.58),
            s * 0.025,
            i.isEven ? (Paint()..color = _madder) : gold,
          );
        }
      case LpMotif.clock:
        canvas.drawCircle(c, s * 0.4, fill);
        canvas.drawCircle(c, s * 0.34, cream);
        for (int i = 0; i < 12; i++) {
          final double ang = i * math.pi / 6;
          canvas.drawCircle(
            c + Offset(math.cos(ang), math.sin(ang)) * s * 0.28,
            s * (i % 3 == 0 ? 0.03 : 0.015),
            fill,
          );
        }
        canvas.drawLine(c, c + Offset(0, -s * 0.22), line);
        canvas.drawLine(c, c + Offset(s * 0.16, s * 0.06), line);
        canvas.drawCircle(c, s * 0.03, gold);
      case LpMotif.salt:
        // White heaps on a pan, the sun over them.
        canvas.drawRect(
          Rect.fromLTRB(s * 0.05, s * 0.72, s * 0.95, s * 0.82),
          Paint()..color = const Color(0xFF9DB7C1),
        );
        for (final (double x, double hh) in <(double, double)>[
          (0.28, 0.3),
          (0.55, 0.38),
          (0.78, 0.24),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(s * x - s * 0.18, s * 0.74)
              ..lineTo(s * x, s * 0.74 - s * hh)
              ..lineTo(s * x + s * 0.18, s * 0.74)
              ..close(),
            Paint()..color = const Color(0xFFFAFAFA),
          );
          canvas.drawLine(
            Offset(s * x, s * 0.74 - s * hh),
            Offset(s * x + s * 0.18, s * 0.74),
            Paint()
              ..color = const Color(0xFFCFD8DC)
              ..strokeWidth = s * 0.02,
          );
        }
        canvas.drawCircle(
          Offset(s * 0.8, s * 0.2),
          s * 0.09,
          Paint()..color = _mango,
        );
      case LpMotif.brass:
        // Turned brass fittings: a nut and a threaded part.
        final Paint b = Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0xFF9C7A1E),
              Color(0xFFE6C35C),
              Color(0xFFB8922E),
            ],
          ).createShader(sq(0.9));
        final Path hex = Path();
        for (int i = 0; i < 6; i++) {
          final double ang = i * math.pi / 3;
          final Offset p =
              Offset(s * 0.32, s * 0.36) +
              Offset(math.cos(ang), math.sin(ang)) * s * 0.22;
          if (i == 0) {
            hex.moveTo(p.dx, p.dy);
          } else {
            hex.lineTo(p.dx, p.dy);
          }
        }
        hex.close();
        canvas.drawPath(hex, b);
        canvas.drawCircle(
          Offset(s * 0.32, s * 0.36),
          s * 0.09,
          Paint()..color = _cream,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(s * 0.55, s * 0.4, s * 0.75, s * 0.9),
            Radius.circular(s * 0.03),
          ),
          b,
        );
        for (double y = s * 0.45; y < s * 0.88; y += s * 0.06) {
          canvas.drawLine(
            Offset(s * 0.55, y),
            Offset(s * 0.75, y + s * 0.02),
            Paint()
              ..color = const Color(0xFF7A5C12)
              ..strokeWidth = s * 0.012,
          );
        }
    }
  }

  static Path _diamond(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..lineTo(c.dx + r, c.dy)
    ..lineTo(c.dx, c.dy + r)
    ..lineTo(c.dx - r, c.dy)
    ..close();

  static Path _star(Offset c, double outer, double inner, int points) {
    final Path p = Path();
    for (int i = 0; i < points * 2; i++) {
      final double r = i.isEven ? outer : inner;
      final double ang = -math.pi / 2 + i * math.pi / points;
      final Offset o = c + Offset(math.cos(ang), math.sin(ang)) * r;
      if (i == 0) {
        p.moveTo(o.dx, o.dy);
      } else {
        p.lineTo(o.dx, o.dy);
      }
    }
    return p..close();
  }

  @override
  bool shouldRepaint(LpMotifPainter old) =>
      old.motif != motif || old.ink != ink;
}

/// Bits drawn both in the scene and as motifs.
abstract final class PainterBits {
  static void bell(Canvas c, Offset top, double s) =>
      HaatPainter._bell(c, top, s);

  static void pot(Canvas c, Offset centre, double r, Color ink) {
    HaatPainter._pot(c, centre, r);
  }
}
