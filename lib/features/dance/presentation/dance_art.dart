import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../models/dance_info.dart';

/// A drawing of one dance, made only from what the team recorded about it:
/// how the dancers stand, who they are and what they hold. Used where there
/// is no photo, so every dance looks like itself, not like a stock picture.
class GSDanceScene extends StatefulWidget {
  const GSDanceScene({
    super.key,
    required this.info,
    this.animate = false,
    this.dancers,
  });

  final DanceInfo info;
  final bool animate;

  /// Fewer for small pictures; null picks a number that suits the formation.
  final int? dancers;

  @override
  State<GSDanceScene> createState() => _GSDanceSceneState();
}

class _GSDanceSceneState extends State<GSDanceScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
    value: 0.07,
  );

  void _sync() {
    if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GSDanceScene old) {
    super.didUpdateWidget(old);
    _sync();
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
          builder: (_, _) => CustomPaint(
            painter: DanceScenePainter(
              info: widget.info,
              t: _c.value,
              dancers: widget.dancers,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Sky and ground of a scene.
(Color, Color, Color) danceColors(DanceType? type) => switch (type) {
  DanceType.garba => const (
    Color(0xFF1B2347),
    Color(0xFF4A2347),
    Color(0xFF8A4A2E),
  ),
  DanceType.raas => const (
    Color(0xFF143B52),
    Color(0xFF2C6470),
    Color(0xFF9A6A3A),
  ),
  DanceType.adivasi => const (
    Color(0xFF1D4A3A),
    Color(0xFF4E7A46),
    Color(0xFF8C6A3C),
  ),
  DanceType.work => const (
    Color(0xFF2B6C87),
    Color(0xFF8DB9B4),
    Color(0xFFC79A62),
  ),
  DanceType.devotional => const (
    Color(0xFF12403F),
    Color(0xFF2E6B5E),
    Color(0xFF7D5A3A),
  ),
  DanceType.theatre => const (
    Color(0xFF45182B),
    Color(0xFF7A2E36),
    Color(0xFFA0683C),
  ),
  _ => const (Color(0xFF2A3358), Color(0xFF6B4456), Color(0xFF97623C)),
};

class _Place {
  const _Place(this.at, this.scale, this.facing, this.index);
  final Offset at;
  final double scale;

  /// -1 looks left, 1 looks right.
  final double facing;
  final int index;
}

class DanceScenePainter extends CustomPainter {
  const DanceScenePainter({required this.info, required this.t, this.dancers});

  final DanceInfo info;

  /// 0..1 through one lap.
  final double t;
  final int? dancers;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final double w = size.width;
    final double h = size.height;
    final (Color top, Color low, Color ground) = danceColors(info.type);
    final double horizon = h * 0.5;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, low],
        ).createShader(Rect.fromLTWH(0, 0, w, horizon * 1.2)),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, horizon, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.lerp(ground, low, 0.45)!,
            ground,
            Color.lerp(ground, Colors.black, 0.25)!,
          ],
        ).createShader(Rect.fromLTRB(0, horizon, w, h)),
    );
    if (info.type == DanceType.garba) _lamps(canvas, size);

    if (!_knowsCostume) {
      _instrument(canvas, size);
      canvas.restore();
      return;
    }

    final Offset centre = Offset(w / 2, h * 0.7);
    final double rx = math.min(w * 0.4, h * 1.05);
    final double ry = h * 0.17;
    final bool garbo = info.type == DanceType.garba;
    if (garbo) {
      // Light from the pot falling on the chowk.
      canvas.drawOval(
        Rect.fromCenter(center: centre, width: rx * 2.5, height: ry * 3.4),
        Paint()
          ..shader =
              RadialGradient(
                colors: <Color>[
                  MotifColors.haldi.withValues(alpha: 0.6),
                  MotifColors.marigold.withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCenter(
                  center: centre,
                  width: rx * 2.5,
                  height: ry * 3.4,
                ),
              ),
      );
    }

    final double figure = h * 0.4;
    final List<_Place> places = _places(centre, rx, ry, w)
      ..sort((_Place a, _Place b) => a.at.dy.compareTo(b.at.dy));
    bool potDrawn = !garbo;
    for (final _Place p in places) {
      if (!potDrawn && p.at.dy > centre.dy) {
        paintGarbo(canvas, centre, h * 0.1, glow: 0.8 + 0.2 * math.sin(t * 60));
        potDrawn = true;
      }
      _dancer(canvas, p, figure * p.scale);
    }
    if (!potDrawn) paintGarbo(canvas, centre, h * 0.1, glow: 0.9);
    canvas.restore();
  }

  /// The dancers are drawn in chaniya choli and kediyu. Only kinds that are
  /// danced in them get dancers; dressing, say, Siddi or Dangi dancers that
  /// way would be wrong, so those show an instrument instead.
  bool get _knowsCostume => switch (info.type) {
    DanceType.garba || DanceType.raas || DanceType.work => true,
    _ => false,
  };

  void _instrument(Canvas canvas, Size size) {
    final double h = size.height;
    final Offset c = Offset(size.width / 2, h * 0.58);
    final double beat =
        math.pow(math.sin(t * 2 * math.pi * 12).abs(), 6) as double;
    canvas.drawCircle(
      c,
      h * 0.46,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            MotifColors.haldi.withValues(alpha: 0.34 + 0.12 * beat),
            MotifColors.haldi.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: h * 0.46)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, h * 0.83),
        width: h * 0.72,
        height: h * 0.07,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    if (info.type == DanceType.theatre) {
      for (final double side in const <double>[-1, 1]) {
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..scale(side, 1)
          ..rotate(-0.95);
        _paintBhungal(canvas, h * 0.72);
        canvas.restore();
      }
    } else {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(-0.1);
      _paintDrum(canvas, h * (0.5 + 0.012 * beat));
      canvas.restore();
    }
  }

  /// A long metal horn, its bell to the right.
  void _paintBhungal(Canvas canvas, double len) {
    final double r = len * 0.016;
    final Path horn = Path()
      ..moveTo(-len / 2, -r)
      ..lineTo(len * 0.2, -r * 1.5)
      ..quadraticBezierTo(len * 0.42, -r * 2.2, len / 2, -len * 0.11)
      ..lineTo(len / 2, len * 0.11)
      ..quadraticBezierTo(len * 0.42, r * 2.2, len * 0.2, r * 1.5)
      ..lineTo(-len / 2, r)
      ..close();
    canvas.drawPath(
      horn,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFF6D98A),
            Color(0xFFD29A35),
            Color(0xFF8E5A1E),
          ],
        ).createShader(Rect.fromLTRB(-len / 2, -len * 0.1, len / 2, len * 0.1)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(len / 2, 0),
        width: len * 0.05,
        height: len * 0.22,
      ),
      Paint()..color = const Color(0xFF6E4316),
    );
    final Paint ring = Paint()..color = const Color(0xFF8E5A1E);
    for (final double x in const <double>[-0.48, -0.2, 0.08]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(len * x, 0),
          width: r * 1.2,
          height: r * 3.6,
        ),
        ring,
      );
    }
  }

  /// A two-headed wooden drum, seen from the side.
  void _paintDrum(Canvas canvas, double len) {
    final double end = len * 0.25;
    final double belly = len * 0.33;
    final Path body = Path()
      ..moveTo(-len / 2, -end)
      ..quadraticBezierTo(0, -belly * 1.25, len / 2, -end)
      ..lineTo(len / 2, end)
      ..quadraticBezierTo(0, belly * 1.25, -len / 2, end)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFC57A3E),
            Color(0xFF8A4A22),
            Color(0xFF54290F),
          ],
        ).createShader(Rect.fromLTRB(-len / 2, -belly, len / 2, belly)),
    );
    canvas
      ..save()
      ..clipPath(body);
    final Paint rope = Paint()
      ..color = const Color(0xFFF3E3C0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = len * 0.014
      ..strokeJoin = StrokeJoin.round;
    for (final double level in const <double>[-0.62, 0, 0.62]) {
      final Path zig = Path()..moveTo(-len / 2, belly * (level - 0.28));
      for (int i = 1; i <= 6; i++) {
        zig.lineTo(
          -len / 2 + len * i / 6,
          belly * (level + (i.isOdd ? 0.28 : -0.28)),
        );
      }
      canvas.drawPath(zig, rope);
    }
    canvas.restore();
    for (final double side in const <double>[-1, 1]) {
      final Rect head = Rect.fromCenter(
        center: Offset(side * len / 2, 0),
        width: len * 0.16,
        height: end * 2.1,
      );
      canvas
        ..drawOval(head, Paint()..color = MotifColors.kumkum)
        ..drawOval(
          head.deflate(len * 0.02),
          Paint()..color = const Color(0xFFF6EAD0),
        );
    }
  }

  /// A string of lights over a Navratri chowk.
  void _lamps(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint cord = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (int s = 0; s < 2; s++) {
      final double y0 = h * (0.16 + 0.09 * s);
      final double sag = h * 0.12;
      final Path path = Path()
        ..moveTo(0, y0)
        ..quadraticBezierTo(w / 2, y0 + sag * 2, w, y0);
      canvas.drawPath(path, cord);
      final int n = (w / 26).round();
      for (int i = 1; i < n; i++) {
        final double u = i / n;
        final Offset p = Offset(w * u, y0 + sag * 4 * u * (1 - u));
        final double r = h * 0.008 + 0.9;
        final double lit = 0.65 + 0.35 * math.sin(t * 50 + i * 2.1 + s);
        canvas.drawCircle(
          p,
          r * 2.6,
          Paint()..color = MotifColors.haldi.withValues(alpha: 0.16 * lit),
        );
        canvas.drawCircle(
          p,
          r,
          Paint()..color = MotifColors.haldi.withValues(alpha: lit),
        );
      }
    }
  }

  List<_Place> _places(Offset c, double rx, double ry, double w) {
    double depth(double y) => 0.86 + 0.28 * ((y - c.dy) / (2 * ry) + 0.5);
    final double step = 2 * math.pi * t;
    switch (info.formation) {
      case DanceFormation.rows:
        final int n = math.max(2, (dancers ?? 8) ~/ 2);
        final double sway = math.sin(step * 6);
        return <_Place>[
          for (int row = 0; row < 2; row++)
            for (int i = 0; i < n; i++)
              () {
                final double y = c.dy + ry * (row == 0 ? -0.85 : 0.95);
                final double x =
                    c.dx +
                    (n == 1 ? 0 : (i / (n - 1) - 0.5) * 2 * rx * 1.02) +
                    sway * w * 0.015 * (row == 0 ? 1 : -1);
                return _Place(
                  Offset(x, y),
                  depth(y),
                  row == 0 ? 1 : -1,
                  row * n + i,
                );
              }(),
        ];
      case DanceFormation.pairs:
        final int n = math.max(1, (dancers ?? 8) ~/ 2);
        return <_Place>[
          for (int p = 0; p < n; p++)
            for (final double side in const <double>[-1, 1])
              () {
                final double u = n == 1 ? 0 : (p / (n - 1) - 0.5) * 2;
                final double y = c.dy + ry * (p.isEven ? -0.6 : 0.75);
                final double x = c.dx + u * rx * 0.92 + side * w * 0.052;
                return _Place(
                  Offset(x, y),
                  depth(y),
                  -side,
                  p * 2 + (side > 0 ? 1 : 0),
                );
              }(),
        ];
      case DanceFormation.free:
        const List<Offset> spots = <Offset>[
          Offset(-0.9, -0.5),
          Offset(-0.35, -0.95),
          Offset(0.3, -0.7),
          Offset(0.95, -0.4),
          Offset(-0.6, 0.7),
          Offset(0.1, 0.5),
          Offset(0.72, 0.9),
        ];
        return <_Place>[
          for (int i = 0; i < math.min(dancers ?? 7, spots.length); i++)
            () {
              final double y = c.dy + spots[i].dy * ry;
              return _Place(
                Offset(c.dx + spots[i].dx * rx, y),
                depth(y),
                math.sin(step * 2 + i) >= 0 ? 1 : -1,
                i,
              );
            }(),
        ];
      case DanceFormation.seated:
      case DanceFormation.circle:
      case null:
        final bool sits = info.formation == DanceFormation.seated;
        final int n = dancers ?? (sits ? 8 : 10);
        return <_Place>[
          for (int i = 0; i < n; i++)
            () {
              // Counter-clockwise seen from above, the way garba turns:
              // dancers at the front move to the right.
              final double a =
                  2 * math.pi * i / n + math.pi / n - (sits ? 0 : step);
              final double y = c.dy + math.sin(a) * ry;
              return _Place(
                Offset(c.dx + math.cos(a) * rx, y),
                depth(y),
                sits
                    ? (math.cos(a) >= 0 ? -1 : 1)
                    : (math.sin(a) >= 0 ? 1 : -1),
                i,
              );
            }(),
        ];
    }
  }

  void _dancer(Canvas canvas, _Place p, double h) {
    final bool woman = switch (info.dancedBy) {
      DancedBy.women => true,
      DancedBy.men => false,
      _ => p.index.isEven,
    };
    final bool seated = info.formation == DanceFormation.seated;
    final double beat = math.sin(2 * math.pi * (t * 22 + p.index * 0.5));
    paintDancer(
      canvas,
      foot: p.at,
      height: h,
      woman: woman,
      colour: _cloth[p.index % _cloth.length],
      accent: _cloth[(p.index + 2) % _cloth.length],
      facing: p.facing,
      beat: beat,
      hands: info.hands,
      seated: seated,
    );
  }

  static const List<Color> _cloth = <Color>[
    MotifColors.kumkum,
    MotifColors.peacock,
    MotifColors.marigold,
    Color(0xFF9C1F4B),
    MotifColors.haldi,
    Color(0xFF2E4E8F),
  ];

  @override
  bool shouldRepaint(DanceScenePainter old) =>
      old.t != t || old.info != info || old.dancers != dancers;
}

/// The garbo: an earthen pot with holes that let its lamp shine out.
/// [c] is where it stands, [r] its radius.
void paintGarbo(Canvas canvas, Offset c, double r, {double glow = 1}) {
  final Offset body = c - Offset(0, r * 0.95);
  canvas.drawCircle(
    body,
    r * 2.3,
    Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          MotifColors.haldi.withValues(alpha: 0.5 * glow.clamp(0, 1)),
          MotifColors.haldi.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: body, radius: r * 2.3)),
  );
  final Path pot = Path()
    ..moveTo(c.dx - r * 0.45, c.dy)
    ..cubicTo(
      c.dx - r * 1.35,
      c.dy - r * 0.35,
      c.dx - r * 1.1,
      c.dy - r * 1.6,
      c.dx - r * 0.42,
      c.dy - r * 1.75,
    )
    ..lineTo(c.dx + r * 0.42, c.dy - r * 1.75)
    ..cubicTo(
      c.dx + r * 1.1,
      c.dy - r * 1.6,
      c.dx + r * 1.35,
      c.dy - r * 0.35,
      c.dx + r * 0.45,
      c.dy,
    )
    ..close();
  canvas.drawPath(
    pot,
    Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFFD9894F), MotifColors.mud, Color(0xFF7E3F22)],
      ).createShader(Rect.fromCircle(center: body, radius: r * 1.1)),
  );
  // White bands, as potters and families paint them.
  final Paint band = Paint()
    ..color = MotifColors.lippanWhite
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(0.8, r * 0.06);
  canvas.save();
  canvas.clipPath(pot);
  for (final double y in const <double>[0.42, 1.42]) {
    canvas.drawLine(
      Offset(c.dx - r * 1.3, c.dy - r * y),
      Offset(c.dx + r * 1.3, c.dy - r * y),
      band,
    );
  }
  canvas.restore();
  final Paint hole = Paint()
    ..color = Color.lerp(
      MotifColors.marigold,
      const Color(0xFFFFF3B8),
      glow.clamp(0, 1),
    )!;
  for (int row = 0; row < 3; row++) {
    final int n = row == 1 ? 5 : 4;
    for (int i = 0; i < n; i++) {
      final double u = (i - (n - 1) / 2) / n;
      canvas.drawCircle(
        Offset(c.dx + u * r * 1.85, c.dy - r * (0.66 + row * 0.27)),
        math.max(0.8, r * 0.085),
        hole,
      );
    }
  }
  // Rim and flame.
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy - r * 1.8),
        width: r * 1.1,
        height: r * 0.2,
      ),
      Radius.circular(r * 0.1),
    ),
    Paint()..color = const Color(0xFF8E4A28),
  );
  paintFlame(canvas, Offset(c.dx, c.dy - r * 1.88), r * 0.62);
}

/// A lamp flame standing on [base].
void paintFlame(Canvas canvas, Offset base, double h) {
  Path drop(double s) => Path()
    ..moveTo(base.dx, base.dy - h * s)
    ..cubicTo(
      base.dx + h * 0.42 * s,
      base.dy - h * 0.42 * s,
      base.dx + h * 0.24 * s,
      base.dy,
      base.dx,
      base.dy,
    )
    ..cubicTo(
      base.dx - h * 0.24 * s,
      base.dy,
      base.dx - h * 0.42 * s,
      base.dy - h * 0.42 * s,
      base.dx,
      base.dy - h * s,
    );
  canvas
    ..drawPath(drop(1), Paint()..color = MotifColors.marigold)
    ..drawPath(drop(0.58), Paint()..color = const Color(0xFFFFF0A8));
}

/// One dancer standing on [foot]. A woman wears chaniya, choli and odhni; a
/// man kediyu, choyani, a waist cloth (bhet) and a turban.
void paintDancer(
  Canvas canvas, {
  required Offset foot,
  required double height,
  required bool woman,
  required Color colour,
  required Color accent,
  required double facing,
  required double beat,
  DanceHands? hands,
  bool seated = false,
}) {
  const Color skin = Color(0xFF94623F);
  final double h = height;
  final double bounce = beat.abs();

  canvas.drawOval(
    Rect.fromCenter(
      center: foot + Offset(0, h * 0.01),
      width: h * (seated ? 0.62 : 0.46),
      height: h * 0.09,
    ),
    Paint()..color = Colors.black.withValues(alpha: 0.22),
  );

  canvas.save();
  canvas.translate(foot.dx, foot.dy - (seated ? 0 : bounce * h * 0.02));
  canvas.scale(facing < 0 ? -1 : 1, 1);

  // Where the hips are; sitting lowers the whole upper body.
  final double hip = seated ? -h * 0.14 : -h * 0.46;

  if (seated) {
    // Folded legs.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -h * 0.07),
        width: h * 0.56,
        height: h * 0.17,
      ),
      Paint()..color = woman ? colour : MotifColors.lippanWhite,
    );
  } else if (woman) {
    final double flare = h * (0.25 + 0.05 * bounce);
    final double swing = beat * h * 0.035;
    final double hem = -h * 0.045;
    final Path chaniya = Path()
      ..moveTo(-h * 0.075, hip - h * 0.06)
      ..lineTo(h * 0.075, hip - h * 0.06)
      ..cubicTo(
        h * 0.13,
        hip + h * 0.12,
        flare + swing,
        hem - h * 0.14,
        flare + swing,
        hem,
      )
      ..quadraticBezierTo(swing, hem + h * 0.055, -flare + swing, hem)
      ..cubicTo(
        -flare + swing,
        hem - h * 0.14,
        -h * 0.13,
        hip + h * 0.12,
        -h * 0.075,
        hip - h * 0.06,
      )
      ..close();
    // Feet show just below the hem.
    final Paint foots = Paint()..color = skin;
    canvas
      ..drawCircle(Offset(-h * 0.07 + swing, -h * 0.012), h * 0.022, foots)
      ..drawCircle(Offset(h * 0.07 + swing, -h * 0.012), h * 0.022, foots)
      ..drawPath(chaniya, Paint()..color = colour);
    canvas.save();
    canvas.clipPath(chaniya);
    final Path border = Path()
      ..moveTo(-flare + swing - 2, hem - h * 0.055)
      ..quadraticBezierTo(
        swing,
        hem + h * 0.0,
        flare + swing + 2,
        hem - h * 0.055,
      );
    canvas.drawPath(
      border,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.05,
    );
    // Pleats.
    for (final double u in const <double>[-0.55, -0.2, 0.2, 0.55]) {
      canvas.drawLine(
        Offset(u * h * 0.12, hip),
        Offset(u * flare * 1.5 + swing, hem),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.12)
          ..strokeWidth = math.max(0.6, h * 0.008),
      );
    }
    canvas.restore();
    for (int i = -2; i <= 2; i++) {
      final Offset m = Offset(
        i * flare * 0.36 + swing,
        hem - h * (0.12 - 0.012 * (i * i)),
      );
      h > 70
          ? AbhlaPainter.paintMirror(canvas, m, h * 0.016, ring: accent)
          : canvas.drawCircle(
              m,
              math.max(0.7, h * 0.015),
              Paint()..color = MotifColors.mirrorLight,
            );
    }
  } else {
    // Choyani: loose above the knee, tight on the calf.
    final Paint cloth = Paint()..color = MotifColors.lippanWhite;
    for (final double side in const <double>[-1, 1]) {
      final double lift = math.max(0, side * beat) * h * 0.07;
      final double x = side * h * 0.085;
      canvas.drawPath(
        Path()
          ..moveTo(side * h * 0.005, hip)
          ..lineTo(side * h * 0.1, hip)
          ..lineTo(x + side * h * 0.045, -h * 0.22 - lift)
          ..lineTo(x + side * h * 0.018, -h * 0.03 - lift)
          ..lineTo(x - side * h * 0.022, -h * 0.03 - lift)
          ..lineTo(x - side * h * 0.045, -h * 0.22 - lift)
          ..close(),
        cloth,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + h * 0.015, -h * 0.018 - lift),
          width: h * 0.075,
          height: h * 0.034,
        ),
        Paint()..color = skin,
      );
    }
  }

  // Sitting dancers bend forward and pull back, like rowing.
  final double lean = seated ? beat * 0.3 + 0.12 : beat * 0.05;
  canvas.translate(0, hip);
  canvas.rotate(lean);

  final double shoulder = -h * 0.27;
  if (woman) {
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(-h * 0.075, shoulder, h * 0.075, -h * 0.05),
        topLeft: Radius.circular(h * 0.05),
        topRight: Radius.circular(h * 0.05),
      ),
      Paint()..color = accent,
    );
  } else {
    // Kediyu: fitted above, a full pleated frill from the chest down.
    final double frill = h * (0.165 + 0.02 * bounce);
    final Path kediyu = Path()
      ..moveTo(-h * 0.08, shoulder)
      ..lineTo(h * 0.08, shoulder)
      ..lineTo(h * 0.075, -h * 0.13)
      ..quadraticBezierTo(h * 0.11, -h * 0.02, frill, h * 0.05)
      ..quadraticBezierTo(0, h * 0.085, -frill, h * 0.05)
      ..quadraticBezierTo(-h * 0.11, -h * 0.02, -h * 0.075, -h * 0.13)
      ..close();
    canvas.drawPath(kediyu, Paint()..color = MotifColors.lippanWhite);
    final Paint stitch = Paint()
      ..color = colour
      ..strokeWidth = math.max(0.8, h * 0.014)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(-frill * 0.92, h * 0.035),
      Offset(frill * 0.92, h * 0.035),
      stitch,
    );
    // Bhet around the waist.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-h * 0.085, -h * 0.125, h * 0.085, -h * 0.08),
        Radius.circular(h * 0.01),
      ),
      Paint()..color = colour,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-h * 0.06, -h * 0.09)
        ..lineTo(-h * 0.02, -h * 0.09)
        ..lineTo(-h * 0.045, h * 0.1)
        ..lineTo(-h * 0.095, h * 0.09)
        ..close(),
      Paint()..color = colour,
    );
  }

  // Arms, and what they hold.
  final Paint sleeve = Paint()
    ..color = woman ? accent : MotifColors.lippanWhite
    ..strokeWidth = h * 0.05
    ..strokeCap = StrokeCap.round;
  final Paint arm = Paint()
    ..color = skin
    ..strokeWidth = h * 0.034
    ..strokeCap = StrokeCap.round;
  final bool together = beat > 0;
  final (Offset left, Offset right) = switch (hands) {
    DanceHands.claps || null =>
      together
          ? (
              Offset(h * 0.13, shoulder - h * 0.02),
              Offset(h * 0.16, shoulder - h * 0.02),
            )
          : (
              Offset(-h * 0.2, shoulder - h * 0.1),
              Offset(h * 0.25, shoulder + h * 0.02),
            ),
    DanceHands.sticks || DanceHands.swords =>
      together
          ? (
              Offset(-h * 0.14, shoulder - h * 0.16),
              Offset(h * 0.2, shoulder - h * 0.14),
            )
          : (
              Offset(-h * 0.2, shoulder + h * 0.08),
              Offset(h * 0.22, shoulder - h * 0.02),
            ),
    DanceHands.cymbals => (
      Offset(h * (together ? 0.12 : 0.05), shoulder + h * 0.07),
      Offset(h * (together ? 0.16 : 0.24), shoulder + h * 0.06),
    ),
    DanceHands.poles => (
      Offset(h * 0.14, shoulder + h * 0.12),
      Offset(h * 0.17, shoulder + h * 0.02),
    ),
    // One hand steadies the pot on the head.
    DanceHands.pots => (
      Offset(-h * 0.24, shoulder + h * 0.05 * beat),
      Offset(h * 0.1, shoulder - h * 0.19),
    ),
    DanceHands.scarves => (
      Offset(-h * 0.2, shoulder - h * (0.1 + 0.05 * beat)),
      Offset(h * 0.2, shoulder - h * (0.1 - 0.05 * beat)),
    ),
    DanceHands.empty || DanceHands.props => (
      Offset(-h * 0.22, shoulder + h * 0.05 * beat),
      Offset(h * 0.22, shoulder - h * 0.05 * beat),
    ),
  };
  void drawArm(double side, Offset hand) {
    final Offset s = Offset(side * h * 0.068, shoulder + h * 0.025);
    final Offset elbow = Offset.lerp(s, hand, 0.5)! + Offset(0, h * 0.035);
    canvas
      ..drawLine(s, elbow, arm)
      ..drawLine(elbow, hand, arm)
      ..drawLine(s, Offset.lerp(s, elbow, 0.55)!, sleeve);
  }

  drawArm(-1, left);
  drawArm(1, right);
  switch (hands) {
    case DanceHands.sticks:
      final Paint stick = Paint()
        ..color = MotifColors.haldi
        ..strokeWidth = math.max(1.1, h * 0.02)
        ..strokeCap = StrokeCap.round;
      final double tilt = together ? 0.9 : 0.35;
      for (final (Offset p, double s) in <(Offset, double)>[
        (left, -1.0),
        (right, 1.0),
      ]) {
        final Offset d = Offset(math.cos(tilt) * s, -math.sin(tilt)) * h * 0.2;
        canvas.drawLine(p - d * 0.2, p + d, stick);
      }
    case DanceHands.swords:
      canvas.drawPath(
        Path()
          ..moveTo(right.dx, right.dy)
          ..quadraticBezierTo(
            right.dx + h * 0.16,
            right.dy - h * 0.1,
            right.dx + h * 0.17,
            right.dy - h * 0.27,
          ),
        Paint()
          ..color = MotifColors.mirror
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, h * 0.02)
          ..strokeCap = StrokeCap.round,
      );
      AbhlaPainter.paintMirror(canvas, left, h * 0.055, ring: colour);
    case DanceHands.cymbals:
      for (final Offset p in <Offset>[left, right]) {
        canvas.drawOval(
          Rect.fromCenter(center: p, width: h * 0.04, height: h * 0.085),
          Paint()..color = MotifColors.gold,
        );
      }
    case DanceHands.poles:
      // The tippani: a tall rod with a block that beats the floor.
      final double floor = -hip - (together ? 0 : h * 0.05);
      final Offset foot = Offset(h * 0.2, floor);
      canvas.drawLine(
        foot,
        Offset(h * 0.12, shoulder - h * 0.28),
        Paint()
          ..color = const Color(0xFF6E4526)
          ..strokeWidth = math.max(1.2, h * 0.022)
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: foot - Offset(0, h * 0.02),
          width: h * 0.11,
          height: h * 0.045,
        ),
        Paint()..color = const Color(0xFF4F3019),
      );
    case DanceHands.scarves:
      for (final Offset p in <Offset>[left, right]) {
        final double sway = beat * h * 0.05;
        canvas.drawPath(
          Path()
            ..moveTo(p.dx, p.dy)
            ..quadraticBezierTo(
              p.dx + h * 0.06 + sway,
              p.dy + h * 0.03,
              p.dx + h * 0.05 + sway,
              p.dy + h * 0.14,
            )
            ..lineTo(p.dx - h * 0.05 + sway, p.dy + h * 0.12)
            ..close(),
          Paint()..color = MotifColors.haldi,
        );
      }
    case DanceHands.pots:
    case DanceHands.claps || DanceHands.empty || DanceHands.props || null:
      break;
  }

  // Head.
  final Offset head = Offset(h * 0.008, shoulder - h * 0.105);
  final double r = h * 0.062;
  canvas.drawLine(
    Offset(0, shoulder + h * 0.01),
    head,
    Paint()
      ..color = skin
      ..strokeWidth = h * 0.045,
  );
  if (woman) {
    const Color hair = Color(0xFF2A1A15);
    canvas
      ..drawCircle(
        head + Offset(-r * 0.85, r * 0.25),
        r * 0.5,
        Paint()..color = hair,
      )
      ..drawCircle(
        head + Offset(-r * 0.12, -r * 0.14),
        r * 1.08,
        Paint()..color = hair,
      )
      ..drawCircle(
        head + Offset(r * 0.2, r * 0.12),
        r * 0.88,
        Paint()..color = skin,
      );
    // Odhni: over the head, down the back and across to the waist.
    canvas.drawPath(
      Path()
        ..moveTo(head.dx + r * 0.35, head.dy - r * 1.12)
        ..cubicTo(
          head.dx - r * 1.9,
          head.dy - r * 1.3,
          -h * 0.16,
          shoulder + h * 0.02,
          -h * (0.15 + 0.03 * bounce),
          h * 0.08,
        )
        ..lineTo(-h * 0.05, h * 0.03)
        ..cubicTo(
          -h * 0.09,
          shoulder + h * 0.08,
          head.dx - r * 1.2,
          head.dy - r * 0.1,
          head.dx + r * 0.35,
          head.dy - r * 0.8,
        )
        ..close(),
      Paint()
        ..color = Color.lerp(
          colour,
          Colors.white,
          0.18,
        )!.withValues(alpha: 0.94),
    );
  } else {
    canvas.drawCircle(head, r * 0.95, Paint()..color = skin);
    // Paghdi: a wound turban.
    final Paint wrap = Paint()..color = colour;
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: head + Offset(0, -r * 0.72),
          width: r * 2.7,
          height: r * 1.15,
        ),
        wrap,
      )
      ..drawOval(
        Rect.fromCenter(
          center: head + Offset(-r * 0.2, -r * 1.12),
          width: r * 1.7,
          height: r * 0.95,
        ),
        wrap,
      );
    final Paint fold = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, r * 0.16);
    canvas.drawArc(
      Rect.fromCenter(
        center: head + Offset(0, -r * 0.55),
        width: r * 2.4,
        height: r * 1.1,
      ),
      math.pi * 1.1,
      math.pi * 0.75,
      false,
      fold,
    );
  }
  if (hands == DanceHands.pots) {
    final Offset pot = head - Offset(0, r * 2);
    canvas
      ..drawOval(
        Rect.fromCenter(center: pot, width: r * 2.3, height: r * 1.8),
        Paint()..color = MotifColors.mud,
      )
      ..drawRect(
        Rect.fromCenter(
          center: pot - Offset(0, r * 0.95),
          width: r * 1.2,
          height: r * 0.3,
        ),
        Paint()..color = const Color(0xFF7E3F22),
      );
  }
  canvas.restore();
}
