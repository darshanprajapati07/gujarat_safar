import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../models/food_info.dart';
import '../../dance/presentation/dance_art.dart' show paintFlame;
import 'food_art.dart';

/// A street stall at dusk, drawn when there is no photo: a painted
/// signboard with the stall's own name, a striped awning, jars of farsan,
/// a kadhai on the flame, and the dishes it is known for on the counter.
class GSStallScene extends StatefulWidget {
  const GSStallScene({
    super.key,
    required this.name,
    this.dishes = const <FoodInfo>[],
    this.seed = 0,
    this.animate = false,
  });

  /// Painted on the signboard.
  final String name;
  final List<FoodInfo> dishes;

  /// Picks the colours, so neighbouring stalls differ.
  final int seed;
  final bool animate;

  @override
  State<GSStallScene> createState() => _GSStallSceneState();
}

class _GSStallSceneState extends State<GSStallScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(GSStallScene old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    final bool on = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (on && !_c.isAnimating) {
      _c.repeat();
    } else if (!on && _c.isAnimating) {
      _c.stop();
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
        builder: (_, _) => CustomPaint(
          size: Size.infinite,
          painter: StallPainter(
            name: widget.name,
            dishes: widget.dishes,
            seed: widget.seed,
            t: widget.animate ? _c.value : 0.35,
          ),
        ),
      ),
    ),
  );
}

class StallPainter extends CustomPainter {
  const StallPainter({
    required this.name,
    required this.dishes,
    required this.seed,
    required this.t,
  });

  final String name;
  final List<FoodInfo> dishes;
  final int seed;

  /// 0..1 through one rise of steam.
  final double t;

  /// Sky at the top, sky at the street, awning stripe, stall front.
  static const List<(Color, Color, Color, Color)> _palettes =
      <(Color, Color, Color, Color)>[
        (
          Color(0xFF2B2A55),
          Color(0xFFE08A4B),
          MotifColors.maroon,
          Color(0xFF1F6B66),
        ),
        (
          Color(0xFF1F3A5F),
          Color(0xFFE8A85C),
          Color(0xFF1F6B66),
          Color(0xFF8C2F2B),
        ),
        (
          Color(0xFF3B2149),
          Color(0xFFDD7A55),
          Color(0xFFB5531F),
          Color(0xFF2E4D7B),
        ),
        (
          Color(0xFF233B3C),
          Color(0xFFE3B063),
          Color(0xFF2E4D7B),
          Color(0xFF7A2E45),
        ),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final (Color skyTop, Color skyLow, Color stripe, Color front) =
        _palettes[seed.abs() % _palettes.length];
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final Rect all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[skyTop, skyLow],
          stops: const <double>[0, 0.85],
        ).createShader(all),
    );
    _houses(canvas, size, skyTop);
    final double ground = h * 0.92;
    canvas.drawRect(
      Rect.fromLTRB(0, ground, w, h),
      Paint()..color = const Color(0xFF4B3527),
    );

    final double sw = math.min(w * 0.84, h * 1.3);
    final double left = (w - sw) / 2;
    final double right = left + sw;
    final double signTop = h * 0.07;
    final double signH = h * 0.17;
    final double awnTop = signTop + signH + h * 0.015;
    final double awnH = h * 0.13;
    final double counter = h * 0.66;
    final double bottom = h * 0.87;

    // Two wheels: it came here this evening and goes home at night.
    for (final double x in <double>[left + sw * 0.2, right - sw * 0.2]) {
      _wheel(canvas, Offset(x, bottom), h * 0.085);
    }
    // Inside, lit by one bulb.
    final Rect inside = Rect.fromLTRB(
      left + sw * 0.04,
      awnTop,
      right - sw * 0.04,
      counter,
    );
    canvas.drawRect(
      inside,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.35),
          radius: 0.9,
          colors: <Color>[Color(0xFFF7C467), Color(0xFF8A4F22)],
        ).createShader(inside),
    );
    _jars(canvas, inside, awnTop + awnH, h);
    final Paint post = Paint()..color = const Color(0xFF4A2A17);
    for (final double x in <double>[left + sw * 0.025, right - sw * 0.05]) {
      canvas.drawRect(
        Rect.fromLTWH(x, awnTop, sw * 0.025, bottom - awnTop),
        post,
      );
    }
    _front(canvas, Rect.fromLTRB(left, counter, right, bottom), front);
    _counter(canvas, left, right, counter, sw, h);
    _awning(canvas, left - sw * 0.04, right + sw * 0.04, awnTop, awnH, stripe);
    _sign(canvas, Rect.fromLTWH(left, signTop, sw, signH), stripe);
    _lights(canvas, size);
    canvas.restore();
  }

  /// Old-city houses behind, a few windows lit.
  void _houses(Canvas canvas, Size size, Color night) {
    final math.Random rnd = math.Random(seed.abs() + 7);
    final Paint wall = Paint()..color = night.withValues(alpha: 0.55);
    final Paint lit = Paint()
      ..color = const Color(0xFFFFD583).withValues(alpha: 0.75);
    double x = -size.width * 0.02;
    while (x < size.width) {
      final double bw = size.width * (0.12 + rnd.nextDouble() * 0.08);
      final double top = size.height * (0.26 + rnd.nextDouble() * 0.2);
      canvas.drawRect(Rect.fromLTRB(x, top, x + bw, size.height), wall);
      canvas.drawRect(
        Rect.fromLTWH(x - bw * 0.05, top, bw * 1.1, size.height * 0.018),
        wall,
      );
      for (int i = 0; i < 2; i++) {
        if (rnd.nextBool()) {
          final double ww = bw * 0.2;
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(
                x + bw * (0.18 + i * 0.42),
                top + size.height * 0.09,
                ww,
                size.height * 0.085,
              ),
              topLeft: Radius.circular(ww / 2),
              topRight: Radius.circular(ww / 2),
            ),
            lit,
          );
        }
      }
      x += bw * 1.03;
    }
  }

  static void _wheel(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.2
        ..color = const Color(0xFF2B1A10),
    );
    final Paint spoke = Paint()
      ..strokeWidth = r * 0.09
      ..color = const Color(0xFF8A5E33);
    for (int i = 0; i < 4; i++) {
      final Offset d = Offset.fromDirection(i * math.pi / 4, r * 0.9);
      canvas.drawLine(c - d, c + d, spoke);
    }
    canvas.drawCircle(c, r * 0.2, Paint()..color = const Color(0xFFD9A441));
  }

  /// Glass jars of sev, gathiya and chana on the back shelf.
  static void _jars(Canvas canvas, Rect inside, double top, double h) {
    final double jarH = h * 0.1;
    final double shelf = top + jarH + h * 0.02;
    canvas.drawRect(
      Rect.fromLTRB(inside.left, shelf, inside.right, shelf + h * 0.014),
      Paint()..color = const Color(0xFF5A3219),
    );
    const List<Color> fill = <Color>[
      Color(0xFFF2B632),
      Color(0xFFD98A2B),
      Color(0xFFF6D777),
      Color(0xFFA8442A),
      Color(0xFF7E9B3C),
    ];
    final int n = (inside.width / (jarH * 0.95)).floor().clamp(3, 9);
    final double gap = inside.width / n;
    for (int i = 0; i < n; i++) {
      final Rect jar = Rect.fromLTWH(
        inside.left + gap * i + (gap - jarH * 0.66) / 2,
        shelf - jarH,
        jarH * 0.66,
        jarH,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(jar, Radius.circular(jarH * 0.12)),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            jar.left,
            jar.top + jarH * (0.22 + 0.12 * (i % 3)),
            jar.right,
            jar.bottom,
          ),
          Radius.circular(jarH * 0.1),
        ),
        Paint()..color = fill[i % fill.length],
      );
      canvas.drawRect(
        Rect.fromLTWH(
          jar.left - 1,
          jar.top - jarH * 0.08,
          jar.width + 2,
          jarH * 0.13,
        ),
        Paint()..color = const Color(0xFF8C2F2B),
      );
    }
  }

  /// Painted tin with mirrors and diamonds, as carts are decorated.
  static void _front(Canvas canvas, Rect r, Color colour) {
    canvas.drawRect(r, Paint()..color = colour);
    canvas.drawRect(
      r.deflate(r.height * 0.1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, r.height * 0.035)
        ..color = MotifColors.haldi,
    );
    final double s = r.height * 0.24;
    final int n = math.max(1, (r.width / (s * 3)).floor());
    final double gap = r.width / n;
    for (int i = 0; i < n; i++) {
      final Offset c = Offset(r.left + gap * (i + 0.5), r.center.dy);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - s)
          ..lineTo(c.dx + s, c.dy)
          ..lineTo(c.dx, c.dy + s)
          ..lineTo(c.dx - s, c.dy)
          ..close(),
        Paint()..color = MotifColors.marigold,
      );
      canvas.drawCircle(c, s * 0.42, Paint()..color = const Color(0xFFEAF4F4));
      canvas.drawCircle(
        c - Offset(s * 0.1, s * 0.12),
        s * 0.16,
        Paint()..color = Colors.white,
      );
    }
  }

  void _counter(
    Canvas canvas,
    double left,
    double right,
    double y,
    double sw,
    double h,
  ) {
    // Kadhai on the flame.
    final double k = h * 0.085;
    final Offset pan = Offset(left + sw * 0.19, y - k * 0.75);
    for (final double dx in <double>[-0.45, 0, 0.45]) {
      paintFlame(canvas, pan + Offset(k * dx, k * 0.78), k * 0.62);
    }
    canvas.drawPath(
      Path()
        ..moveTo(pan.dx - k * 1.25, pan.dy - k * 0.35)
        ..quadraticBezierTo(
          pan.dx,
          pan.dy + k * 1.3,
          pan.dx + k * 1.25,
          pan.dy - k * 0.35,
        )
        ..close(),
      Paint()..color = const Color(0xFF2A2523),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: pan - Offset(0, k * 0.35),
        width: k * 2.5,
        height: k * 0.62,
      ),
      Paint()..color = const Color(0xFF4A4340),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: pan - Offset(0, k * 0.33),
        width: k * 2.15,
        height: k * 0.44,
      ),
      Paint()..color = const Color(0xFFE2A233),
    );
    paintSteam(canvas, pan - Offset(0, k * 0.5), k * 1.5, t);

    // What people come for.
    final List<FoodInfo> shown = dishes.isEmpty
        ? const <FoodInfo>[
            FoodInfo(look: FoodLook.sticks, colour: FoodColour.golden),
            FoodInfo(look: FoodLook.dumplings, colour: FoodColour.brown),
          ]
        : dishes.take(3).toList();
    final double from = left + sw * 0.36;
    final double room = right - sw * 0.06 - from;
    final double r = math.min(h * 0.115, room / shown.length / 2 * 0.94);
    for (int i = 0; i < shown.length; i++) {
      final Offset c = Offset(
        from + room * (i + 0.5) / shown.length,
        y - r * 0.66,
      );
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1, 0.78);
      paintPortion(canvas, Offset.zero, r, shown[i]);
      canvas.restore();
    }
    // The counter's edge.
    final Rect plank = Rect.fromLTRB(
      left - sw * 0.02,
      y,
      right + sw * 0.02,
      y + h * 0.032,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plank, const Radius.circular(3)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFB97B45), Color(0xFF74431F)],
        ).createShader(plank),
    );
  }

  static void _awning(
    Canvas canvas,
    double left,
    double right,
    double top,
    double height,
    Color stripe,
  ) {
    const int n = 11;
    final double step = (right - left) / n;
    final double inset = step * 0.5;
    // Narrower at the top, as cloth pulled over a frame.
    double up(double v) =>
        left + inset + (v - left) * (right - left - inset * 2) / (right - left);
    for (int i = 0; i < n; i++) {
      final double x = left + step * i;
      canvas.drawPath(
        Path()
          ..moveTo(up(x), top)
          ..lineTo(up(x + step), top)
          ..lineTo(x + step, top + height * 0.72)
          ..arcToPoint(
            Offset(x, top + height * 0.72),
            radius: Radius.circular(step / 2),
          )
          ..close(),
        Paint()..color = i.isEven ? stripe : const Color(0xFFFFF3DC),
      );
    }
    final Rect shade = Rect.fromLTRB(left, top, right, top + height * 0.72);
    canvas.drawRect(
      shade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.16),
          ],
        ).createShader(shade),
    );
  }

  void _sign(Canvas canvas, Rect r, Color colour) {
    final RRect board = RRect.fromRectAndRadius(
      r,
      Radius.circular(r.height * 0.16),
    );
    canvas.drawRRect(
      board.shift(Offset(0, r.height * 0.06)),
      Paint()..color = Colors.black38,
    );
    canvas.drawRRect(
      board,
      Paint()..color = Color.lerp(colour, Colors.black, 0.3)!,
    );
    canvas.drawRRect(
      board.deflate(r.height * 0.09),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, r.height * 0.045)
        ..color = MotifColors.haldi,
    );
    final TextPainter text = TextPainter(
      text: TextSpan(
        text: name,
        style: AppTextStyles.heritageH2.copyWith(
          color: const Color(0xFFFFF0C9),
          fontSize: r.height * 0.42,
          height: 1.25,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
    )..layout();
    // A long name is painted smaller, as a signwriter would.
    final double k = text.width == 0
        ? 1
        : math.min(1, r.width * 0.88 / text.width);
    canvas.save();
    canvas.translate(r.center.dx, r.center.dy);
    canvas.scale(k);
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    canvas.restore();
    text.dispose();
  }

  /// A string of bulbs across the street.
  static void _lights(Canvas canvas, Size size) {
    final double sag = size.height * 0.05;
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.01)
        ..quadraticBezierTo(
          size.width / 2,
          sag * 2,
          size.width,
          size.height * 0.01,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black45,
    );
    final double r = math.max(1.6, size.height * 0.011);
    final int n = (size.width / (size.height * 0.11)).round().clamp(6, 24);
    for (int i = 0; i <= n; i++) {
      final double f = i / n;
      final Offset at = Offset(
        size.width * f,
        size.height * 0.01 + sag * 4 * f * (1 - f) * 0.9 + r,
      );
      canvas.drawCircle(
        at,
        r * 2.6,
        Paint()..color = const Color(0xFFFFD36B).withValues(alpha: 0.28),
      );
      canvas.drawCircle(at, r, Paint()..color = const Color(0xFFFFEDB5));
    }
  }

  @override
  bool shouldRepaint(StallPainter old) =>
      old.t != t ||
      old.name != name ||
      old.seed != seed ||
      old.dishes != dishes;
}
