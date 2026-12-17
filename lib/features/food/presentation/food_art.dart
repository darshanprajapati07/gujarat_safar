import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../models/food_info.dart';

/// A drawing of one dish, made only from what the team recorded about it:
/// its shape, colour, taste and how it is cooked. Used where there is no
/// photo, so every dish looks like itself, not like a stock picture.
class GSDishScene extends StatefulWidget {
  const GSDishScene({super.key, required this.info, this.animate = false});

  final FoodInfo info;

  /// Lets the steam rise. Off in lists, so scrolling stays smooth.
  final bool animate;

  @override
  State<GSDishScene> createState() => _GSDishSceneState();
}

class _GSDishSceneState extends State<GSDishScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
    value: 0.3,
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
  void didUpdateWidget(GSDishScene old) {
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
            painter: DishScenePainter(info: widget.info, t: _c.value),
          ),
        ),
      ),
    ),
  );
}

/// The cloth a dish stands on: one colour for each part of the meal.
(Color, Color) clothColors(FoodType? type) => switch (type) {
  FoodType.farsan => const (Color(0xFF8B1E2D), Color(0xFF5E1220)),
  FoodType.bread => const (Color(0xFF2F5D50), Color(0xFF1B3B34)),
  FoodType.shaak => const (Color(0xFF24527A), Color(0xFF152F4A)),
  FoodType.dalRice => const (Color(0xFFA6462A), Color(0xFF6E2A1B)),
  FoodType.mithai => const (Color(0xFF7A2457), Color(0xFF4A1338)),
  FoodType.side => const (Color(0xFF1F6F6B), Color(0xFF114341)),
  null => const (Color(0xFF6B4A36), Color(0xFF402A1E)),
};

/// Base, shade and light of a food's colour.
(Color, Color, Color) foodColors(FoodColour? c) => switch (c) {
  FoodColour.yellow => const (
    Color(0xFFF2C53D),
    Color(0xFFC88F1B),
    Color(0xFFFFE48A),
  ),
  FoodColour.golden => const (
    Color(0xFFD9963A),
    Color(0xFF9C5F1C),
    Color(0xFFF4C479),
  ),
  FoodColour.brown => const (
    Color(0xFFA4673A),
    Color(0xFF6B3D1E),
    Color(0xFFCF9765),
  ),
  FoodColour.dark => const (
    Color(0xFF7C6A58),
    Color(0xFF4A3D32),
    Color(0xFFA99683),
  ),
  FoodColour.green => const (
    Color(0xFF7BA23F),
    Color(0xFF4A6B22),
    Color(0xFFB5D07A),
  ),
  FoodColour.red => const (
    Color(0xFFC9402A),
    Color(0xFF8A2418),
    Color(0xFFEE8662),
  ),
  FoodColour.white => const (
    Color(0xFFF7EEDC),
    Color(0xFFCDB996),
    Color(0xFFFFFDF6),
  ),
  FoodColour.orange => const (
    Color(0xFFEF8E27),
    Color(0xFFB65E12),
    Color(0xFFFFC374),
  ),
  FoodColour.pink => const (
    Color(0xFFD98695),
    Color(0xFF9E4A5C),
    Color(0xFFF6BFC8),
  ),
  null => const (Color(0xFFD9963A), Color(0xFF9C5F1C), Color(0xFFF4C479)),
};

bool _inBowl(FoodLook? l) => switch (l) {
  FoodLook.curry ||
  FoodLook.mash ||
  FoodLook.grains ||
  FoodLook.crumble ||
  FoodLook.strands ||
  FoodLook.pudding => true,
  _ => false,
};

/// Jars, glasses and pots stand up instead of lying on a plate.
bool _stands(FoodLook? l) =>
    l == FoodLook.jar || l == FoodLook.glass || l == FoodLook.matlu;

class DishScenePainter extends CustomPainter {
  const DishScenePainter({required this.info, required this.t});

  final FoodInfo info;

  /// 0..1 through one rise of steam.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _cloth(canvas, size);
    final double r = math.min(size.width * 0.4, size.height * 0.39);
    final Offset c = Offset(
      size.width / 2,
      size.height * (_stands(info.look) ? 0.53 : 0.5),
    );
    _props(canvas, size, c, r);
    paintServedDish(canvas, c, r, info);
    final bool hot =
        info.method != null &&
        info.method != FoodMethod.raw &&
        info.method != FoodMethod.sunned &&
        info.type != FoodType.mithai;
    if (hot) paintSteam(canvas, c - Offset(0, r * 0.25), r, t);
    canvas.restore();
  }

  void _cloth(Canvas canvas, Size size) {
    final (Color a, Color b) = clothColors(info.type);
    final Rect box = Offset.zero & size;
    canvas.drawRect(
      box,
      Paint()
        ..shader = RadialGradient(
          radius: 0.9,
          colors: <Color>[a, b],
        ).createShader(box),
    );
    // Bandhani dots, tied in fours.
    final Paint dot = Paint()..color = Colors.white.withValues(alpha: 0.13);
    final double step = math.max(20, size.shortestSide / 8);
    int row = 0;
    for (double y = step / 2; y < size.height; y += step, row++) {
      for (double x = row.isEven ? step / 2 : step; x < size.width; x += step) {
        for (final Offset o in const <Offset>[
          Offset(-1, 0),
          Offset(1, 0),
          Offset(0, -1),
          Offset(0, 1),
        ]) {
          canvas.drawCircle(Offset(x, y) + o * step * 0.11, step * 0.05, dot);
        }
      }
    }
  }

  /// What gives the dish its taste lies beside the plate: chillies for hot,
  /// lemon for sour, jaggery and cardamom for sweet, salt for salty.
  void _props(Canvas canvas, Size size, Offset c, double r) {
    final double dx = (size.width / 2 - r * 0.2).clamp(r * 0.9, r * 1.55);
    final List<Offset> spots = <Offset>[
      c + Offset(-dx, r * 0.86),
      c + Offset(dx, -r * 0.82),
      c + Offset(dx, r * 0.86),
      c + Offset(-dx, -r * 0.82),
    ];
    final double s = r * 0.24;
    int i = 0;
    for (final FoodTaste taste in info.tastes.take(4)) {
      final Offset at = spots[i++];
      switch (taste) {
        case FoodTaste.hot:
          paintChilli(canvas, at, s, -0.5, red: true);
          paintChilli(canvas, at + Offset(s * 0.2, s * 0.6), s, 0.2);
        case FoodTaste.sour:
          paintLemon(canvas, at, s * 0.8);
        case FoodTaste.sweet:
          _jaggery(canvas, at, s);
        case FoodTaste.salty:
          _salt(canvas, at, s);
      }
    }
  }

  static void _jaggery(Canvas canvas, Offset at, double s) {
    for (final (Offset o, double k) in const <(Offset, double)>[
      (Offset(-0.35, 0.1), 0.6),
      (Offset(0.35, 0.25), 0.5),
      (Offset(0.05, -0.35), 0.45),
    ]) {
      final Rect b = Rect.fromCenter(
        center: at + o * s,
        width: s * k * 1.5,
        height: s * k * 1.2,
      );
      final RRect box = RRect.fromRectAndRadius(b, Radius.circular(s * 0.14));
      canvas.drawRRect(
        box.shift(Offset(0, s * 0.08)),
        Paint()..color = Colors.black26,
      );
      canvas.drawRRect(
        box,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFFD08A3E), Color(0xFF8F4F1B)],
          ).createShader(b),
      );
    }
  }

  static void _salt(Canvas canvas, Offset at, double s) {
    paintKatori(canvas, at, s * 0.8);
    canvas.drawCircle(at, s * 0.55, Paint()..color = const Color(0xFFF8F6F0));
    final math.Random rnd = math.Random(3);
    for (int i = 0; i < 14; i++) {
      final double a = rnd.nextDouble() * math.pi * 2;
      canvas.drawCircle(
        at + Offset.fromDirection(a, rnd.nextDouble() * s * 0.5),
        s * 0.05,
        Paint()..color = const Color(0xFFD9D4C6),
      );
    }
  }

  @override
  bool shouldRepaint(DishScenePainter old) => old.t != t || old.info != info;
}

void _shadow(Canvas canvas, Offset c, double r) => canvas.drawOval(
  Rect.fromCenter(
    center: c + Offset(r * 0.05, r * 0.11),
    width: r * 2.08,
    height: r * 2.08,
  ),
  Paint()..color = Colors.black.withValues(alpha: 0.28),
);

/// A beaten brass thali seen from above.
void paintThali(Canvas canvas, Offset c, double r) {
  _shadow(canvas, c, r);
  final Rect b = Rect.fromCircle(center: c, radius: r);
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = const SweepGradient(
        colors: <Color>[
          Color(0xFFF6DC8C),
          Color(0xFFB9862F),
          Color(0xFFF0CE74),
          Color(0xFFA87425),
          Color(0xFFE9C263),
          Color(0xFFB9862F),
          Color(0xFFF6DC8C),
        ],
      ).createShader(b),
  );
  canvas.drawCircle(
    c,
    r * 0.9,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.4),
        radius: 1.1,
        colors: <Color>[
          Color(0xFFF9E6A8),
          Color(0xFFD9AE54),
          Color(0xFFB98A36),
        ],
      ).createShader(b),
  );
  final Paint line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(0.6, r * 0.012)
    ..color = const Color(0xFF8A5E1C).withValues(alpha: 0.7);
  canvas.drawCircle(c, r * 0.9, line);
  canvas.drawCircle(c, r * 0.99, line);
  // The coppersmith's beaten marks round the rim.
  final Paint mark = Paint()
    ..color = const Color(0xFF8A5E1C).withValues(alpha: 0.5);
  for (int i = 0; i < 36; i++) {
    canvas.drawCircle(
      c + Offset.fromDirection(i * math.pi / 18, r * 0.945),
      r * 0.014,
      mark,
    );
  }
}

/// A small brass bowl, empty.
void paintKatori(Canvas canvas, Offset c, double r) {
  canvas.drawCircle(
    c + Offset(r * 0.06, r * 0.12),
    r * 1.03,
    Paint()..color = Colors.black.withValues(alpha: 0.25),
  );
  final Rect b = Rect.fromCircle(center: c, radius: r);
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = const SweepGradient(
        colors: <Color>[
          Color(0xFFFBE7A6),
          Color(0xFFB07C2A),
          Color(0xFFF0CE74),
          Color(0xFFA87425),
          Color(0xFFFBE7A6),
        ],
      ).createShader(b),
  );
  canvas.drawCircle(c, r * 0.86, Paint()..color = const Color(0xFF7A5218));
}

/// Wisps rising and thinning out. [t] 0..1 loops.
void paintSteam(Canvas canvas, Offset base, double r, double t) {
  for (int i = 0; i < 3; i++) {
    final double p = (t + i / 3) % 1;
    final double x = base.dx + (i - 1) * r * 0.38;
    final double y = base.dy - p * r * 0.75;
    final double h = r * 0.5;
    final double sway = math.sin((p + i * 0.3) * math.pi * 2) * r * 0.09;
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..cubicTo(
          x + r * 0.14 + sway,
          y - h * 0.33,
          x - r * 0.14 + sway,
          y - h * 0.66,
          x + sway,
          y - h,
        ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.42 * math.sin(p * math.pi))
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.055
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.025),
    );
  }
}

void paintChilli(
  Canvas canvas,
  Offset at,
  double s,
  double turn, {
  bool red = false,
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(turn);
  final Path body = Path()
    ..moveTo(-s * 0.85, -s * 0.14)
    ..quadraticBezierTo(0, -s * 0.42, s * 0.95, s * 0.22)
    ..quadraticBezierTo(0, s * 0.14, -s * 0.85, s * 0.16)
    ..close();
  canvas.drawPath(
    body.shift(Offset(0, s * 0.1)),
    Paint()..color = Colors.black26,
  );
  canvas.drawPath(
    body,
    Paint()..color = red ? const Color(0xFFCB2D1F) : const Color(0xFF4F8A2B),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-s * 0.6, -s * 0.1)
      ..quadraticBezierTo(0, -s * 0.24, s * 0.5, s * 0.02),
    Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.06
      ..strokeCap = StrokeCap.round,
  );
  canvas.drawLine(
    Offset(-s * 0.85, 0),
    Offset(-s * 1.15, -s * 0.18),
    Paint()
      ..color = const Color(0xFF5E7F2E)
      ..strokeWidth = s * 0.1
      ..strokeCap = StrokeCap.round,
  );
  canvas.restore();
}

void paintLemon(Canvas canvas, Offset at, double r) {
  canvas.drawCircle(
    at + Offset(0, r * 0.12),
    r,
    Paint()..color = Colors.black26,
  );
  canvas.drawCircle(at, r, Paint()..color = const Color(0xFFE7B91F));
  canvas.drawCircle(at, r * 0.86, Paint()..color = const Color(0xFFFFF6CF));
  final Paint seg = Paint()..color = const Color(0xFFF4DA63);
  for (int i = 0; i < 8; i++) {
    final double a = i * math.pi / 4;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx, at.dy)
        ..lineTo(
          at.dx + math.cos(a - 0.3) * r * 0.74,
          at.dy + math.sin(a - 0.3) * r * 0.74,
        )
        ..quadraticBezierTo(
          at.dx + math.cos(a) * r * 0.86,
          at.dy + math.sin(a) * r * 0.86,
          at.dx + math.cos(a + 0.3) * r * 0.74,
          at.dy + math.sin(a + 0.3) * r * 0.74,
        )
        ..close(),
      seg,
    );
  }
}

/// The dish on the plate, in the bowl or in the pot it belongs in.
void paintServedDish(Canvas canvas, Offset c, double r, FoodInfo info) {
  if (_stands(info.look)) {
    _shadow(canvas, c + Offset(0, r * 0.02), r * 0.95);
    canvas.drawCircle(
      c,
      r * 0.95,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );
    paintFood(canvas, c, r, info);
    return;
  }
  paintThali(canvas, c, r);
  if (_inBowl(info.look)) {
    paintBowlOf(canvas, c, r * 0.7, info);
  } else {
    if (info.look != FoodLook.leafWrap) _leafMat(canvas, c, r * 0.8);
    paintFood(canvas, c, r * 0.78, info);
  }
}

/// A round of leaf under dry food, as at a feast.
void _leafMat(Canvas canvas, Offset c, double r) {
  canvas.drawCircle(c, r, Paint()..color = const Color(0xFF3F7238));
  final Paint vein = Paint()
    ..color = const Color(0xFF6A9A58).withValues(alpha: 0.75)
    ..strokeWidth = math.max(0.7, r * 0.018);
  for (int i = 0; i < 12; i++) {
    canvas.drawLine(
      c,
      c + Offset.fromDirection(i * math.pi / 6, r * 0.97),
      vein,
    );
  }
}

/// [info]'s dish in a brass bowl of radius [r].
void paintBowlOf(Canvas canvas, Offset c, double r, FoodInfo info) {
  paintKatori(canvas, c, r);
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: c, radius: r * 0.86)),
  );
  paintFood(canvas, c, r * 0.86, info);
  canvas.restore();
}

/// One helping: in its bowl, on a leaf, or (bread, jars, pots) as it is.
void paintPortion(Canvas canvas, Offset c, double r, FoodInfo info) {
  if (_inBowl(info.look)) {
    paintBowlOf(canvas, c, r, info);
  } else if (_stands(info.look) || info.type == FoodType.bread) {
    paintFood(canvas, c, r, info);
  } else {
    if (info.look != FoodLook.leafWrap) _leafMat(canvas, c, r);
    paintFood(canvas, c, r * 0.98, info);
  }
}

/// Only the food, filling a circle of radius [r].
void paintFood(Canvas canvas, Offset c, double r, FoodInfo info) => _Food(
  canvas,
  c,
  r,
  info.colour,
  sweet: info.tastes.contains(FoodTaste.sweet),
).draw(info.look);

class _Food {
  _Food(this.canvas, this.c, this.r, FoodColour? colour, {this.sweet = false})
    : col = foodColors(colour),
      rnd = math.Random(7);

  final Canvas canvas;
  final Offset c;
  final double r;
  final (Color, Color, Color) col;
  final math.Random rnd;

  /// Nuts go on sweets, sesame on the rest.
  final bool sweet;

  Color get base => col.$1;
  Color get dark => col.$2;
  Color get light => col.$3;

  Offset at(double x, double y) => c + Offset(x * r, y * r);

  Paint fill(Color v) => Paint()..color = v;

  Paint pen(Color v, double w) => Paint()
    ..color = v
    ..style = PaintingStyle.stroke
    ..strokeWidth = w * r
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint glow(Rect b) => Paint()
    ..shader = RadialGradient(
      center: const Alignment(-0.35, -0.45),
      radius: 0.95,
      colors: <Color>[light, base, dark],
      stops: const <double>[0, 0.55, 1],
    ).createShader(b);

  /// A point picked evenly inside a circle of radius [k].
  Offset inside(double k) => Offset.fromDirection(
    rnd.nextDouble() * math.pi * 2,
    math.sqrt(rnd.nextDouble()) * k,
  );

  void ball(Offset o, double s) {
    final Rect b = Rect.fromCircle(center: o, radius: s * r);
    canvas.drawCircle(
      o + Offset(0, s * r * 0.16),
      s * r,
      fill(Colors.black.withValues(alpha: 0.22)),
    );
    canvas.drawCircle(o, s * r, glow(b));
  }

  void coriander(int n, double k, {Offset shift = Offset.zero}) {
    for (int i = 0; i < n; i++) {
      final Offset o = c + shift + inside(k) * r;
      final double s = r * 0.045;
      for (int j = 0; j < 3; j++) {
        canvas.drawCircle(
          o + Offset.fromDirection(j * 2.1 + i, s * 0.8),
          s * 0.75,
          fill(const Color(0xFF3E7D2B)),
        );
      }
    }
  }

  void seeds(int n, double k, Color colour, double s) {
    for (int i = 0; i < n; i++) {
      canvas.drawCircle(c + inside(k) * r, s * r, fill(colour));
    }
  }

  void draw(FoodLook? look) {
    switch (look) {
      case FoodLook.cubes:
        _cubes();
      case FoodLook.rolls:
        _rolls();
      case FoodLook.pinwheels:
        _pinwheels();
      case FoodLook.slab:
        _slab();
      case FoodLook.dumplings:
        _dumplings();
      case FoodLook.sticks:
        _sticks();
      case FoodLook.strands:
        _strands();
      case FoodLook.crumble:
        _crumble();
      case FoodLook.bun:
        _bun();
      case FoodLook.parcel:
        _parcels();
      case FoodLook.curry:
        _curry();
      case FoodLook.mash:
        _mash();
      case FoodLook.grains:
        _grains();
      case FoodLook.fudge:
        _fudge();
      case FoodLook.laddu:
        _laddu();
      case FoodLook.disc:
        _discs();
      case FoodLook.coil:
        _coils();
      case FoodLook.pudding:
        _pudding();
      case FoodLook.leafWrap:
        _leafWrap();
      case FoodLook.jar:
        _jar();
      case FoodLook.glass:
        _glass();
      case FoodLook.matlu:
        _matlu();
      case FoodLook.thinBread:
        _thinBread();
      case FoodLook.puffBread:
        _puffs();
      case FoodLook.crisp:
        _crisp();
      case FoodLook.flatbread || null:
        _flatbread();
    }
  }

  void _block(Offset o, double w, double h, double turn) {
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(turn);
    final Rect b = Rect.fromCenter(
      center: Offset.zero,
      width: w * r,
      height: h * r,
    );
    final RRect box = RRect.fromRectAndRadius(b, Radius.circular(r * 0.06));
    canvas.drawRRect(
      box.shift(Offset(r * 0.02, r * 0.1)),
      fill(Colors.black.withValues(alpha: 0.25)),
    );
    canvas.drawRRect(box.shift(Offset(0, r * 0.07)), fill(dark));
    canvas.drawRRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[light, base],
        ).createShader(b),
    );
    canvas.restore();
  }

  void _cubes() {
    for (final (double x, double y, double a)
        in const <(double, double, double)>[
          (-0.46, -0.36, 0.1),
          (0.02, -0.5, -0.06),
          (0.5, -0.32, 0.12),
          (-0.52, 0.16, -0.1),
          (0.48, 0.2, 0.05),
          (-0.22, 0.56, 0.16),
          (0.28, 0.6, -0.12),
          (-0.02, 0.02, 0.04),
        ]) {
      final Offset o = at(x, y);
      _block(o, 0.42, 0.42, a);
      // Sponge holes, then the tempering on top.
      for (int i = 0; i < 5; i++) {
        canvas.drawCircle(
          o + inside(0.15) * r,
          r * 0.013,
          fill(dark.withValues(alpha: 0.5)),
        );
      }
      for (int i = 0; i < 4; i++) {
        canvas.drawCircle(
          o + inside(0.16) * r,
          r * 0.02,
          fill(const Color(0xFF3A2417)),
        );
      }
      canvas.drawCircle(
        o + inside(0.1) * r,
        r * 0.035,
        fill(const Color(0xFF3E7D2B)),
      );
    }
    paintChilli(canvas, at(0.02, -0.2), r * 0.17, 0.5);
  }

  void _rolls() {
    for (final (double x, double y, double a)
        in const <(double, double, double)>[
          (-0.38, -0.42, 0.15),
          (0.3, -0.46, -0.1),
          (-0.5, -0.05, -0.08),
          (0.06, -0.06, 0.12),
          (0.56, 0.02, 0.05),
          (-0.3, 0.34, 0.1),
          (0.28, 0.36, -0.12),
          (0.0, 0.66, 0.02),
        ]) {
      canvas.save();
      final Offset o = at(x, y);
      canvas.translate(o.dx, o.dy);
      canvas.rotate(a);
      final Rect b = Rect.fromCenter(
        center: Offset.zero,
        width: r * 0.54,
        height: r * 0.25,
      );
      final RRect box = RRect.fromRectAndRadius(b, Radius.circular(r * 0.12));
      canvas.drawRRect(box.shift(Offset(0, r * 0.06)), fill(Colors.black26));
      canvas.drawRRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[light, base, dark],
          ).createShader(b),
      );
      // The rolled end.
      final Offset end = Offset(r * 0.2, 0);
      canvas.drawCircle(end, r * 0.115, fill(light));
      _spiral(end, r * 0.1, 2, pen(dark, 0.018));
      for (int i = 0; i < 5; i++) {
        canvas.drawCircle(
          Offset(
            (rnd.nextDouble() - 0.7) * r * 0.42,
            (rnd.nextDouble() - 0.5) * r * 0.14,
          ),
          r * 0.016,
          fill(i.isEven ? const Color(0xFF3A2417) : const Color(0xFFFFFBEF)),
        );
      }
      canvas.restore();
    }
    coriander(6, 0.75);
  }

  void _spiral(Offset o, double s, double turns, Paint p) {
    final Path path = Path()..moveTo(o.dx, o.dy);
    const int n = 40;
    for (int i = 1; i <= n; i++) {
      path.lineTo(
        o.dx + math.cos(i / n * turns * 2 * math.pi) * s * i / n,
        o.dy + math.sin(i / n * turns * 2 * math.pi) * s * i / n,
      );
    }
    canvas.drawPath(path, p);
  }

  void _pinwheels() {
    for (final (double x, double y) in const <(double, double)>[
      (-0.4, -0.42),
      (0.24, -0.52),
      (0.62, -0.04),
      (-0.58, 0.16),
      (0.02, 0.06),
      (0.4, 0.5),
      (-0.2, 0.6),
    ]) {
      final Offset o = at(x, y);
      canvas.drawCircle(
        o + Offset(0, r * 0.06),
        r * 0.27,
        fill(Colors.black26),
      );
      canvas.drawCircle(o, r * 0.27, fill(const Color(0xFF41682A)));
      canvas.drawCircle(o, r * 0.24, fill(const Color(0xFFE2B34A)));
      _spiral(o, r * 0.235, 3, pen(const Color(0xFF41682A), 0.045));
    }
    seeds(22, 0.8, const Color(0xFFFFF7E2), 0.018);
    seeds(12, 0.8, const Color(0xFF3A2417), 0.016);
  }

  void _slab() {
    final Rect b = Rect.fromCircle(center: c, radius: r * 0.82);
    const double cut = 0.75;
    final Path cake = Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(b, cut / 2 - 0.2, math.pi * 2 - cut, false)
      ..close();
    canvas.drawPath(cake.shift(Offset(0, r * 0.12)), fill(dark));
    canvas.drawPath(cake, glow(b));
    // The wedge, pulled out, showing the soft inside.
    final Offset out = Offset.fromDirection(-0.2, r * 0.16);
    final Path wedge = Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(b, -0.2 - cut / 2 + 0.06, cut - 0.12, false)
      ..close();
    canvas.drawPath(
      wedge.shift(out + Offset(0, r * 0.12)),
      fill(const Color(0xFFE9C98B)),
    );
    canvas.drawPath(wedge.shift(out), glow(b));
    seeds(54, 0.76, const Color(0xFFFFF3D6), 0.02);
    seeds(24, 0.76, const Color(0xFF3A2417), 0.017);
    canvas.drawArc(b, cut, math.pi * 1.35, false, pen(dark, 0.035));
  }

  void _dumplings() {
    for (final (double x, double y, double s)
        in const <(double, double, double)>[
          (-0.42, -0.44, 0.27),
          (0.18, -0.52, 0.28),
          (0.6, -0.1, 0.26),
          (-0.6, 0.12, 0.27),
          (0.42, 0.46, 0.28),
          (-0.22, 0.56, 0.27),
          (0.0, 0.0, 0.3),
        ]) {
      final Offset o = at(x, y);
      ball(o, s);
      // A rough crust.
      for (int i = 0; i < 9; i++) {
        canvas.drawCircle(
          o + inside(s * 0.85) * r,
          r * 0.022,
          fill((i.isEven ? dark : light).withValues(alpha: 0.75)),
        );
      }
      for (int i = 0; i < 2; i++) {
        canvas.drawCircle(
          o + inside(s * 0.7) * r,
          r * 0.026,
          fill(const Color(0xFF4F7F30)),
        );
      }
    }
  }

  void _sticks() {
    final List<(double, double, double)> all = <(double, double, double)>[
      for (int i = 0; i < 6; i++) (-0.55 + i * 0.22, 0.08, 1.35 + i * 0.05),
      for (int i = 0; i < 5; i++) (0.02, -0.5 + i * 0.24, 0.1 - i * 0.06),
    ];
    for (final (double x, double y, double a) in all) {
      canvas.save();
      final Offset o = at(x, y);
      canvas.translate(o.dx, o.dy);
      canvas.rotate(a);
      final double bend = (rnd.nextDouble() - 0.5) * r * 0.22;
      final Path p = Path()
        ..moveTo(-r * 0.72, 0)
        ..quadraticBezierTo(0, bend, r * 0.72, 0);
      canvas.drawPath(
        p.shift(Offset(0, r * 0.05)),
        pen(Colors.black.withValues(alpha: 0.22), 0.15),
      );
      canvas.drawPath(p, pen(dark, 0.155));
      canvas.drawPath(p, pen(base, 0.125));
      canvas.drawPath(p.shift(Offset(0, -r * 0.025)), pen(light, 0.035));
      for (int i = 0; i < 5; i++) {
        canvas.drawCircle(
          Offset((rnd.nextDouble() - 0.5) * r * 1.2, bend * 0.4),
          r * 0.016,
          fill(const Color(0xFF4A2E16)),
        );
      }
      canvas.restore();
    }
    paintChilli(canvas, at(0.42, 0.62), r * 0.24, -0.35);
  }

  void _strands() {
    canvas.drawCircle(c, r, fill(dark));
    for (int i = 0; i < 120; i++) {
      final Offset o = c + inside(0.86) * r;
      final double a = rnd.nextDouble() * math.pi;
      final Offset d = Offset.fromDirection(a, r * 0.32);
      final Offset n = Offset.fromDirection(
        a + math.pi / 2,
        (rnd.nextDouble() - 0.5) * r * 0.3,
      );
      canvas.drawPath(
        Path()
          ..moveTo(o.dx - d.dx, o.dy - d.dy)
          ..quadraticBezierTo(
            o.dx + n.dx,
            o.dy + n.dy,
            o.dx + d.dx,
            o.dy + d.dy,
          ),
        pen(<Color>[base, light, base, dark][i % 4], 0.032),
      );
    }
    seeds(10, 0.6, const Color(0xFF6F9A45), 0.03);
  }

  void _crumble() {
    canvas.drawCircle(c, r, fill(dark));
    for (int i = 0; i < 240; i++) {
      canvas.drawCircle(
        c + inside(0.95) * r,
        r * (0.03 + rnd.nextDouble() * 0.04),
        fill(<Color>[base, light, base, dark][i % 4]),
      );
    }
    // Nuts and raisins for sweets look right as pomegranate too.
    seeds(9, 0.7, const Color(0xFFB92F3E), 0.04);
    coriander(5, 0.65);
  }

  void _bun() {
    for (final (double x, double y) in const <(double, double)>[
      (-0.4, -0.12),
      (0.42, 0.14),
    ]) {
      final Offset o = at(x, y);
      final Rect b = Rect.fromCenter(
        center: o,
        width: r * 0.84,
        height: r * 0.84,
      );
      // Filling and sev, peeping out all round.
      canvas.drawCircle(
        o + Offset(0, r * 0.09),
        r * 0.46,
        fill(Colors.black26),
      );
      for (int i = 0; i < 46; i++) {
        final double a = i / 46 * math.pi * 2;
        canvas.drawCircle(
          o + Offset.fromDirection(a, r * (0.4 + rnd.nextDouble() * 0.06)),
          r * 0.045,
          fill(
            const <Color>[
              Color(0xFFE9B83C),
              Color(0xFFB4532A),
              Color(0xFFF1CC62),
              Color(0xFFB92F3E),
            ][i % 4],
          ),
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(b.deflate(r * 0.03), Radius.circular(r * 0.24)),
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.4),
            colors: <Color>[
              Color(0xFFF0B765),
              Color(0xFFC9782E),
              Color(0xFF8F4B18),
            ],
          ).createShader(b),
      );
      canvas.drawArc(
        b.deflate(r * 0.12),
        math.pi * 1.1,
        math.pi * 0.55,
        false,
        pen(Colors.white.withValues(alpha: 0.35), 0.04),
      );
    }
    for (final Offset o in <Offset>[at(-0.1, 0.62), at(0.12, 0.7)]) {
      canvas.drawCircle(o, r * 0.06, fill(const Color(0xFFB92F3E)));
    }
    coriander(3, 0.2, shift: Offset(0, -r * 0.6));
  }

  void _parcels() {
    for (final (double x, double y, double a)
        in const <(double, double, double)>[
          (-0.3, -0.44, -0.3),
          (0.42, -0.26, 0.5),
          (-0.46, 0.2, 0.2),
          (0.3, 0.36, -0.5),
          (-0.06, 0.7, 0.1),
        ]) {
      canvas.save();
      final Offset o = at(x, y);
      canvas.translate(o.dx, o.dy);
      canvas.rotate(a);
      final double s = r * 0.4;
      final Rect b = Rect.fromCircle(center: Offset.zero, radius: s);
      final Path half = Path()
        ..moveTo(-s, 0)
        ..arcTo(b, math.pi, math.pi, false)
        ..quadraticBezierTo(0, s * 0.42, -s, 0)
        ..close();
      canvas.drawPath(half.shift(Offset(0, r * 0.08)), fill(Colors.black26));
      // The fluted edge, folded by hand.
      for (int i = 0; i <= 10; i++) {
        canvas.drawCircle(
          Offset.fromDirection(math.pi + i * math.pi / 10, s),
          s * 0.16,
          fill(i.isEven ? dark : base),
        );
      }
      canvas.drawPath(half, glow(b));
      canvas.drawArc(
        b.deflate(s * 0.24),
        math.pi * 1.1,
        math.pi * 0.6,
        false,
        pen(Colors.white.withValues(alpha: 0.3), 0.035),
      );
      canvas.restore();
    }
  }

  void _curry() {
    canvas.drawCircle(c, r, glow(Rect.fromCircle(center: c, radius: r)));
    // Vegetables in the gravy.
    for (int i = 0; i < 9; i++) {
      final Offset o =
          c +
          Offset.fromDirection(i * 2.4, r * (0.18 + 0.6 * ((i * 0.37) % 1)));
      final double s = r * (0.13 + rnd.nextDouble() * 0.06);
      final Color v = const <Color>[
        Color(0xFFE5B24C),
        Color(0xFFA8371F),
        Color(0xFF7FA345),
        Color(0xFFEBC98A),
      ][i % 4];
      canvas.drawCircle(
        o + Offset(0, s * 0.2),
        s,
        fill(dark.withValues(alpha: 0.7)),
      );
      canvas.drawCircle(o, s, fill(v));
      canvas.drawCircle(
        o - Offset(s * 0.3, s * 0.35),
        s * 0.3,
        fill(Colors.white.withValues(alpha: 0.35)),
      );
    }
    _oil(16);
    coriander(9, 0.75);
  }

  void _oil(int n) {
    for (int i = 0; i < n; i++) {
      canvas.drawCircle(
        c + inside(0.9) * r,
        r * (0.02 + rnd.nextDouble() * 0.035),
        fill(const Color(0xFFFFB347).withValues(alpha: 0.55)),
      );
    }
  }

  void _mash() {
    canvas.drawCircle(c, r, glow(Rect.fromCircle(center: c, radius: r)));
    for (int i = 0; i < 26; i++) {
      final Offset o = c + inside(0.72) * r;
      final Rect b = Rect.fromCircle(
        center: o,
        radius: r * (0.2 + rnd.nextDouble() * 0.12),
      );
      canvas.drawOval(
        b,
        fill(<Color>[base, light, base][i % 3].withValues(alpha: 0.45)),
      );
    }
    _spiral(c, r * 0.6, 2.2, pen(dark.withValues(alpha: 0.5), 0.05));
    // Oil or ghee pooled in the middle.
    canvas.drawOval(
      Rect.fromCenter(center: at(0.05, 0.02), width: r * 0.6, height: r * 0.42),
      fill(const Color(0xFFE8A524).withValues(alpha: 0.75)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: at(-0.05, -0.05),
        width: r * 0.2,
        height: r * 0.1,
      ),
      fill(Colors.white.withValues(alpha: 0.6)),
    );
    seeds(16, 0.8, const Color(0xFFB7351E), 0.024);
    coriander(6, 0.8);
  }

  void _grains() {
    canvas.drawCircle(c, r, fill(dark));
    for (int i = 0; i < 300; i++) {
      final Offset o = c + inside(0.96) * r;
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(rnd.nextDouble() * math.pi);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: r * 0.12,
          height: r * 0.062,
        ),
        fill(<Color>[base, light, light, dark][i % 4]),
      );
      canvas.restore();
    }
    seeds(8, 0.7, const Color(0xFFB4532A), 0.035);
    coriander(6, 0.7);
  }

  void _fudge() {
    for (final (double x, double y) in const <(double, double)>[
      (0, -0.58),
      (-0.46, -0.2),
      (0.46, -0.2),
      (0, 0.14),
      (-0.46, 0.46),
      (0.46, 0.46),
    ]) {
      final Offset o = at(x, y);
      _block(o, 0.46, 0.46, math.pi / 4);
      for (int i = 0; i < 12; i++) {
        canvas.drawCircle(
          o + inside(0.2) * r,
          r * 0.014,
          fill(dark.withValues(alpha: 0.55)),
        );
      }
      // Almond and pistachio slivers.
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(x * 3 + y);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 0.2, height: r * 0.1),
        fill(const Color(0xFFFFF3DA)),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(r * 0.04, r * 0.09),
          width: r * 0.13,
          height: r * 0.05,
        ),
        fill(const Color(0xFF7EA544)),
      );
      canvas.restore();
    }
  }

  void _laddu() {
    for (final (double x, double y, double s)
        in const <(double, double, double)>[
          (-0.46, -0.2, 0.34),
          (0.46, -0.2, 0.34),
          (0.0, -0.5, 0.34),
          (-0.3, 0.42, 0.35),
          (0.4, 0.42, 0.35),
          (0.03, 0.02, 0.37),
        ]) {
      final Offset o = at(x, y);
      ball(o, s);
      for (int i = 0; i < 26; i++) {
        canvas.drawCircle(
          o + inside(s * 0.92) * r,
          r * 0.018,
          fill((i.isEven ? light : dark).withValues(alpha: 0.6)),
        );
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: o - Offset(0, s * r * 0.35),
          width: r * 0.14,
          height: r * 0.08,
        ),
        fill(const Color(0xFFFFF3DA)),
      );
    }
  }

  void _discs() {
    for (final (double x, double y) in const <(double, double)>[
      (-0.36, -0.46),
      (0.38, -0.44),
      (-0.6, 0.16),
      (0.6, 0.18),
      (0, 0.62),
      (0, 0.06),
    ]) {
      final Offset o = at(x, y);
      final double s = r * 0.31;
      final Rect b = Rect.fromCircle(center: o, radius: s);
      canvas.drawCircle(o + Offset(0, r * 0.08), s, fill(dark));
      canvas.drawCircle(o, s, glow(b));
      canvas.drawCircle(o, s * 0.66, pen(dark.withValues(alpha: 0.45), 0.02));
      if (!sweet) {
        for (int i = 0; i < 12; i++) {
          canvas.drawCircle(
            o + inside(0.26) * r,
            r * 0.02,
            fill(const Color(0xFFFFF3D6)),
          );
        }
        continue;
      }
      // Pressed in the middle, with a nut.
      canvas.drawOval(
        Rect.fromCenter(center: o, width: s * 0.5, height: s * 0.28),
        fill(const Color(0xFF7EA544)),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: o + Offset(s * 0.1, s * 0.16),
          width: s * 0.4,
          height: s * 0.18,
        ),
        fill(const Color(0xFFFFF3DA)),
      );
    }
  }

  void _coils() {
    for (final (double x, double y) in const <(double, double)>[
      (-0.4, -0.3),
      (0.42, -0.26),
      (0, 0.42),
    ]) {
      final Offset o = at(x, y);
      _spiral(o + Offset(0, r * 0.05), r * 0.36, 2.6, pen(Colors.black26, 0.1));
      _spiral(o, r * 0.36, 2.6, pen(dark, 0.1));
      _spiral(o, r * 0.36, 2.6, pen(base, 0.07));
      _spiral(o - Offset(0, r * 0.015), r * 0.36, 2.6, pen(light, 0.02));
    }
  }

  void _pudding() {
    canvas.drawCircle(c, r, glow(Rect.fromCircle(center: c, radius: r)));
    _spiral(c, r * 0.72, 2.4, pen(light.withValues(alpha: 0.8), 0.06));
    // Saffron, then pistachio and almond.
    for (int i = 0; i < 10; i++) {
      final Offset o = c + inside(0.7) * r;
      canvas.drawLine(
        o,
        o + Offset.fromDirection(rnd.nextDouble() * 6, r * 0.11),
        pen(const Color(0xFFC64A16), 0.018),
      );
    }
    for (int i = 0; i < 9; i++) {
      final Offset o = c + inside(0.55) * r;
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(rnd.nextDouble() * 3);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 0.15, height: r * 0.06),
        fill(i.isEven ? const Color(0xFF7EA544) : const Color(0xFFFFF3DA)),
      );
      canvas.restore();
    }
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.84),
      math.pi * 1.1,
      math.pi * 0.4,
      false,
      pen(Colors.white.withValues(alpha: 0.5), 0.045),
    );
  }

  void _leafWrap() {
    for (final (double a, double s) in const <(double, double)>[
      (-0.5, 1.0),
      (0.65, 1.0),
    ]) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      final Path leaf = Path()
        ..moveTo(-r * s * 1.02, 0)
        ..quadraticBezierTo(0, -r * 0.95, r * s * 1.02, 0)
        ..quadraticBezierTo(0, r * 0.95, -r * s * 1.02, 0)
        ..close();
      canvas.drawPath(leaf.shift(Offset(0, r * 0.07)), fill(Colors.black26));
      canvas.drawPath(
        leaf,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFF4F8B3B), Color(0xFF2F6229)],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      );
      final Paint vein = pen(const Color(0xFF8DBB6C), 0.018);
      canvas.drawLine(Offset(-r * 0.98, 0), Offset(r * 0.98, 0), vein);
      for (int i = -3; i <= 3; i++) {
        final double x = i * r * 0.24;
        canvas.drawLine(
          Offset(x, 0),
          Offset(x + r * 0.16, -r * 0.34 * (1 - i.abs() * 0.18)),
          vein,
        );
        canvas.drawLine(
          Offset(x, 0),
          Offset(x + r * 0.16, r * 0.34 * (1 - i.abs() * 0.18)),
          vein,
        );
      }
      canvas.restore();
    }
    final Rect b = Rect.fromCircle(center: c, radius: r * 0.5);
    canvas.drawCircle(c + Offset(0, r * 0.07), r * 0.5, fill(dark));
    canvas.drawCircle(c, r * 0.5, glow(b));
    seeds(16, 0.42, dark.withValues(alpha: 0.6), 0.035);
    seeds(9, 0.4, light, 0.03);
  }

  void _flatbread() {
    for (final (double x, double y, double s)
        in const <(double, double, double)>[
          (0.12, 0.14, 0.78),
          (-0.07, -0.07, 0.8),
        ]) {
      final Offset o = at(x, y);
      final Rect b = Rect.fromCircle(center: o, radius: s * r);
      canvas.drawCircle(
        o + Offset(0, r * 0.07),
        s * r,
        fill(Colors.black.withValues(alpha: 0.3)),
      );
      canvas.drawCircle(o, s * r, glow(b));
      canvas.drawCircle(
        o,
        s * r * 0.97,
        pen(dark.withValues(alpha: 0.5), 0.025),
      );
      // Finger marks and scorched spots from the clay griddle.
      for (int i = 0; i < 15; i++) {
        final Offset p = o + inside(s * 0.82) * r;
        final double k = r * (0.04 + rnd.nextDouble() * 0.07);
        canvas.drawOval(
          Rect.fromCenter(center: p, width: k * 1.5, height: k),
          fill(
            (i % 3 == 0 ? const Color(0xFF3A2417) : dark).withValues(
              alpha: 0.42,
            ),
          ),
        );
      }
    }
    // White butter, melting.
    canvas.drawOval(
      Rect.fromCenter(
        center: at(-0.08, -0.05),
        width: r * 0.5,
        height: r * 0.38,
      ),
      fill(const Color(0xFFFFE9A8).withValues(alpha: 0.75)),
    );
    _butter(at(-0.1, -0.1));
  }

  void _butter(Offset o) {
    final Rect b = Rect.fromCenter(center: o, width: r * 0.28, height: r * 0.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        b.shift(Offset(0, r * 0.04)),
        Radius.circular(r * 0.05),
      ),
      fill(const Color(0xFFE3CE96)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(b, Radius.circular(r * 0.06)),
      fill(const Color(0xFFFFFBEE)),
    );
  }

  void _thinBread() {
    // One round, and three folded in quarters on top.
    final Offset o = at(-0.06, -0.08);
    canvas.drawCircle(o + Offset(0, r * 0.06), r * 0.78, fill(Colors.black26));
    canvas.drawCircle(
      o,
      r * 0.78,
      glow(Rect.fromCircle(center: o, radius: r * 0.78)),
    );
    seeds(22, 0.7, const Color(0xFF4F7F30), 0.026);
    seeds(12, 0.7, dark, 0.045);
    for (final (double x, double y, double a)
        in const <(double, double, double)>[
          (-0.34, 0.06, 0.1),
          (0.02, 0.12, 0.5),
          (0.36, 0.06, 0.95),
        ]) {
      canvas.save();
      final Offset p = at(x, y);
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a);
      final Rect b = Rect.fromCircle(center: Offset.zero, radius: r * 0.66);
      final Path quarter = Path()
        ..moveTo(0, 0)
        ..arcTo(b, 0, math.pi / 2.3, false)
        ..close();
      canvas.drawPath(quarter.shift(Offset(0, r * 0.06)), fill(Colors.black26));
      canvas.drawPath(
        quarter,
        Paint()
          ..shader = RadialGradient(colors: <Color>[light, base, dark])
              .createShader(b),
      );
      for (int i = 0; i < 8; i++) {
        final double q = rnd.nextDouble() * math.pi / 2.6 + 0.1;
        canvas.drawCircle(
          Offset.fromDirection(q, r * (0.2 + rnd.nextDouble() * 0.4)),
          r * 0.025,
          fill(i.isEven ? const Color(0xFF4F7F30) : dark),
        );
      }
      canvas.restore();
    }
  }

  void _puffs() {
    for (final (double x, double y, double s)
        in const <(double, double, double)>[
          (-0.38, -0.34, 0.42),
          (0.42, -0.24, 0.42),
          (0.0, 0.42, 0.44),
        ]) {
      final Offset o = at(x, y);
      ball(o, s);
      canvas.drawArc(
        Rect.fromCircle(center: o, radius: s * r * 0.72),
        math.pi * 1.05,
        math.pi * 0.5,
        false,
        pen(Colors.white.withValues(alpha: 0.5), 0.05),
      );
    }
  }

  void _crisp() {
    for (int k = 2; k >= 0; k--) {
      final Offset o = at(-0.1 + k * 0.12, -0.08 + k * 0.12);
      final Rect b = Rect.fromCircle(center: o, radius: r * 0.74);
      canvas.drawCircle(
        o + Offset(0, r * 0.045),
        r * 0.74,
        fill(dark.withValues(alpha: 0.85)),
      );
      canvas.drawCircle(o, r * 0.74, glow(b));
      for (int i = 0; i < 34; i++) {
        final Offset p = o + inside(0.68) * r;
        canvas.drawCircle(
          p,
          r * (0.02 + rnd.nextDouble() * 0.035),
          i % 3 == 0
              ? fill(dark.withValues(alpha: 0.55))
              : pen(light.withValues(alpha: 0.9), 0.012),
        );
      }
    }
  }

  /// A ceramic barni, the pickle jar of every Gujarati home.
  void _jar() {
    final Rect body = Rect.fromLTRB(
      c.dx - r * 0.5,
      c.dy - r * 0.42,
      c.dx + r * 0.5,
      c.dy + r * 0.78,
    );
    final RRect pot = RRect.fromRectAndCorners(
      body,
      topLeft: Radius.circular(r * 0.2),
      topRight: Radius.circular(r * 0.2),
      bottomLeft: Radius.circular(r * 0.1),
      bottomRight: Radius.circular(r * 0.1),
    );
    canvas.drawRRect(
      pot,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[
            Color(0xFFD9CDB6),
            Color(0xFFFFFBF1),
            Color(0xFFEFE5D0),
            Color(0xFFB5A88E),
          ],
          stops: <double>[0, 0.3, 0.65, 1],
        ).createShader(body),
    );
    // The brown glaze on the shoulders.
    canvas.save();
    canvas.clipRRect(pot);
    canvas.drawRect(
      Rect.fromLTRB(body.left, body.top, body.right, body.top + r * 0.36),
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[
            Color(0xFF5E3014),
            Color(0xFFB06A34),
            Color(0xFF5E3014),
          ],
        ).createShader(body),
    );
    canvas.restore();
    // Neck, lid, and the cloth tied over it.
    canvas.drawRect(
      Rect.fromCenter(center: at(0, -0.48), width: r * 0.6, height: r * 0.16),
      fill(const Color(0xFF7A4420)),
    );
    final Path cloth = Path()
      ..moveTo(c.dx - r * 0.46, c.dy - r * 0.4)
      ..quadraticBezierTo(
        c.dx - r * 0.3,
        c.dy - r * 0.56,
        c.dx - r * 0.34,
        c.dy - r * 0.66,
      )
      ..quadraticBezierTo(
        c.dx,
        c.dy - r * 0.9,
        c.dx + r * 0.34,
        c.dy - r * 0.66,
      )
      ..quadraticBezierTo(
        c.dx + r * 0.3,
        c.dy - r * 0.56,
        c.dx + r * 0.46,
        c.dy - r * 0.4,
      )
      ..close();
    canvas.drawPath(cloth, fill(MotifColors.kumkum));
    for (int i = -3; i <= 3; i++) {
      canvas.drawCircle(
        at(i * 0.09, -0.68 + i.abs() * 0.015),
        r * 0.018,
        fill(Colors.white),
      );
    }
    canvas.drawLine(
      at(-0.33, -0.55),
      at(0.33, -0.55),
      pen(MotifColors.haldi, 0.045),
    );
    // What's inside, in a little bowl in front.
    paintKatori(canvas, at(0.56, 0.6), r * 0.34);
    final _Food spoon = _Food(canvas, at(0.56, 0.6), r * 0.28, null);
    canvas.drawCircle(
      spoon.c,
      spoon.r,
      glow(Rect.fromCircle(center: spoon.c, radius: spoon.r)),
    );
    for (int i = 0; i < 18; i++) {
      canvas.drawCircle(
        spoon.c + inside(0.85) * spoon.r,
        spoon.r * 0.13,
        fill(<Color>[light, dark, base][i % 3]),
      );
    }
  }

  /// A brass tumbler, brim full.
  void _glass() {
    final Path cup = Path()
      ..moveTo(c.dx - r * 0.44, c.dy - r * 0.5)
      ..lineTo(c.dx - r * 0.32, c.dy + r * 0.76)
      ..quadraticBezierTo(
        c.dx,
        c.dy + r * 0.88,
        c.dx + r * 0.32,
        c.dy + r * 0.76,
      )
      ..lineTo(c.dx + r * 0.44, c.dy - r * 0.5)
      ..close();
    final Rect b = cup.getBounds();
    canvas.drawPath(
      cup,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[
            Color(0xFF9A6A22),
            Color(0xFFF9E3A0),
            Color(0xFFD8A847),
            Color(0xFF8A5A1B),
          ],
          stops: <double>[0, 0.28, 0.62, 1],
        ).createShader(b),
    );
    for (final double y in <double>[0.0, 0.08, 0.5]) {
      final double w = 0.42 - (y + 0.5) * 0.095;
      canvas.drawLine(
        at(-w, y),
        at(w, y),
        pen(const Color(0xFF8A5A1B).withValues(alpha: 0.6), 0.02),
      );
    }
    final Rect mouth = Rect.fromCenter(
      center: at(0, -0.5),
      width: r * 0.88,
      height: r * 0.3,
    );
    canvas.drawOval(mouth, fill(const Color(0xFFE9C263)));
    canvas.drawOval(
      mouth.deflate(r * 0.035),
      Paint()
        ..shader = RadialGradient(colors: <Color>[light, base])
            .createShader(mouth),
    );
    // Froth, roasted cumin and a leaf of mint.
    for (int i = 0; i < 16; i++) {
      final Offset q = inside(1);
      canvas.drawCircle(
        at(0, -0.5) + Offset(q.dx * r * 0.34, q.dy * r * 0.09),
        r * 0.022,
        fill(
          i.isEven
              ? Colors.white.withValues(alpha: 0.85)
              : const Color(0xFF6B4423),
        ),
      );
    }
    for (final double a in <double>[-0.7, 0.1]) {
      canvas.save();
      final Offset o = at(0.12, -0.56);
      canvas.translate(o.dx, o.dy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromLTWH(0, -r * 0.06, r * 0.26, r * 0.12),
        fill(const Color(0xFF3E7D2B)),
      );
      canvas.restore();
    }
  }

  /// The clay pot, its mouth open, packed with winter vegetables.
  void _matlu() {
    final Rect body = Rect.fromCenter(
      center: at(0, 0.14),
      width: r * 1.62,
      height: r * 1.36,
    );
    canvas.drawOval(
      body,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.3),
          colors: <Color>[
            Color(0xFFDB8A58),
            Color(0xFFB5653A),
            Color(0xFF74381C),
          ],
        ).createShader(body),
    );
    // White lines, as the potter's wife paints them.
    final Paint white = pen(
      MotifColors.lippanWhite.withValues(alpha: 0.85),
      0.025,
    );
    for (int i = -4; i <= 4; i++) {
      final double x = i * 0.16;
      final double y = 0.38 - x * x * 0.25;
      canvas.drawPath(
        Path()
          ..moveTo(at(x - 0.08, y).dx, at(x - 0.08, y).dy)
          ..lineTo(at(x, y + 0.11).dx, at(x, y + 0.11).dy)
          ..lineTo(at(x + 0.08, y).dx, at(x + 0.08, y).dy),
        white,
      );
    }
    final Rect mouth = Rect.fromCenter(
      center: at(0, -0.36),
      width: r * 1.26,
      height: r * 0.62,
    );
    canvas.drawOval(
      mouth.shift(Offset(0, r * 0.06)),
      fill(const Color(0xFF74381C)),
    );
    canvas.drawOval(mouth, fill(const Color(0xFFD0804E)));
    final Rect hole = mouth.deflate(r * 0.08);
    canvas.drawOval(hole, fill(const Color(0xFF2E1A10)));
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(hole)
        ..addRect(
          Rect.fromLTRB(
            hole.left,
            hole.top - r * 0.5,
            hole.right,
            hole.center.dy,
          ),
        ),
    );
    const List<Color> veg = <Color>[
      Color(0xFF6D9A3A), // beans
      Color(0xFF7A4B86), // purple yam
      Color(0xFFE2A13C), // sweet potato
      Color(0xFF4F7F30), // muthiya
      Color(0xFFE9C66A), // banana
      Color(0xFF4A2348), // small aubergine
    ];
    for (int i = 0; i < 30; i++) {
      final Offset q = inside(1);
      final Offset o = at(0, -0.42) + Offset(q.dx * r * 0.5, q.dy * r * 0.2);
      final double s = r * (0.1 + rnd.nextDouble() * 0.05);
      canvas.drawCircle(o + Offset(0, s * 0.25), s, fill(Colors.black38));
      canvas.drawCircle(o, s, fill(veg[i % veg.length]));
      canvas.drawCircle(
        o - Offset(s * 0.3, s * 0.35),
        s * 0.28,
        fill(Colors.white.withValues(alpha: 0.35)),
      );
    }
    canvas.restore();
    AbhlaPainter.paintMirror(
      canvas,
      at(0, 0.66),
      r * 0.07,
      ring: MotifColors.gold,
    );
  }
}
