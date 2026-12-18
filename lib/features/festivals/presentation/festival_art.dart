import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/festival_info.dart';

const Color _gold = Color(0xFFD4A72C);
const Color _flame = Color(0xFFFFB03A);
const Color _maroon = Color(0xFF8B1E2D);
const Color _cream = Color(0xFFFFF8E8);

/// The festival sky: dusk over a rooftop, kites drifting on the wind, the
/// moon passing through its phases, stars, and a row of diyas whose flames
/// flicker. Still when animations are turned off.
class GSFestSky extends StatefulWidget {
  const GSFestSky({super.key, this.animate = true});

  final bool animate;

  @override
  State<GSFestSky> createState() => _GSFestSkyState();
}

class _GSFestSkyState extends State<GSFestSky>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GSFestSky old) {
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
            CustomPaint(painter: _SkyPainter(_c.value), size: Size.infinite),
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.t);

  /// 0..1, looping.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF1C1F3A),
            Color(0xFF4A2350),
            Color(0xFFB4533A),
          ],
          stops: <double>[0, 0.62, 1],
        ).createShader(r),
    );

    // Stars that twinkle at their own pace.
    final math.Random rnd = math.Random(7);
    for (int i = 0; i < 38; i++) {
      final Offset p = Offset(
        rnd.nextDouble() * size.width,
        rnd.nextDouble() * size.height * 0.55,
      );
      final double phase = rnd.nextDouble();
      final double a =
          0.35 + 0.65 * (0.5 + 0.5 * math.sin((t + phase) * 2 * math.pi * 3));
      canvas.drawCircle(
        p,
        0.6 + rnd.nextDouble() * 1.1,
        Paint()..color = _cream.withValues(alpha: a * 0.9),
      );
    }

    _moon(
      canvas,
      Offset(size.width * 0.82, size.height * 0.2),
      size.height * 0.09,
    );

    // Kites: each on its own drift, tethered to the rooftop.
    final Offset roof = Offset(size.width * 0.12, size.height * 0.86);
    const List<(double, double, double, Color, Color)> kites =
        <(double, double, double, Color, Color)>[
          (0.30, 0.30, 0.0, Color(0xFFE94B3C), Color(0xFFFFD23F)),
          (0.55, 0.18, 0.33, Color(0xFF2F8A5F), Color(0xFFFFF8E8)),
          (0.70, 0.42, 0.66, Color(0xFFFFB03A), Color(0xFF8B1E2D)),
          (0.45, 0.48, 0.15, Color(0xFF3F7FA8), Color(0xFFE94B3C)),
        ];
    for (final (double x, double y, double ph, Color a, Color b) in kites) {
      final double w = (t + ph) * 2 * math.pi;
      final Offset c = Offset(
        size.width * x + math.sin(w) * size.width * 0.04,
        size.height * y + math.cos(w * 2) * size.height * 0.03,
      );
      final double s = size.height * 0.085;
      // The string, sagging gently.
      final Path string = Path()
        ..moveTo(roof.dx, roof.dy)
        ..quadraticBezierTo(
          (roof.dx + c.dx) / 2,
          math.max(roof.dy, c.dy) - (roof.dy - c.dy) * 0.25,
          c.dx,
          c.dy + s,
        );
      canvas.drawPath(
        string,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = _cream.withValues(alpha: 0.45),
      );
      _kite(canvas, c, s, math.sin(w) * 0.25, a, b);
    }

    // The rooftop ledge, and the diyas on it.
    final double ledge = size.height * 0.88;
    canvas.drawRect(
      Rect.fromLTRB(0, ledge, size.width, size.height),
      Paint()..color = const Color(0xFF2A1618),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, ledge, size.width, ledge + 3),
      Paint()..color = _gold.withValues(alpha: 0.7),
    );
    final int n = math.max(5, (size.width / 46).floor());
    for (int i = 0; i < n; i++) {
      final double x = size.width * (i + 0.5) / n;
      _diya(canvas, Offset(x, ledge), size.height * 0.05, t * 7 + i * 0.37);
    }
  }

  void _moon(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 2.2,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            _cream.withValues(alpha: 0.25),
            _cream.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 2.2)),
    );
    // The lit part waxes to full and wanes again: sud then vad.
    final double phase = math.cos(t * 2 * math.pi);
    canvas.saveLayer(Rect.fromCircle(center: c, radius: r * 1.1), Paint());
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFF1C4));
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(r * 0.15, 0),
        width: 2 * r * phase.abs(),
        height: 2 * r,
      ),
      Paint()
        ..color = const Color(0xFF26264A)
            .withValues(alpha: phase > 0 ? 0.85 : 0)
        ..blendMode = BlendMode.srcATop,
    );
    canvas.restore();
  }

  void _kite(Canvas canvas, Offset c, double s, double tilt, Color a, Color b) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(tilt);
    final Path body = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.8, 0)
      ..lineTo(0, s)
      ..lineTo(-s * 0.8, 0)
      ..close();
    canvas.drawPath(body, Paint()..color = a);
    final Path half = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.8, 0)
      ..lineTo(0, s)
      ..close();
    canvas.drawPath(half, Paint()..color = b.withValues(alpha: 0.55));
    // Its little tail.
    final Path tail = Path()
      ..moveTo(0, s)
      ..lineTo(-s * 0.22, s * 1.3)
      ..lineTo(s * 0.22, s * 1.3)
      ..close();
    canvas.drawPath(tail, Paint()..color = b);
    canvas.drawLine(
      Offset(0, -s),
      Offset(0, s),
      Paint()
        ..color = const Color(0xFF3B2922).withValues(alpha: 0.5)
        ..strokeWidth = 0.8,
    );
    canvas.restore();
  }

  void _diya(Canvas canvas, Offset base, double s, double f) {
    final Path bowl = Path()
      ..moveTo(base.dx - s, base.dy - s * 0.55)
      ..quadraticBezierTo(
        base.dx,
        base.dy + s * 0.35,
        base.dx + s,
        base.dy - s * 0.55,
      )
      ..close();
    canvas.drawPath(bowl, Paint()..color = const Color(0xFFC4622D));
    canvas.drawLine(
      Offset(base.dx - s, base.dy - s * 0.55),
      Offset(base.dx + s, base.dy - s * 0.55),
      Paint()
        ..color = _gold
        ..strokeWidth = 1.4,
    );
    final double flick = 0.85 + 0.15 * math.sin(f * 2 * math.pi);
    final Offset tip = Offset(base.dx + s * 0.55, base.dy - s * 0.6);
    canvas.drawCircle(
      tip.translate(0, -s * 0.5),
      s * 1.3 * flick,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                _flame.withValues(alpha: 0.45),
                _flame.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: tip.translate(0, -s * 0.5),
                radius: s * 1.3,
              ),
            ),
    );
    final Path flame = Path()
      ..moveTo(tip.dx - s * 0.18, tip.dy)
      ..quadraticBezierTo(
        tip.dx - s * 0.2,
        tip.dy - s * 0.6 * flick,
        tip.dx,
        tip.dy - s * 0.95 * flick,
      )
      ..quadraticBezierTo(
        tip.dx + s * 0.2,
        tip.dy - s * 0.6 * flick,
        tip.dx + s * 0.18,
        tip.dy,
      )
      ..close();
    canvas.drawPath(flame, Paint()..color = _flame);
    canvas.drawCircle(
      tip.translate(0, -s * 0.2),
      s * 0.08,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.t != t;
}

/// A festival's own little picture, in a round medallion of its colour.
class GSFestMotif extends StatelessWidget {
  const GSFestMotif({
    super.key,
    required this.motif,
    required this.ink,
    this.size = 56,
  });

  final FestMotif? motif;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _MotifPainter(motif, ink)),
    ),
  );
}

class _MotifPainter extends CustomPainter {
  _MotifPainter(this.motif, this.ink);

  final FestMotif? motif;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.shortestSide / 2;
    final Offset c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            Color.lerp(ink, Colors.white, 0.25)!,
            Color.lerp(ink, Colors.black, 0.2)!,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // A ring of gold dots, like a rangoli border.
    for (int i = 0; i < 16; i++) {
      final double a = i * math.pi / 8;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r * 0.86,
        r * 0.045,
        Paint()..color = _gold,
      );
    }
    canvas.save();
    canvas.translate(c.dx, c.dy);
    final double s = r * 0.55;
    final Paint fill = Paint()..color = _cream;
    final Paint gold = Paint()..color = _gold;
    final Paint line = Paint()
      ..color = _cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round;
    switch (motif) {
      case FestMotif.kite:
        canvas.rotate(-0.3);
        final Path k = Path()
          ..moveTo(0, -s)
          ..lineTo(s * 0.75, 0)
          ..lineTo(0, s * 0.9)
          ..lineTo(-s * 0.75, 0)
          ..close();
        canvas.drawPath(k, fill);
        canvas.drawPath(
          Path()
            ..moveTo(0, -s)
            ..lineTo(s * 0.75, 0)
            ..lineTo(0, s * 0.9)
            ..close(),
          gold,
        );
      case FestMotif.diya || null:
        final Path bowl = Path()
          ..moveTo(-s, s * 0.1)
          ..quadraticBezierTo(0, s * 0.95, s, s * 0.1)
          ..close();
        canvas.drawPath(bowl, gold);
        final Path f = Path()
          ..moveTo(-s * 0.2, 0)
          ..quadraticBezierTo(-s * 0.25, -s * 0.5, 0, -s * 0.95)
          ..quadraticBezierTo(s * 0.25, -s * 0.5, s * 0.2, 0)
          ..close();
        canvas.drawPath(f, Paint()..color = _flame);
      case FestMotif.garba:
        // The holed garbo pot with its lamp shining through.
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, s * 0.2),
            width: s * 1.7,
            height: s * 1.4,
          ),
          gold,
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(0, -s * 0.55),
            width: s * 0.7,
            height: s * 0.3,
          ),
          gold,
        );
        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 4; j++) {
            canvas.drawCircle(
              Offset(-s * 0.5 + j * s * 0.33, i * s * 0.3 - s * 0.05),
              s * 0.07,
              Paint()..color = _flame,
            );
          }
        }
      case FestMotif.colours:
        const List<Color> cs = <Color>[
          Color(0xFFE94B3C),
          Color(0xFFFFD23F),
          Color(0xFF2F8A5F),
          Color(0xFF3F7FA8),
          Color(0xFFE85FA6),
        ];
        for (int i = 0; i < cs.length; i++) {
          final double a = i * 2 * math.pi / cs.length;
          canvas.drawCircle(
            Offset(math.cos(a), math.sin(a)) * s * 0.55,
            s * 0.4,
            Paint()..color = cs[i],
          );
        }
      case FestMotif.chariot:
        canvas.drawRect(
          Rect.fromLTRB(-s * 0.8, -s * 0.1, s * 0.8, s * 0.4),
          gold,
        );
        final Path roof = Path()
          ..moveTo(-s * 0.7, -s * 0.1)
          ..lineTo(0, -s)
          ..lineTo(s * 0.7, -s * 0.1)
          ..close();
        canvas.drawPath(roof, fill);
        for (final double x in <double>[-s * 0.5, s * 0.5]) {
          canvas.drawCircle(Offset(x, s * 0.6), s * 0.28, line);
        }
      case FestMotif.rakhi:
        canvas.drawLine(Offset(-s, 0), Offset(s, 0), line);
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          canvas.drawCircle(
            Offset(math.cos(a), math.sin(a)) * s * 0.42,
            s * 0.2,
            Paint()..color = _flame,
          );
        }
        canvas.drawCircle(Offset.zero, s * 0.3, gold);
      case FestMotif.moon:
        canvas.drawCircle(
          Offset.zero,
          s * 0.85,
          Paint()..color = const Color(0xFFFFF1C4),
        );
      case FestMotif.crescent:
        canvas.saveLayer(
          Rect.fromCircle(center: Offset.zero, radius: s),
          Paint(),
        );
        canvas.drawCircle(Offset.zero, s * 0.85, fill);
        canvas.drawCircle(
          Offset(s * 0.35, -s * 0.15),
          s * 0.75,
          Paint()..blendMode = BlendMode.clear,
        );
        canvas.restore();
        _star(canvas, Offset(s * 0.45, -s * 0.1), s * 0.22, gold);
      case FestMotif.fair:
        // A Ferris wheel, the sign of every melo.
        canvas.drawCircle(Offset(0, -s * 0.1), s * 0.75, line);
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          final Offset p =
              Offset(0, -s * 0.1) + Offset(math.cos(a), math.sin(a)) * s * 0.75;
          canvas.drawLine(
            Offset(0, -s * 0.1),
            p,
            line..strokeWidth = r * 0.035,
          );
          canvas.drawCircle(p, s * 0.12, gold);
        }
        canvas.drawLine(
          Offset(0, -s * 0.1),
          Offset(-s * 0.5, s),
          line..strokeWidth = r * 0.06,
        );
        canvas.drawLine(Offset(0, -s * 0.1), Offset(s * 0.5, s), line);
      case FestMotif.lotus:
        for (int i = -2; i <= 2; i++) {
          canvas.save();
          canvas.rotate(i * 0.42);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(0, -s * 0.35),
              width: s * 0.45,
              height: s * 1.1,
            ),
            i == 0 ? gold : fill,
          );
          canvas.restore();
        }
      case FestMotif.flame:
        final Path f = Path()
          ..moveTo(-s * 0.5, s * 0.6)
          ..quadraticBezierTo(-s * 0.7, -s * 0.2, 0, -s)
          ..quadraticBezierTo(s * 0.7, -s * 0.2, s * 0.5, s * 0.6)
          ..close();
        canvas.drawPath(f, Paint()..color = _flame);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, s * 0.25),
            width: s * 0.45,
            height: s * 0.7,
          ),
          fill,
        );
      case FestMotif.star:
        _star(canvas, Offset.zero, s * 0.95, fill);
        _star(canvas, Offset.zero, s * 0.4, gold);
      case FestMotif.matki:
        canvas.drawLine(Offset(0, -s), Offset(0, -s * 0.55), line);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, s * 0.15),
            width: s * 1.5,
            height: s * 1.3,
          ),
          Paint()..color = const Color(0xFFC4622D),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(0, -s * 0.5),
            width: s * 0.6,
            height: s * 0.2,
          ),
          gold,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -s * 0.4),
            width: s * 0.55,
            height: s * 0.2,
          ),
          fill,
        );
      case FestMotif.drum:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: s * 1.7, height: s),
            Radius.circular(s * 0.5),
          ),
          gold,
        );
        for (int i = 0; i < 5; i++) {
          final double x = -s * 0.6 + i * s * 0.3;
          canvas.drawLine(
            Offset(x, -s * 0.45),
            Offset(x + s * 0.15, s * 0.45),
            line..strokeWidth = r * 0.03,
          );
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-s * 0.85, 0),
            width: s * 0.25,
            height: s,
          ),
          fill,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(s * 0.85, 0),
            width: s * 0.25,
            height: s,
          ),
          fill,
        );
      case FestMotif.sun:
        for (int i = 0; i < 12; i++) {
          final double a = i * math.pi / 6;
          canvas.drawLine(
            Offset(math.cos(a), math.sin(a)) * s * 0.6,
            Offset(math.cos(a), math.sin(a)) * s,
            line..strokeWidth = r * 0.06,
          );
        }
        canvas.drawCircle(Offset.zero, s * 0.5, gold);
      case FestMotif.toran:
        canvas.drawLine(Offset(-s, -s * 0.6), Offset(s, -s * 0.6), line);
        for (int i = 0; i < 5; i++) {
          final double x = -s * 0.8 + i * s * 0.4;
          final Path leaf = Path()
            ..moveTo(x - s * 0.13, -s * 0.6)
            ..quadraticBezierTo(x, s * 0.4, x, s * 0.5)
            ..quadraticBezierTo(x, s * 0.4, x + s * 0.13, -s * 0.6)
            ..close();
          canvas.drawPath(
            leaf,
            i.isEven ? (Paint()..color = const Color(0xFF7DC383)) : gold,
          );
        }
    }
    canvas.restore();
  }

  void _star(Canvas canvas, Offset c, double r, Paint p) {
    final Path path = Path();
    for (int i = 0; i < 10; i++) {
      final double a = -math.pi / 2 + i * math.pi / 5;
      final double rr = i.isEven ? r : r * 0.45;
      final Offset q = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(path..close(), p);
  }

  @override
  bool shouldRepaint(_MotifPainter old) => old.motif != motif || old.ink != ink;
}

/// The Gujarati year as a wheel: twelve months in six coloured seasons,
/// Kartak at the top, the chosen month raised, today's marked.
class GSYearWheel extends StatelessWidget {
  const GSYearWheel({
    super.key,
    required this.labels,
    required this.colours,
    required this.counts,
    required this.chosen,
    required this.now,
    required this.onChosen,
    required this.centre,
  });

  /// Month names, Kartak first.
  final List<String> labels;
  final List<Color> colours;
  final List<int> counts;
  final int? chosen;
  final int now;
  final ValueChanged<int> onChosen;
  final Widget centre;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final double d = math.min(c.maxWidth, 340);
      final double r = d / 2;
      final double ring = r * 0.36;
      return Center(
        child: SizedBox.square(
          dimension: d,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: GestureDetector(
                  onTapUp: (TapUpDetails t) {
                    final Offset v = t.localPosition - Offset(r, r);
                    if (v.distance < r - ring || v.distance > r) return;
                    // Kartak's segment is centred at the top.
                    double a = math.atan2(v.dx, -v.dy) + math.pi / 12;
                    if (a < 0) a += 2 * math.pi;
                    onChosen((a / (math.pi / 6)).floor() % 12);
                  },
                  child: CustomPaint(
                    painter: _WheelPainter(colours, chosen, now, ring, counts),
                  ),
                ),
              ),
              for (int i = 0; i < 12; i++) _label(i, r, ring),
              Center(
                child: SizedBox.square(
                  dimension: (r - ring) * 1.6,
                  child: Center(child: centre),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _label(int i, double r, double ring) {
    final double a = i * math.pi / 6;
    final Offset p =
        Offset(r, r) + Offset(math.sin(a), -math.cos(a)) * (r - ring / 2);
    const double w = 64;
    return Positioned(
      left: p.dx - w / 2,
      top: p.dy - 14,
      width: w,
      height: 28,
      child: Semantics(
        button: true,
        selected: chosen == i,
        label: '${labels[i]}, ${counts[i]}',
        child: GestureDetector(
          onTap: () => onChosen(i),
          child: Center(
            child: FittedBox(
              child: Text(
                labels[i],
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: chosen == i ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 13,
                  shadows: const <Shadow>[
                    Shadow(blurRadius: 2, color: Colors.black45),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.colours, this.chosen, this.now, this.ring, this.counts);

  final List<Color> colours;
  final int? chosen;
  final int now;
  final double ring;
  final List<int> counts;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    const double seg = math.pi / 6;
    for (int i = 0; i < 12; i++) {
      final double start = -math.pi / 2 - seg / 2 + i * seg;
      final bool on = chosen == i;
      final double outer = on ? r : r * 0.96;
      final Paint p = Paint()
        ..color = on ? colours[i] : Color.lerp(colours[i], Colors.white, 0.12)!;
      final Path path = Path()
        ..arcTo(
          Rect.fromCircle(center: c, radius: outer),
          start + 0.01,
          seg - 0.02,
          true,
        )
        ..arcTo(
          Rect.fromCircle(center: c, radius: r - ring),
          start + seg - 0.01,
          -(seg - 0.02),
          false,
        )
        ..close();
      canvas.drawPath(path, p);
      // A bead for each festival in the month, on the inner rim.
      final int n = math.min(counts[i], 6);
      for (int k = 0; k < n; k++) {
        final double a = start + seg * (k + 1) / (n + 1);
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * (r - ring + 6),
          2.4,
          Paint()..color = _cream,
        );
      }
      if (i == now) {
        final double a = start + seg / 2;
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * (outer + 0.5),
          5,
          Paint()..color = _gold,
        );
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * (outer + 0.5),
          5,
          Paint()
            ..color = _maroon
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
    canvas.drawCircle(
      c,
      r - ring - 3,
      Paint()
        ..color = _gold.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.chosen != chosen || old.now != now || old.counts != counts;
}
