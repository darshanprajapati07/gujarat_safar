import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../dance/presentation/dance_art.dart' show paintFlame;
import 'food_art.dart';

/// A village kitchen at meal time: a rotlo puffing on the clay chulo, brass
/// shining on the shelf, and a thali laid on the bajoth, with the loto
/// beside it and the vinjano keeping the guest cool. Decorative.
class GSKitchenScene extends StatefulWidget {
  const GSKitchenScene({super.key});

  @override
  State<GSKitchenScene> createState() => _GSKitchenSceneState();
}

class _GSKitchenSceneState extends State<GSKitchenScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
    value: 0.1,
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
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox.expand(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) =>
              CustomPaint(painter: KitchenPainter(t: _c.value)),
        ),
      ),
    ),
  );
}

class KitchenPainter extends CustomPainter {
  const KitchenPainter({required this.t});

  /// 0..1 through twelve seconds.
  final double t;

  static const List<Color> _brass = <Color>[
    Color(0xFF9A6A22),
    Color(0xFFF9E3A0),
    Color(0xFFD8A847),
    Color(0xFF8A5A1B),
  ];

  double _wave(double cycles, [double shift = 0]) =>
      math.sin((t * cycles + shift) * math.pi * 2);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final double w = size.width;
    final double h = size.height;
    final double u = h / 220;
    final double floor = h * 0.66;

    _wall(canvas, w, h, floor, u);
    _shelf(canvas, w, u);
    _fireGlow(canvas, Offset(w * 0.18, floor), u);
    _chulo(canvas, Offset(w * 0.18, h * 0.87), u);
    _bajoth(canvas, Offset(w * 0.6, h * 0.74), u, math.min(w * 0.23, 100 * u));
    _loto(canvas, Offset(w * 0.9, h * 0.93), u);
    canvas.restore();
  }

  void _wall(Canvas canvas, double w, double h, double floor, double u) {
    final Rect wall = Rect.fromLTRB(0, 0, w, floor);
    canvas.drawRect(
      wall,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF7A3F22), Color(0xFFB7693C)],
        ).createShader(wall),
    );
    final Rect ground = Rect.fromLTRB(0, floor, w, h);
    canvas.drawRect(
      ground,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF6E4A30), Color(0xFF4A2F1F)],
        ).createShader(ground),
    );
    // Lippan: white relief and mirrors along the foot of the wall.
    final Paint white = Paint()
      ..color = MotifColors.lippanWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * u;
    final double top = floor - 22 * u;
    canvas.drawLine(Offset(0, top), Offset(w, top), white);
    canvas.drawLine(
      Offset(0, floor - 2 * u),
      Offset(w, floor - 2 * u),
      white,
    );
    final double step = 22 * u;
    final Path zig = Path()..moveTo(0, floor - 4 * u);
    int i = 0;
    for (double x = 0; x < w + step; x += step, i++) {
      zig
        ..lineTo(x + step / 2, top + 3 * u)
        ..lineTo(x + step, floor - 4 * u);
    }
    canvas.drawPath(zig, white..strokeWidth = 1.5 * u);
    i = 0;
    for (double x = step / 2; x < w + step; x += step, i++) {
      AbhlaPainter.paintMirror(
        canvas,
        Offset(x, floor - 8 * u),
        3.4 * u,
        ring: MotifColors.haldi,
      );
    }
    // Rangoli dots on the floor.
    final Paint dot = Paint()..color = Colors.white.withValues(alpha: 0.12);
    for (int k = 0; k < 40; k++) {
      canvas.drawCircle(
        Offset((k * 61 % 100) / 100 * w, floor + (k * 37 % 100) / 100 * (h - floor)),
        1.2 * u,
        dot,
      );
    }
  }

  /// The abhrai: brass plates on edge, pots between them. A gleam runs
  /// along them every few seconds.
  void _shelf(Canvas canvas, double w, double u) {
    final double y = 84 * u;
    final double gleam = ((t * 3) % 1) * 2.2 - 0.6;
    final double step = 34 * u;
    int i = 0;
    for (double x = step * 0.7; x < w; x += step, i++) {
      final double lit = (1 - ((x / w) - gleam).abs() * 6).clamp(0.0, 1.0);
      if (i % 3 == 2) {
        _pot(canvas, Offset(x, y), 13 * u, lit);
      } else {
        final double r = 14 * u;
        final Offset c = Offset(x, y - r);
        final Rect b = Rect.fromCircle(center: c, radius: r);
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.35, -0.4),
              colors: <Color>[
                Color(0xFFFBE7A6),
                Color(0xFFD2A046),
                Color(0xFF8A5A1B),
              ],
            ).createShader(b),
        );
        canvas.drawCircle(
          c,
          r * 0.72,
          Paint()
            ..color = const Color(0xFF8A5A1B).withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = u,
        );
        if (lit > 0) {
          canvas.drawCircle(
            c,
            r,
            Paint()..color = Colors.white.withValues(alpha: lit * 0.45),
          );
        }
      }
    }
    canvas.drawRect(
      Rect.fromLTWH(0, y, w, 6 * u),
      Paint()..color = const Color(0xFF4A2A17),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, y, w, 1.6 * u),
      Paint()..color = const Color(0xFF8A5634),
    );
    // Fringe under the shelf.
    for (double x = 0; x < w; x += 8 * u) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y + 6 * u)
          ..lineTo(x + 8 * u, y + 6 * u)
          ..lineTo(x + 4 * u, y + 13 * u)
          ..close(),
        Paint()
          ..color = MotifColors.toran[(x ~/ (8 * u)) % MotifColors.toran.length],
      );
    }
  }

  void _pot(Canvas canvas, Offset base, double r, double lit) {
    final Rect b = Rect.fromCenter(
      center: base - Offset(0, r * 0.8),
      width: r * 1.9,
      height: r * 1.6,
    );
    final Paint p = Paint()
      ..shader = const LinearGradient(
        colors: _brass,
        stops: <double>[0, 0.3, 0.6, 1],
      ).createShader(b);
    canvas.drawOval(b, p);
    canvas.drawRect(
      Rect.fromCenter(
        center: base - Offset(0, r * 1.72),
        width: r * 0.8,
        height: r * 0.5,
      ),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: base - Offset(0, r * 2),
          width: r * 1.2,
          height: r * 0.26,
        ),
        Radius.circular(r * 0.13),
      ),
      p,
    );
    if (lit > 0) {
      canvas.drawOval(
        b,
        Paint()..color = Colors.white.withValues(alpha: lit * 0.4),
      );
    }
  }

  void _fireGlow(Canvas canvas, Offset c, double u) {
    final double r = (78 + 6 * _wave(9)) * u;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFA63D).withValues(alpha: 0.5),
            const Color(0xFFFFA63D).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  /// The clay stove, fire inside, and a rotlo puffing up on the tavdi.
  void _chulo(Canvas canvas, Offset base, double u) {
    final double bw = 46 * u;
    final double bh = 40 * u;
    final Rect b = Rect.fromLTRB(
      base.dx - bw,
      base.dy - bh,
      base.dx + bw,
      base.dy,
    );
    canvas.drawOval(
      Rect.fromCenter(center: base, width: bw * 2.3, height: 12 * u),
      Paint()..color = Colors.black26,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        b,
        topLeft: Radius.circular(10 * u),
        topRight: Radius.circular(10 * u),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[
            Color(0xFF8F4B28),
            Color(0xFFC87C4C),
            Color(0xFF8F4B28),
          ],
        ).createShader(b),
    );
    // Its mouth.
    final Path mouth = Path()
      ..moveTo(base.dx - 24 * u, base.dy)
      ..lineTo(base.dx - 24 * u, base.dy - 14 * u)
      ..arcToPoint(
        Offset(base.dx + 24 * u, base.dy - 14 * u),
        radius: Radius.circular(24 * u),
      )
      ..lineTo(base.dx + 24 * u, base.dy)
      ..close();
    canvas.drawPath(mouth, Paint()..color = const Color(0xFF2A130A));
    // Painted dots round the mouth.
    for (int i = 0; i <= 8; i++) {
      canvas.drawCircle(
        base +
            Offset(0, -14 * u) +
            Offset.fromDirection(math.pi + i * math.pi / 8, 29 * u),
        1.7 * u,
        Paint()..color = MotifColors.lippanWhite,
      );
    }
    canvas.save();
    canvas.clipPath(mouth);
    for (int i = 0; i < 4; i++) {
      final double f = 1 + 0.22 * _wave(11 + i * 2, i * 0.27);
      paintFlame(
        canvas,
        base + Offset((i - 1.5) * 10 * u, 1 * u),
        (18 + (i.isOdd ? 8 : 2)) * u * f,
      );
    }
    final Paint log = Paint()
      ..color = const Color(0xFF5B3419)
      ..strokeWidth = 6 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      base + Offset(-18 * u, -1 * u),
      base + Offset(16 * u, -5 * u),
      log,
    );
    canvas.restore();
    // Tavdi.
    final Offset top = base - Offset(0, bh + 2 * u);
    canvas.drawOval(
      Rect.fromCenter(center: top, width: 84 * u, height: 18 * u),
      Paint()..color = const Color(0xFF6B3218),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: top - Offset(0, 2 * u),
        width: 76 * u,
        height: 13 * u,
      ),
      Paint()..color = const Color(0xFF3E1C0E),
    );
    // Flat, then up it puffs, then it is turned.
    final double puff = math.pow(math.max(0, _wave(2)), 0.6).toDouble();
    final Rect bread = Rect.fromCenter(
      center: top - Offset(0, (3 + puff * 6) * u),
      width: 58 * u,
      height: (9 + puff * 15) * u,
    );
    canvas.drawOval(
      bread,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.6),
          colors: <Color>[
            Color(0xFFDCC9A8),
            Color(0xFFA88E6C),
            Color(0xFF7A6248),
          ],
        ).createShader(bread),
    );
    for (int i = 0; i < 5; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center:
              bread.center +
              Offset((i - 2) * 9 * u, (i.isEven ? -1.5 : 1.5) * u),
          width: 5 * u,
          height: 2.4 * u,
        ),
        Paint()..color = const Color(0xFF4A3120).withValues(alpha: 0.55),
      );
    }
    paintSteam(canvas, top - Offset(0, 20 * u), 42 * u, (t * 3) % 1);
  }

  /// The low table with the thali on it, and the embroidered mat in front.
  void _bajoth(Canvas canvas, Offset c, double u, double half) {
    final double dy = 32 * u;
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(0, dy + 14 * u),
        width: half * 2.3,
        height: 14 * u,
      ),
      Paint()..color = Colors.black26,
    );
    final Paint wood = Paint()..color = const Color(0xFF5A1F22);
    for (final double s in <double>[-1, 1]) {
      // Turned and lacquered legs.
      final double x = c.dx + s * half * 0.84;
      for (int i = 0; i < 4; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, c.dy + (14 + i * 9) * u),
              width: (i.isEven ? 11 : 8) * u,
              height: 9 * u,
            ),
            Radius.circular(3 * u),
          ),
          Paint()
            ..color = const <Color>[
              Color(0xFFC0392B),
              Color(0xFFE9B949),
              Color(0xFF1F7A5A),
              Color(0xFFC0392B),
            ][i],
        );
      }
    }
    final Rect top = Rect.fromCenter(
      center: c,
      width: half * 2.06,
      height: half * 0.72,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        top.shift(Offset(0, 7 * u)),
        Radius.circular(9 * u),
      ),
      wood,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(top, Radius.circular(9 * u)),
      Paint()..color = const Color(0xFF8E2F2D),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(top.deflate(4 * u), Radius.circular(7 * u)),
      Paint()
        ..color = MotifColors.haldi
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * u,
    );
    // Bells along its edge.
    for (int i = -5; i <= 5; i++) {
      canvas.drawCircle(
        Offset(c.dx + i * half * 0.17, top.bottom + 10 * u),
        2.2 * u,
        Paint()..color = MotifColors.haldi,
      );
    }
    // The thali, leaning away from us.
    final double r = half * 0.86;
    canvas.save();
    canvas.translate(c.dx, c.dy - 3 * u);
    canvas.scale(1, 0.4);
    paintThali(canvas, Offset.zero, r);
    canvas.restore();
    const List<Color> bowls = <Color>[
      Color(0xFFF2C53D),
      Color(0xFFC9402A),
      Color(0xFF7BA23F),
      Color(0xFFFFF6E0),
      Color(0xFFEF8E27),
    ];
    for (int i = 0; i < bowls.length; i++) {
      final double a = math.pi * (1.02 + i * 0.24);
      final Offset o =
          c +
          Offset(math.cos(a) * r * 0.64, math.sin(a) * r * 0.64 * 0.4 - 3 * u);
      final double k = r * 0.19;
      final Rect mouth = Rect.fromCenter(
        center: o - Offset(0, k * 0.5),
        width: k * 2,
        height: k * 0.95,
      );
      canvas.drawPath(
        Path()
          ..moveTo(mouth.left, mouth.center.dy)
          ..quadraticBezierTo(
            mouth.left + k * 0.15,
            o.dy + k * 0.55,
            o.dx,
            o.dy + k * 0.55,
          )
          ..quadraticBezierTo(
            mouth.right - k * 0.15,
            o.dy + k * 0.55,
            mouth.right,
            mouth.center.dy,
          )
          ..close(),
        Paint()
          ..shader = const LinearGradient(colors: _brass).createShader(mouth),
      );
      canvas.drawOval(mouth, Paint()..color = const Color(0xFFF0CE74));
      canvas.drawOval(
        mouth.deflate(k * 0.14),
        Paint()..color = bowls[i],
      );
    }
    // Bread and a laddu in the open half of the plate.
    final Rect roti = Rect.fromCenter(
      center: c + Offset(-r * 0.18, r * 0.12),
      width: r * 0.86,
      height: r * 0.32,
    );
    canvas.drawOval(
      roti.shift(Offset(0, 2.5 * u)),
      Paint()..color = const Color(0xFF9C6B38),
    );
    canvas.drawOval(roti, Paint()..color = const Color(0xFFE7C48B));
    for (int i = 0; i < 5; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: roti.center + Offset((i - 2) * r * 0.13, (i % 2) * 3 * u),
          width: 5 * u,
          height: 2 * u,
        ),
        Paint()..color = const Color(0xFF8C5A2B).withValues(alpha: 0.6),
      );
    }
    final Offset sweet = c + Offset(r * 0.5, r * 0.06);
    canvas.drawCircle(
      sweet,
      r * 0.13,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.5),
          colors: <Color>[
            Color(0xFFFFD98A),
            Color(0xFFD9963A),
            Color(0xFF9C5F1C),
          ],
        ).createShader(Rect.fromCircle(center: sweet, radius: r * 0.13)),
    );
    paintSteam(canvas, c - Offset(0, r * 0.36), r * 0.62, (t * 2) % 1);
    _vinjano(canvas, c + Offset(half * 1.12, -half * 0.3), u);
  }

  /// The hand fan, swaying.
  void _vinjano(Canvas canvas, Offset pivot, double u) {
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy + 20 * u);
    canvas.rotate(0.25 + 0.28 * _wave(5));
    canvas.drawLine(
      Offset.zero,
      Offset(0, -44 * u),
      Paint()
        ..color = const Color(0xFFC0392B)
        ..strokeWidth = 4 * u
        ..strokeCap = StrokeCap.round,
    );
    final Rect flag = Rect.fromLTWH(-30 * u, -62 * u, 30 * u, 30 * u);
    for (int i = 0; i <= 7; i++) {
      canvas.drawCircle(
        Offset(flag.left, flag.top + i * flag.height / 7),
        2.6 * u,
        Paint()..color = MotifColors.toran[i % MotifColors.toran.length],
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(flag, Radius.circular(3 * u)),
      Paint()..color = MotifColors.indigo,
    );
    canvas.drawRect(
      flag.deflate(4 * u),
      Paint()
        ..color = MotifColors.haldi
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * u,
    );
    AbhlaPainter.paintMirror(
      canvas,
      flag.center,
      5.5 * u,
      ring: MotifColors.marigold,
    );
    canvas.restore();
  }

  void _loto(Canvas canvas, Offset base, double u) {
    _pot(canvas, base, 15 * u, math.max(0, _wave(3)) * 0.5);
  }

  @override
  bool shouldRepaint(KitchenPainter old) => old.t != t;
}

/// The masala dabbo, the round spice box of a Gujarati kitchen. Each of its
/// seven cups fills with spice as the user tastes more of one part of the
/// meal. [levels] are 0..1; the last one is the cup in the middle.
class GSMasalaDabbo extends StatelessWidget {
  GSMasalaDabbo({super.key, required this.levels, this.size = 150})
    : assert(levels.length == 7);

  final List<double> levels;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (_, double k, _) => CustomPaint(
        size: Size.square(size),
        painter: _DabboPainter(levels, k),
      ),
    ),
  );
}

/// Turmeric, chilli, mustard, cumin, coriander-cumin, fenugreek, salt.
const List<Color> dabboSpices = <Color>[
  Color(0xFFE9A820),
  Color(0xFFC0321F),
  Color(0xFF3A2417),
  Color(0xFF9A7440),
  Color(0xFF8A8A3A),
  Color(0xFFCB9A3C),
  Color(0xFFF4EFE2),
];

class _DabboPainter extends CustomPainter {
  const _DabboPainter(this.levels, this.k);

  final List<double> levels;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2 * 0.94;
    final Rect b = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c + Offset(0, r * 0.05),
      r,
      Paint()..color = Colors.black26,
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const SweepGradient(
          colors: <Color>[
            Color(0xFFF4F6F7),
            Color(0xFF9AA5AB),
            Color(0xFFE6EBED),
            Color(0xFF8B979E),
            Color(0xFFF4F6F7),
          ],
        ).createShader(b),
    );
    canvas.drawCircle(c, r * 0.93, Paint()..color = const Color(0xFF7D898F));
    for (int i = 0; i < 7; i++) {
      final Offset o = i == 6
          ? c
          : c + Offset.fromDirection(-math.pi / 2 + i * math.pi / 3, r * 0.6);
      final double s = r * 0.29;
      canvas.drawCircle(o, s, Paint()..color = const Color(0xFFF1F4F5));
      canvas.drawCircle(o, s * 0.9, Paint()..color = const Color(0xFFB9C3C8));
      final double level = (levels[i] * k).clamp(0.0, 1.0);
      if (level > 0) {
        final double q = s * 0.86 * (0.35 + 0.65 * level);
        canvas.drawCircle(o, q, Paint()..color = dabboSpices[i]);
        final math.Random rnd = math.Random(i);
        for (int j = 0; j < 22; j++) {
          canvas.drawCircle(
            o +
                Offset.fromDirection(
                  rnd.nextDouble() * 6.3,
                  math.sqrt(rnd.nextDouble()) * q * 0.92,
                ),
            s * 0.045,
            Paint()
              ..color = (j.isEven ? Colors.white : Colors.black).withValues(
                alpha: 0.22,
              ),
          );
        }
      }
      canvas.drawArc(
        Rect.fromCircle(center: o, radius: s * 0.94),
        math.pi * 1.1,
        math.pi * 0.5,
        false,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.06,
      );
    }
  }

  @override
  bool shouldRepaint(_DabboPainter old) => old.k != k || old.levels != levels;
}
