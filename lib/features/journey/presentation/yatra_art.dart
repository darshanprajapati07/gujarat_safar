import 'dart:math' as math;
import 'dart:ui' show PathMetric, Tangent;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// The Yatra tab's painted scene: dusk over a hill temple, like the hill
/// shrines of Gujarat that pilgrims climb on foot. The temple's flag (dhaja)
/// waves, and diyas light up one by one along the path to the top. It plays
/// three times and then rests; it is still when the system asks for less
/// motion.
class GSYatraScene extends StatefulWidget {
  const GSYatraScene({super.key, this.height = 168});

  final double height;

  @override
  State<GSYatraScene> createState() => _GSYatraSceneState();
}

class _GSYatraSceneState extends State<GSYatraScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c
        ..stop()
        ..value = 1;
    } else if (!_started) {
      // Plays a few times, then rests with every diya lit.
      _started = true;
      _c.repeat(count: 3);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (BuildContext context, Widget? _) => CustomPaint(
              painter: YatraScenePainter(t: _c.value, still: still),
            ),
          ),
        ),
      ),
    );
  }
}

class YatraScenePainter extends CustomPainter {
  const YatraScenePainter({required this.t, this.still = false});

  /// 0..1, looping.
  final double t;
  final bool still;

  static const Color _skyTop = Color(0xFF3A1730);
  static const Color _skyMid = Color(0xFF8B1E2D);
  static const Color _skyLow = Color(0xFFE08A3C);
  static const Color _farHill = Color(0xFF5A2238);
  static const Color _nearHill = Color(0xFF2E1424);
  static const Color _temple = Color(0xFF1F0E19);
  static const Color _diya = Color(0xFFFFC75A);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect all = Offset.zero & size;

    // Dusk sky.
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_skyTop, _skyMid, _skyLow],
          stops: <double>[0, 0.55, 1],
        ).createShader(all),
    );

    // Stars, twinkling gently.
    final math.Random rnd = math.Random(7);
    for (int i = 0; i < 26; i++) {
      final double x = rnd.nextDouble() * w;
      final double y = rnd.nextDouble() * h * 0.42;
      final double phase = rnd.nextDouble();
      final double a = still
          ? 0.7
          : 0.35 + 0.55 * (0.5 + 0.5 * math.sin((t + phase) * math.pi * 4));
      canvas.drawCircle(
        Offset(x, y),
        rnd.nextDouble() * 1.1 + 0.4,
        Paint()..color = AppColors.cream.withValues(alpha: a),
      );
    }

    // The setting sun behind the far hills, right of the title so the
    // words never sit on its bright disc.
    final Offset sun = Offset(w * 0.64, h * 0.7);
    canvas.drawCircle(
      sun,
      h * 0.2,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFD27A),
            const Color(0xFFFFD27A).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: h * 0.34)),
    );
    canvas.drawCircle(sun, h * 0.1, Paint()..color = const Color(0xFFFFC75A));

    // Far hills.
    final Path far = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.18, h * 0.58, w * 0.36, h * 0.7)
      ..quadraticBezierTo(w * 0.5, h * 0.62, w * 0.62, h * 0.72)
      ..lineTo(w, h * 0.66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = _farHill);

    // The temple hill, on the right.
    final Offset peak = Offset(w * 0.74, h * 0.34);
    final Path hill = Path()
      ..moveTo(w * 0.34, h)
      ..cubicTo(
        w * 0.5,
        h * 0.82,
        w * 0.6,
        h * 0.42,
        peak.dx - w * 0.06,
        peak.dy + h * 0.06,
      )
      ..lineTo(peak.dx + w * 0.07, peak.dy + h * 0.06)
      ..cubicTo(w * 0.88, h * 0.5, w * 0.95, h * 0.7, w, h * 0.74)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = _nearHill);

    _temple0(canvas, Offset(peak.dx, peak.dy + h * 0.06), h);

    // The path of steps, from the bottom left up to the temple.
    final Path path = Path()
      ..moveTo(w * 0.42, h)
      ..cubicTo(w * 0.6, h * 0.9, w * 0.52, h * 0.66, w * 0.66, h * 0.58)
      ..cubicTo(w * 0.72, h * 0.54, w * 0.68, h * 0.46, peak.dx, h * 0.41);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.gold.withValues(alpha: 0.45),
    );

    // Diyas along the path: they light up in turn, then stay lit a while.
    final List<PathMetric> metrics = path.computeMetrics().toList();
    if (metrics.isNotEmpty) {
      final PathMetric metric = metrics.first;
      const int n = 9;
      for (int i = 0; i < n; i++) {
        final double at = (i + 0.5) / n;
        final Tangent? tg = metric.getTangentForOffset(metric.length * at);
        if (tg == null) continue;
        final double lit = still
            ? 1
            : ((t * 1.4 - at * 0.9) * 4).clamp(0.0, 1.0);
        final double flicker = still
            ? 1
            : 0.85 + 0.15 * math.sin((t * 18 + i) * math.pi);
        final double glow = 5.5 * lit * flicker;
        if (glow > 0.2) {
          canvas.drawCircle(
            tg.position,
            glow,
            Paint()..color = _diya.withValues(alpha: 0.28 * lit),
          );
        }
        canvas.drawCircle(
          tg.position,
          1.7,
          Paint()..color = Color.lerp(const Color(0xFF6B4A2A), _diya, lit)!,
        );
      }
    }

    // Two birds going home.
    final double bx = still ? w * 0.4 : (w * 0.1 + w * 0.55 * t) % w;
    _bird(canvas, Offset(bx, h * 0.24), 6);
    _bird(canvas, Offset(bx + 14, h * 0.2), 4.5);
  }

  void _temple0(Canvas canvas, Offset base, double h) {
    final double s = h * 0.0058;
    final Paint ink = Paint()..color = _temple;
    // Plinth and mandapa.
    canvas.drawRect(
      Rect.fromCenter(
        center: base.translate(0, -3 * s),
        width: 46 * s,
        height: 6 * s,
      ),
      ink,
    );
    canvas.drawRect(
      Rect.fromLTWH(base.dx - 20 * s, base.dy - 16 * s, 14 * s, 10 * s),
      ink,
    );
    final Path dome = Path()
      ..moveTo(base.dx - 21 * s, base.dy - 16 * s)
      ..quadraticBezierTo(
        base.dx - 13 * s,
        base.dy - 28 * s,
        base.dx - 5 * s,
        base.dy - 16 * s,
      )
      ..close();
    canvas.drawPath(dome, ink);
    // The shikhar, the tall curved spire.
    final double top = base.dy - 56 * s;
    final Path shikhar = Path()
      ..moveTo(base.dx - 6 * s, base.dy - 6 * s)
      ..lineTo(base.dx - 6 * s, base.dy - 20 * s)
      ..quadraticBezierTo(base.dx - 5 * s, top + 10 * s, base.dx + 6 * s, top)
      ..quadraticBezierTo(
        base.dx + 17 * s,
        top + 10 * s,
        base.dx + 18 * s,
        base.dy - 20 * s,
      )
      ..lineTo(base.dx + 18 * s, base.dy - 6 * s)
      ..close();
    canvas.drawPath(shikhar, ink);
    canvas.drawCircle(Offset(base.dx + 6 * s, top - 2 * s), 2.4 * s, ink);
    // Flag pole and the waving dhaja.
    final Offset poleTop = Offset(base.dx + 6 * s, top - 18 * s);
    canvas.drawLine(
      Offset(base.dx + 6 * s, top - 3 * s),
      poleTop,
      Paint()
        ..color = _temple
        ..strokeWidth = 1.2 * s,
    );
    final double wave = still ? 0 : math.sin(t * math.pi * 8);
    final Path flag = Path()
      ..moveTo(poleTop.dx, poleTop.dy)
      ..quadraticBezierTo(
        poleTop.dx + 8 * s,
        poleTop.dy + (1 + wave * 2) * s,
        poleTop.dx + 17 * s,
        poleTop.dy + (3.5 + wave * 1.5) * s,
      )
      ..lineTo(poleTop.dx + 15 * s, poleTop.dy + (6 + wave) * s)
      ..quadraticBezierTo(
        poleTop.dx + 8 * s,
        poleTop.dy + (6 + wave * 2) * s,
        poleTop.dx,
        poleTop.dy + 8 * s,
      )
      ..close();
    canvas.drawPath(flag, Paint()..color = AppColors.terracotta);
    // Lit doorway.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx + 3 * s, base.dy - 15 * s, 6 * s, 9 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = _diya.withValues(alpha: 0.85),
    );
  }

  void _bird(Canvas canvas, Offset c, double r) {
    final Path p = Path()
      ..moveTo(c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r / 2, c.dy - r / 2, c.dx, c.dy)
      ..quadraticBezierTo(c.dx + r / 2, c.dy - r / 2, c.dx + r, c.dy);
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = AppColors.cream.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(YatraScenePainter old) => old.t != t || old.still != still;
}
