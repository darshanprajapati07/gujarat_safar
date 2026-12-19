import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/heritage_info.dart';

const Color _stone = Color(0xFFE3C48F);
const Color _stoneDark = Color(0xFFB88A4E);
const Color _shadow = Color(0xFF6B4A2B);
const Color _gold = Color(0xFFD4A72C);
const Color _cream = Color(0xFFFFF8E8);
const Color _water = Color(0xFF2F6F73);

/// Looking down a stepwell at golden hour: tier below tier of carved
/// pavilions narrowing to the water, light rippling on it, pigeons
/// crossing the sky. Still when animations are turned off.
class GSVavScene extends StatefulWidget {
  const GSVavScene({super.key, this.animate = true});

  final bool animate;

  @override
  State<GSVavScene> createState() => _GSVavSceneState();
}

class _GSVavSceneState extends State<GSVavScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GSVavScene old) {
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
        ..value = 0.3;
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
            CustomPaint(painter: _VavPainter(_c.value), size: Size.infinite),
      ),
    ),
  );
}

class _VavPainter extends CustomPainter {
  _VavPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    // The sky over the well.
    final Rect sky = Rect.fromLTWH(0, 0, w, h * 0.3);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF2B56B), Color(0xFFF8DDA4)],
        ).createShader(sky),
    );
    // The sun low on the left, rays slowly turning.
    final Offset sun = Offset(w * 0.18, h * 0.13);
    canvas.drawCircle(
      sun,
      h * 0.2,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF1C4).withValues(alpha: 0.9),
            const Color(0xFFFFF1C4).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: h * 0.2)),
    );
    canvas.drawCircle(sun, h * 0.055, Paint()..color = const Color(0xFFFFF4D6));

    // Tiers: each narrower and deeper, columns and little domes.
    const int tiers = 6;
    final double top = h * 0.3;
    final double bottom = h * 0.9;
    for (int i = 0; i < tiers; i++) {
      final double y0 = top + (bottom - top) * i / tiers;
      final double y1 = top + (bottom - top) * (i + 1) / tiers;
      final double inset = w * 0.07 * i;
      final Rect band = Rect.fromLTRB(inset, y0, w - inset, y1);
      final double shade = i / tiers;
      canvas.drawRect(
        band,
        Paint()..color = Color.lerp(_stone, _shadow, shade * 0.75)!,
      );
      // The ledge at its top.
      canvas.drawRect(
        Rect.fromLTRB(inset, y0, w - inset, y0 + 3),
        Paint()..color = Color.lerp(_cream, _stoneDark, shade)!,
      );
      // Pillars, with a dark opening between each pair.
      final int n = 7 + i % 2;
      final double bw = band.width / n;
      for (int k = 0; k < n; k++) {
        final double x = band.left + bw * k;
        final Rect open = Rect.fromLTRB(
          x + bw * 0.22,
          y0 + (y1 - y0) * 0.28,
          x + bw * 0.78,
          y1 - 2,
        );
        final Path arch = Path()
          ..moveTo(open.left, open.bottom)
          ..lineTo(open.left, open.top + open.width * 0.4)
          ..quadraticBezierTo(
            open.center.dx,
            open.top - open.width * 0.25,
            open.right,
            open.top + open.width * 0.4,
          )
          ..lineTo(open.right, open.bottom)
          ..close();
        canvas.drawPath(
          arch,
          Paint()
            ..color = Color.lerp(_shadow, Colors.black, 0.3 + shade * 0.4)!,
        );
        // A carved figure's hint in every other niche.
        if ((k + i).isEven) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(
                open.center.dx,
                open.center.dy + open.height * 0.1,
              ),
              width: open.width * 0.35,
              height: open.height * 0.55,
            ),
            Paint()..color = Color.lerp(_stone, _shadow, 0.35 + shade * 0.4)!,
          );
        }
      }
    }
    // The side walls drawing the eye down.
    final Paint wall = Paint()..color = _stoneDark.withValues(alpha: 0.55);
    canvas.drawPath(
      Path()
        ..moveTo(0, top)
        ..lineTo(w * 0.07 * tiers, bottom)
        ..lineTo(0, bottom)
        ..close(),
      wall,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, top)
        ..lineTo(w - w * 0.07 * tiers, bottom)
        ..lineTo(w, bottom)
        ..close(),
      wall,
    );

    // The water, with light rippling on it.
    final Rect pool = Rect.fromLTRB(0, bottom, w, h);
    canvas.drawRect(
      pool,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_water, Color(0xFF173E42)],
        ).createShader(pool),
    );
    for (int k = 0; k < 9; k++) {
      final double phase = (t * 2 + k / 9) % 1;
      final double x = w * ((k * 0.37) % 1);
      canvas.drawLine(
        Offset(
          x - 12 - phase * 8,
          bottom + (h - bottom) * (0.25 + 0.5 * ((k * 0.61) % 1)),
        ),
        Offset(
          x + 12 + phase * 8,
          bottom + (h - bottom) * (0.25 + 0.5 * ((k * 0.61) % 1)),
        ),
        Paint()
          ..color = _cream.withValues(alpha: 0.5 * (1 - phase))
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // Pigeons crossing the sky.
    for (int k = 0; k < 4; k++) {
      final double p = (t + k * 0.23) % 1;
      final Offset b = Offset(
        -20 + (w + 40) * p,
        h * (0.08 + 0.05 * k) + math.sin(p * math.pi * 6 + k) * 4,
      );
      final double flap = math.sin((t * 40 + k) * math.pi) * 3;
      canvas.drawPath(
        Path()
          ..moveTo(b.dx - 6, b.dy - flap)
          ..quadraticBezierTo(b.dx - 3, b.dy - 3, b.dx, b.dy)
          ..quadraticBezierTo(b.dx + 3, b.dy - 3, b.dx + 6, b.dy - flap),
        Paint()
          ..color = _shadow.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_VavPainter old) => old.t != t;
}

/// A site's own small picture, inside a carved jharokha arch in its age's
/// colour.
class GSHerMotif extends StatelessWidget {
  const GSHerMotif({
    super.key,
    required this.motif,
    required this.ink,
    this.size = 56,
  });

  final HerMotif motif;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size,
      height: size * 1.12,
      child: CustomPaint(painter: _MotifPainter(motif, ink)),
    ),
  );
}

/// The jharokha arch outline in a [w] x [h] box.
Path _archPath(double w, double h) => Path()
  ..moveTo(0, h)
  ..lineTo(0, h * 0.42)
  ..cubicTo(0, h * 0.16, w * 0.3, h * 0.12, w * 0.5, 0)
  ..cubicTo(w * 0.7, h * 0.12, w, h * 0.16, w, h * 0.42)
  ..lineTo(w, h)
  ..close();

class _MotifPainter extends CustomPainter {
  _MotifPainter(this.motif, this.ink);

  final HerMotif motif;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path arch = _archPath(w, h);
    canvas.drawPath(
      arch,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(ink, Colors.white, 0.2)!,
            Color.lerp(ink, Colors.black, 0.25)!,
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      arch,
      Paint()
        ..color = _gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, w * 0.035),
    );
    canvas.save();
    canvas.clipPath(arch);
    // Ground line.
    canvas.drawRect(
      Rect.fromLTRB(0, h * 0.86, w, h),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    final Paint fill = Paint()..color = _cream;
    final Paint gold = Paint()..color = _gold;
    final Paint dark = Paint()..color = Color.lerp(ink, Colors.black, 0.45)!;
    final Paint line = Paint()
      ..color = _cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;
    final double cx = w / 2;
    final double base = h * 0.86;
    switch (motif) {
      case HerMotif.stepwell:
        for (int i = 0; i < 4; i++) {
          final double y = h * 0.36 + i * h * 0.12;
          final double inset = w * (0.14 + i * 0.07);
          canvas.drawRect(
            Rect.fromLTRB(inset, y, w - inset, y + h * 0.1),
            i.isEven ? fill : gold,
          );
          for (int k = 1; k < 4; k++) {
            final double x = inset + (w - 2 * inset) * k / 4;
            canvas.drawLine(
              Offset(x, y + 2),
              Offset(x, y + h * 0.1),
              Paint()
                ..color = dark.color
                ..strokeWidth = 1.2,
            );
          }
        }
        canvas.drawRect(
          Rect.fromLTRB(w * 0.4, h * 0.84, w * 0.6, base),
          Paint()..color = const Color(0xFF7FC4C9),
        );
      case HerMotif.fort:
        final Rect r = Rect.fromLTRB(w * 0.14, h * 0.46, w * 0.86, base);
        canvas.drawRect(r, fill);
        for (int k = 0; k < 6; k++) {
          final double x = r.left + r.width * k / 5.5;
          canvas.drawRect(
            Rect.fromLTWH(x, r.top - h * 0.06, r.width / 11, h * 0.06),
            fill,
          );
        }
        canvas.drawRect(
          Rect.fromLTRB(w * 0.08, h * 0.38, w * 0.26, base),
          gold,
        );
        canvas.drawRect(
          Rect.fromLTRB(w * 0.74, h * 0.38, w * 0.92, base),
          gold,
        );
        canvas.drawPath(
          _archPath(
            w * 0.22,
            h * 0.2,
          ).shift(Offset(cx - w * 0.11, base - h * 0.2)),
          dark,
        );
      case HerMotif.shikhara:
        final Path s = Path()
          ..moveTo(w * 0.22, base)
          ..lineTo(w * 0.22, h * 0.62)
          ..quadraticBezierTo(w * 0.28, h * 0.3, cx, h * 0.2)
          ..quadraticBezierTo(w * 0.72, h * 0.3, w * 0.78, h * 0.62)
          ..lineTo(w * 0.78, base)
          ..close();
        canvas.drawPath(s, fill);
        for (int i = 1; i < 5; i++) {
          final double y = h * 0.2 + (h * 0.42) * i / 5;
          canvas.drawLine(
            Offset(w * 0.3, y),
            Offset(w * 0.7, y),
            Paint()
              ..color = _gold
              ..strokeWidth = 1.2,
          );
        }
        canvas.drawCircle(Offset(cx, h * 0.18), w * 0.06, gold);
        canvas.drawLine(
          Offset(cx, h * 0.12),
          Offset(cx, h * 0.04),
          line..strokeWidth = w * 0.025,
        );
        canvas.drawPath(
          _archPath(
            w * 0.18,
            h * 0.16,
          ).shift(Offset(cx - w * 0.09, base - h * 0.16)),
          dark,
        );
      case HerMotif.dome:
        canvas.drawRect(
          Rect.fromLTRB(w * 0.18, h * 0.56, w * 0.82, base),
          fill,
        );
        canvas.drawArc(
          Rect.fromLTRB(w * 0.26, h * 0.3, w * 0.74, h * 0.78),
          math.pi,
          math.pi,
          true,
          gold,
        );
        canvas.drawLine(
          Offset(cx, h * 0.3),
          Offset(cx, h * 0.2),
          line..strokeWidth = w * 0.025,
        );
        for (int k = 0; k < 3; k++) {
          final double x = w * (0.28 + k * 0.17);
          canvas.drawPath(
            _archPath(w * 0.1, h * 0.14).shift(Offset(x, base - h * 0.16)),
            dark,
          );
        }
      case HerMotif.minaret:
        canvas.drawRect(Rect.fromLTRB(w * 0.3, h * 0.6, w * 0.7, base), fill);
        canvas.drawPath(
          _archPath(
            w * 0.16,
            h * 0.16,
          ).shift(Offset(cx - w * 0.08, base - h * 0.16)),
          dark,
        );
        for (final double x in <double>[w * 0.16, w * 0.74]) {
          canvas.drawRect(Rect.fromLTRB(x, h * 0.24, x + w * 0.1, base), fill);
          for (int i = 0; i < 3; i++) {
            canvas.drawRect(
              Rect.fromLTRB(
                x - w * 0.02,
                h * (0.36 + i * 0.16),
                x + w * 0.12,
                h * (0.38 + i * 0.16),
              ),
              gold,
            );
          }
          canvas.drawCircle(Offset(x + w * 0.05, h * 0.23), w * 0.06, gold);
        }
      case HerMotif.palace:
        canvas.drawRect(Rect.fromLTRB(w * 0.1, h * 0.5, w * 0.9, base), fill);
        for (int k = 0; k < 5; k++) {
          final double x = w * (0.14 + k * 0.15);
          canvas.drawPath(
            _archPath(w * 0.1, h * 0.12).shift(Offset(x, h * 0.58)),
            dark,
          );
          canvas.drawPath(
            _archPath(w * 0.1, h * 0.1).shift(Offset(x, base - h * 0.12)),
            dark,
          );
        }
        canvas.drawArc(
          Rect.fromLTRB(w * 0.36, h * 0.3, w * 0.64, h * 0.6),
          math.pi,
          math.pi,
          true,
          gold,
        );
        canvas.drawRect(
          Rect.fromLTRB(w * 0.12, h * 0.4, w * 0.24, h * 0.5),
          gold,
        );
        canvas.drawRect(
          Rect.fromLTRB(w * 0.76, h * 0.4, w * 0.88, h * 0.5),
          gold,
        );
      case HerMotif.caves:
        canvas.drawRect(
          Rect.fromLTRB(0, h * 0.4, w, base),
          Paint()..color = const Color(0xFFC9A877),
        );
        for (int k = 0; k < 3; k++) {
          final double x = w * (0.1 + k * 0.29);
          canvas.drawPath(
            _archPath(w * 0.22, h * 0.3).shift(Offset(x, base - h * 0.3)),
            dark,
          );
          canvas.drawLine(
            Offset(x + w * 0.11, base - h * 0.2),
            Offset(x + w * 0.11, base),
            Paint()
              ..color = const Color(0xFFC9A877)
              ..strokeWidth = w * 0.03,
          );
        }
      case HerMotif.ruins:
        // Brick walls in a grid, as excavated Harappan blocks.
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            final double x = w * (0.12 + c * 0.2);
            final double y = h * (0.46 + r * 0.1);
            if ((r + c) % 3 == 0) continue;
            canvas.drawRect(
              Rect.fromLTWH(x, y, w * 0.17, h * 0.07),
              (r + c).isEven ? fill : gold,
            );
          }
        }
        canvas.drawRect(
          Rect.fromLTRB(w * 0.36, h * 0.3, w * 0.64, h * 0.42),
          Paint()..color = const Color(0xFF7FC4C9),
        );
      case HerMotif.gate:
        canvas.drawRect(Rect.fromLTRB(w * 0.1, h * 0.36, w * 0.9, base), fill);
        for (int k = 0; k < 3; k++) {
          final double x = w * (0.16 + k * 0.24);
          canvas.drawPath(
            _archPath(w * 0.2, h * 0.36).shift(Offset(x, base - h * 0.36)),
            dark,
          );
        }
        canvas.drawRect(
          Rect.fromLTRB(w * 0.1, h * 0.32, w * 0.9, h * 0.36),
          gold,
        );
      case HerMotif.jali:
        // A tree-of-life lattice in a window, as at Sidi Saiyyed.
        final Rect r = Rect.fromLTRB(w * 0.14, h * 0.3, w * 0.86, base);
        canvas.drawPath(_archPath(r.width, r.height).shift(r.topLeft), dark);
        canvas.drawLine(
          Offset(cx, base),
          Offset(cx, h * 0.42),
          line..strokeWidth = w * 0.035,
        );
        for (int i = 0; i < 4; i++) {
          final double y = h * (0.46 + i * 0.09);
          final double s = w * (0.1 + i * 0.05);
          canvas.drawLine(
            Offset(cx, y + h * 0.05),
            Offset(cx - s, y),
            line..strokeWidth = w * 0.022,
          );
          canvas.drawLine(Offset(cx, y + h * 0.05), Offset(cx + s, y), line);
          canvas.drawCircle(Offset(cx - s, y), w * 0.025, gold);
          canvas.drawCircle(Offset(cx + s, y), w * 0.025, gold);
        }
      case HerMotif.ashram:
        final Path roof = Path()
          ..moveTo(w * 0.1, h * 0.58)
          ..lineTo(cx, h * 0.36)
          ..lineTo(w * 0.9, h * 0.58)
          ..close();
        canvas.drawPath(roof, gold);
        canvas.drawRect(
          Rect.fromLTRB(w * 0.18, h * 0.58, w * 0.82, base),
          fill,
        );
        canvas.drawRect(
          Rect.fromLTRB(w * 0.42, h * 0.68, w * 0.58, base),
          dark,
        );
        // The spinning wheel, the charkha.
        canvas.drawCircle(
          Offset(w * 0.72, h * 0.22),
          w * 0.12,
          line..strokeWidth = w * 0.025,
        );
        for (int k = 0; k < 4; k++) {
          final double a = k * math.pi / 4;
          canvas.drawLine(
            Offset(w * 0.72, h * 0.22) +
                Offset(math.cos(a), math.sin(a)) * w * 0.12,
            Offset(w * 0.72, h * 0.22) -
                Offset(math.cos(a), math.sin(a)) * w * 0.12,
            line..strokeWidth = w * 0.015,
          );
        }
      case HerMotif.lake:
        canvas.drawRect(
          Rect.fromLTRB(0, h * 0.6, w, base),
          Paint()..color = const Color(0xFF7FC4C9),
        );
        for (int i = 0; i < 3; i++) {
          canvas.drawLine(
            Offset(w * (0.15 + i * 0.25), h * (0.68 + i * 0.05)),
            Offset(w * (0.3 + i * 0.25), h * (0.68 + i * 0.05)),
            line..strokeWidth = w * 0.02,
          );
        }
        for (final double x in <double>[w * 0.12, w * 0.68]) {
          canvas.drawRect(
            Rect.fromLTRB(x, h * 0.44, x + w * 0.2, h * 0.6),
            fill,
          );
          canvas.drawArc(
            Rect.fromLTRB(x, h * 0.36, x + w * 0.2, h * 0.52),
            math.pi,
            math.pi,
            true,
            gold,
          );
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MotifPainter old) => old.motif != motif || old.ink != ink;
}

/// Gujarat's outline, roughly, as (latitude, longitude) points round the
/// coast and the borders: a picture to place the sites on, not a survey
/// map.
const List<(double, double)> _gujarat = <(double, double)>[
  (24.30, 68.85),
  (24.45, 69.60),
  (24.60, 70.50),
  (24.40, 71.10),
  (24.60, 71.60),
  (24.65, 72.30),
  (24.55, 72.80),
  (24.20, 73.10),
  (23.80, 73.40),
  (23.40, 73.70),
  (23.30, 74.10),
  (22.90, 74.30),
  (22.50, 74.20),
  (22.10, 74.10),
  (21.80, 73.80),
  (21.55, 74.00),
  (21.20, 73.90),
  (20.90, 73.80),
  (20.60, 73.70),
  (20.25, 73.20),
  (20.15, 72.85),
  (20.40, 72.85),
  (20.90, 72.80),
  (21.10, 72.65),
  (21.45, 72.60),
  (21.75, 72.55),
  (22.20, 72.70),
  (22.30, 72.55),
  (21.85, 72.25),
  (21.60, 72.25),
  (21.10, 71.80),
  (20.85, 71.35),
  (20.75, 70.90),
  (20.90, 70.40),
  (21.20, 70.05),
  (21.65, 69.55),
  (22.20, 69.00),
  (22.45, 69.05),
  (22.50, 69.70),
  (22.40, 70.10),
  (22.75, 70.40),
  (22.95, 70.45),
  (23.00, 70.20),
  (22.85, 69.70),
  (22.80, 69.30),
  (23.00, 68.90),
  (23.25, 68.65),
  (23.60, 68.45),
  (23.85, 68.65),
];

const double _minLat = 20.0;
const double _maxLat = 24.8;
const double _minLng = 68.3;
const double _maxLng = 74.5;

/// Where a point falls in a box of [size], keeping the map's shape.
Offset mapPoint(double lat, double lng, Size size) {
  final double sx = size.width / (_maxLng - _minLng);
  final double sy = size.height / (_maxLat - _minLat);
  final double s = math.min(sx, sy);
  final double ox = (size.width - (_maxLng - _minLng) * s) / 2;
  final double oy = (size.height - (_maxLat - _minLat) * s) / 2;
  return Offset(ox + (lng - _minLng) * s, oy + (_maxLat - lat) * s);
}

/// A dot on the heritage map.
typedef MapDot = ({double lat, double lng, Color colour, bool big});

/// Gujarat with a dot for each site; [chosen] is ringed.
class GSHeritageMap extends StatelessWidget {
  const GSHeritageMap({super.key, required this.dots, this.chosen, this.onTap});

  final List<MapDot> dots;
  final int? chosen;

  /// Called with the nearest dot's index, when a tap lands near one.
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final Size size = Size(c.maxWidth, c.maxWidth * 0.78);
      return GestureDetector(
        onTapUp: onTap == null
            ? null
            : (TapUpDetails t) {
                int? best;
                double bestD = 28;
                for (int i = 0; i < dots.length; i++) {
                  final double d =
                      (mapPoint(dots[i].lat, dots[i].lng, size) -
                              t.localPosition)
                          .distance;
                  if (d < bestD) {
                    best = i;
                    bestD = d;
                  }
                }
                if (best != null) onTap!(best);
              },
        child: CustomPaint(size: size, painter: _MapPainter(dots, chosen)),
      );
    },
  );
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.dots, this.chosen);

  final List<MapDot> dots;
  final int? chosen;

  @override
  void paint(Canvas canvas, Size size) {
    final Path land = Path();
    for (int i = 0; i < _gujarat.length; i++) {
      final Offset p = mapPoint(_gujarat[i].$1, _gujarat[i].$2, size);
      i == 0 ? land.moveTo(p.dx, p.dy) : land.lineTo(p.dx, p.dy);
    }
    land.close();
    // Sea-blue shadow, then the land in sandstone with a gold coast.
    canvas.drawPath(
      land.shift(const Offset(3, 4)),
      Paint()..color = const Color(0xFF24527A).withValues(alpha: 0.15),
    );
    canvas.drawPath(land, Paint()..color = const Color(0xFFF3E2BE));
    canvas.drawPath(
      land,
      Paint()
        ..color = _gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
    for (int i = 0; i < dots.length; i++) {
      final MapDot d = dots[i];
      final Offset p = mapPoint(d.lat, d.lng, size);
      final double r = d.big ? 6.5 : 4.5;
      canvas.drawCircle(p, r + 1.5, Paint()..color = Colors.white);
      canvas.drawCircle(p, r, Paint()..color = d.colour);
      if (d.big) {
        canvas.drawCircle(
          p,
          r + 3.5,
          Paint()
            ..color = _gold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }
    if (chosen case final int c when c < dots.length) {
      final Offset p = mapPoint(dots[c].lat, dots[c].lng, size);
      canvas.drawCircle(
        p,
        12,
        Paint()
          ..color = const Color(0xFF8B1E2D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.chosen != chosen || old.dots != dots;
}
