import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/people_info.dart';
import '../domain/people.dart';

/// A night in a Saurashtra village: under a banyan tree, a storyteller in a
/// turban sits on a cot by the fire and tells a tale. Listeners gather, the
/// lantern on the branch sways, sparks rise and the stars come out. Still
/// when animations are off.
class GSVartaScene extends StatefulWidget {
  const GSVartaScene({super.key, this.animate = true});

  final bool animate;

  @override
  State<GSVartaScene> createState() => _GSVartaSceneState();
}

class _GSVartaSceneState extends State<GSVartaScene>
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
  void didUpdateWidget(GSVartaScene old) {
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
            CustomPaint(painter: _VartaPainter(_c.value), size: Size.infinite),
      ),
    ),
  );
}

class _VartaPainter extends CustomPainter {
  _VartaPainter(this.t);

  /// 0 to 1, round and round.
  final double t;

  static const Color _night = Color(0xFF14213D);
  static const Color _dusk = Color(0xFF3A2E5C);
  static const Color _silhouette = Color(0xFF1B1426);
  static const Color _fire = Color(0xFFFFB347);

  double _s(double cycles, [double phase = 0]) =>
      math.sin((t * cycles + phase) * 2 * math.pi);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double ground = h * 0.78;

    final Rect sky = Rect.fromLTWH(0, 0, w, ground);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_night, _dusk, Color(0xFF6B3E5E)],
          stops: <double>[0, 0.7, 1],
        ).createShader(sky),
    );
    _stars(canvas, w, h);
    _moon(canvas, Offset(w * 0.86, h * 0.17), h * 0.075);
    _village(canvas, w, ground);

    // The ground, warm near the fire.
    final Offset fire = Offset(w * 0.5, ground + h * 0.06);
    canvas.drawRect(
      Rect.fromLTWH(0, ground, w, h - ground),
      Paint()..color = const Color(0xFF2A1C24),
    );
    canvas.drawCircle(
      fire,
      h * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            _fire.withValues(alpha: 0.38 + 0.05 * _s(9)),
            _fire.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: fire, radius: h * 0.55)),
    );

    _banyan(canvas, w, h, ground);
    _lantern(canvas, Offset(w * 0.27, h * 0.34), h);
    _storyteller(canvas, Offset(w * 0.33, ground + h * 0.02), h);
    _listeners(canvas, w, h, ground);
    _flames(canvas, fire, h);
    _sparks(canvas, fire, h);
  }

  void _stars(Canvas canvas, double w, double h) {
    final math.Random r = math.Random(7);
    for (int i = 0; i < 46; i++) {
      final Offset p = Offset(r.nextDouble() * w, r.nextDouble() * h * 0.6);
      final double tw = 0.45 + 0.55 * (0.5 + 0.5 * _s(2, r.nextDouble()));
      canvas.drawCircle(
        p,
        0.6 + r.nextDouble() * 1.2,
        Paint()..color = Colors.white.withValues(alpha: 0.35 + 0.5 * tw),
      );
    }
  }

  void _moon(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 2.6,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF4D6).withValues(alpha: 0.28),
            const Color(0xFFFFF4D6).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 2.6)),
    );
    // A crescent: a full disc with a sky-coloured disc over it.
    canvas.saveLayer(Rect.fromCircle(center: c, radius: r * 1.2), Paint());
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFF1C4));
    canvas.drawCircle(
      c.translate(r * 0.45, -r * 0.2),
      r * 0.86,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();
  }

  void _village(Canvas canvas, double w, double ground) {
    final Paint far = Paint()..color = const Color(0xFF2B2340);
    // Low houses with tiled roofs, one window lit.
    for (final (double x, double hw, double hh) in <(double, double, double)>[
      (0.62, 0.09, 0.07),
      (0.74, 0.07, 0.055),
      (0.9, 0.1, 0.075),
    ]) {
      final double left = w * x;
      final double width = w * hw;
      final double top = ground - ground * hh * 1.6;
      canvas.drawRect(Rect.fromLTRB(left, top, left + width, ground), far);
      final Path roof = Path()
        ..moveTo(left - width * 0.12, top)
        ..lineTo(left + width / 2, top - width * 0.42)
        ..lineTo(left + width * 1.12, top)
        ..close();
      canvas.drawPath(roof, Paint()..color = const Color(0xFF3A2747));
      canvas.drawRect(
        Rect.fromLTWH(
          left + width * 0.38,
          top + (ground - top) * 0.32,
          width * 0.22,
          (ground - top) * 0.3,
        ),
        Paint()
          ..color = const Color(0xFFFFC870)
              .withValues(alpha: x == 0.74 ? 0.85 : 0.35),
      );
    }
    // A temple spire with its flag, far off.
    final double tx = w * 0.82;
    final Path spire = Path()
      ..moveTo(tx - w * 0.025, ground - ground * 0.11)
      ..quadraticBezierTo(
        tx,
        ground - ground * 0.3,
        tx + w * 0.025,
        ground - ground * 0.11,
      )
      ..close();
    canvas.drawPath(spire, far);
    final double fy = ground - ground * 0.3;
    canvas.drawLine(
      Offset(tx, fy),
      Offset(tx, fy - ground * 0.07),
      Paint()
        ..color = const Color(0xFF2B2340)
        ..strokeWidth = 1.4,
    );
    final double flap = _s(3) * 2;
    final Path flag = Path()
      ..moveTo(tx, fy - ground * 0.07)
      ..lineTo(tx + w * 0.03, fy - ground * 0.055 + flap)
      ..lineTo(tx, fy - ground * 0.04)
      ..close();
    canvas.drawPath(flag, Paint()..color = AppColors.terracotta);
  }

  void _banyan(Canvas canvas, double w, double h, double ground) {
    final Paint dark = Paint()..color = _silhouette;
    // Trunk.
    final Path trunk = Path()
      ..moveTo(w * 0.05, ground + 2)
      ..cubicTo(
        w * 0.1,
        ground - h * 0.25,
        w * 0.08,
        h * 0.32,
        w * 0.14,
        h * 0.2,
      )
      ..lineTo(w * 0.2, h * 0.22)
      ..cubicTo(
        w * 0.15,
        h * 0.4,
        w * 0.19,
        ground - h * 0.2,
        w * 0.21,
        ground + 2,
      )
      ..close();
    canvas.drawPath(trunk, dark);
    // A long branch over the storyteller.
    final Path branch = Path()
      ..moveTo(w * 0.15, h * 0.22)
      ..quadraticBezierTo(w * 0.3, h * 0.16, w * 0.46, h * 0.21)
      ..lineTo(w * 0.46, h * 0.24)
      ..quadraticBezierTo(w * 0.3, h * 0.2, w * 0.17, h * 0.27)
      ..close();
    canvas.drawPath(branch, dark);
    // The crown: overlapping leafy clouds.
    final math.Random r = math.Random(3);
    for (int i = 0; i < 22; i++) {
      final double x = -w * 0.04 + r.nextDouble() * w * 0.52;
      final double y = -h * 0.02 + r.nextDouble() * h * 0.2;
      canvas.drawCircle(Offset(x, y), h * (0.06 + r.nextDouble() * 0.06), dark);
    }
    // Hanging roots, swaying a little.
    final Paint root = Paint()
      ..color = _silhouette
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 9; i++) {
      final double x = w * (0.08 + i * 0.045);
      final double top = h * (0.18 + (i % 3) * 0.02);
      final double len = h * (0.2 + (i % 4) * 0.08);
      final double sway = _s(1, i / 9) * 2.5;
      canvas.drawPath(
        Path()
          ..moveTo(x, top)
          ..quadraticBezierTo(
            x + sway,
            top + len / 2,
            x + sway * 1.6,
            top + len,
          ),
        root,
      );
    }
  }

  void _lantern(Canvas canvas, Offset hook, double h) {
    final double swing = _s(1) * 0.12;
    canvas.save();
    canvas.translate(hook.dx, hook.dy - h * 0.12);
    canvas.rotate(swing);
    final Paint line = Paint()
      ..color = _silhouette
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset.zero, Offset(0, h * 0.08), line);
    final Offset body = Offset(0, h * 0.12);
    canvas.drawCircle(
      body,
      h * 0.12,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFD27A).withValues(alpha: 0.5 + 0.08 * _s(7)),
            const Color(0xFFFFD27A).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: body, radius: h * 0.12)),
    );
    final RRect glass = RRect.fromRectAndRadius(
      Rect.fromCenter(center: body, width: h * 0.045, height: h * 0.06),
      Radius.circular(h * 0.012),
    );
    canvas.drawRRect(glass, Paint()..color = const Color(0xFFFFE3A0));
    canvas.drawRect(
      Rect.fromCenter(
        center: body.translate(0, -h * 0.036),
        width: h * 0.05,
        height: h * 0.012,
      ),
      Paint()..color = const Color(0xFF5A3A2A),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: body.translate(0, h * 0.036),
        width: h * 0.05,
        height: h * 0.012,
      ),
      Paint()..color = const Color(0xFF5A3A2A),
    );
    canvas.restore();
  }

  /// The storyteller on a cot: a turban, a raised hand that moves as the
  /// tale goes on.
  void _storyteller(Canvas canvas, Offset seat, double h) {
    final double u = h * 0.012;
    // The cot (khatlo): a frame with woven lines.
    final Paint wood = Paint()..color = const Color(0xFF6B4A35);
    canvas.drawRect(
      Rect.fromLTWH(seat.dx - u * 9, seat.dy - u * 1.4, u * 18, u * 1.4),
      wood,
    );
    for (final double x in <double>[-8.4, 7.4]) {
      canvas.drawRect(Rect.fromLTWH(seat.dx + x * u, seat.dy, u, u * 4), wood);
    }
    final Paint weave = Paint()
      ..color = const Color(0xFFC9A27A)
      ..strokeWidth = 0.8;
    for (int i = 0; i < 8; i++) {
      final double x = seat.dx - u * 8 + i * u * 2.2;
      canvas.drawLine(
        Offset(x, seat.dy - u * 1.2),
        Offset(x + u * 1.5, seat.dy - u * 0.2),
        weave,
      );
    }
    final Paint body = Paint()..color = const Color(0xFF2E2030);
    // Seated body, cross-legged.
    final Path torso = Path()
      ..moveTo(seat.dx - u * 5, seat.dy - u * 1.4)
      ..quadraticBezierTo(
        seat.dx - u * 4.5,
        seat.dy - u * 10,
        seat.dx,
        seat.dy - u * 11,
      )
      ..quadraticBezierTo(
        seat.dx + u * 4.5,
        seat.dy - u * 10,
        seat.dx + u * 5,
        seat.dy - u * 1.4,
      )
      ..close();
    canvas.drawPath(torso, body);
    // A white kediyu catches the firelight.
    canvas.drawPath(
      Path()
        ..moveTo(seat.dx + u * 0.5, seat.dy - u * 10.6)
        ..quadraticBezierTo(
          seat.dx + u * 4.3,
          seat.dy - u * 9.6,
          seat.dx + u * 4.8,
          seat.dy - u * 1.6,
        )
        ..lineTo(seat.dx + u * 1.5, seat.dy - u * 1.6)
        ..close(),
      Paint()..color = const Color(0xFFE9D8C0).withValues(alpha: 0.55),
    );
    // Head and turban (paghadi) in red with a gold band.
    final Offset head = Offset(seat.dx, seat.dy - u * 13);
    canvas.drawCircle(head, u * 2.2, body);
    canvas.drawOval(
      Rect.fromCenter(
        center: head.translate(0, -u * 1.6),
        width: u * 6,
        height: u * 3.2,
      ),
      Paint()..color = AppColors.maroon,
    );
    canvas.drawLine(
      head.translate(-u * 2.8, -u * 1.2),
      head.translate(u * 2.8, -u * 1.2),
      Paint()
        ..color = AppColors.gold
        ..strokeWidth = u * 0.6,
    );
    // A tail of the turban cloth.
    canvas.drawPath(
      Path()
        ..moveTo(head.dx - u * 2.6, head.dy - u * 1)
        ..quadraticBezierTo(
          head.dx - u * 4.2,
          head.dy + u * 1.5,
          head.dx - u * 3.4,
          head.dy + u * 3.5,
        )
        ..lineTo(head.dx - u * 2.6, head.dy + u * 3.4)
        ..quadraticBezierTo(
          head.dx - u * 3.2,
          head.dy + u * 1,
          head.dx - u * 2,
          head.dy - u * 0.5,
        )
        ..close(),
      Paint()..color = AppColors.maroon,
    );
    // The raised telling hand.
    final double lift = _s(2) * u * 1.2;
    final Paint arm = Paint()
      ..color = const Color(0xFF2E2030)
      ..strokeWidth = u * 1.6
      ..strokeCap = StrokeCap.round;
    final Offset shoulder = Offset(seat.dx + u * 3.6, seat.dy - u * 8.5);
    final Offset elbow = Offset(seat.dx + u * 7, seat.dy - u * 6.5);
    final Offset hand = Offset(seat.dx + u * 8.8, seat.dy - u * 10.5 + lift);
    canvas.drawLine(shoulder, elbow, arm);
    canvas.drawLine(elbow, hand, arm);
    canvas.drawCircle(hand, u * 1.1, Paint()..color = const Color(0xFF3A2A36));
  }

  void _listeners(Canvas canvas, double w, double h, double ground) {
    final double u = h * 0.012;
    final Paint p = Paint()..color = _silhouette;
    // A woman in an odhni, a child and an old man, facing the storyteller.
    void sitter(Offset at, double scale, {bool odhni = false, Color? cloth}) {
      final double s = u * scale;
      final Path back = Path()
        ..moveTo(at.dx - s * 4.5, at.dy)
        ..quadraticBezierTo(
          at.dx - s * 4.5,
          at.dy - s * 8,
          at.dx,
          at.dy - s * 9,
        )
        ..quadraticBezierTo(
          at.dx + s * 4.5,
          at.dy - s * 8,
          at.dx + s * 4.8,
          at.dy,
        )
        ..close();
      canvas.drawPath(back, p);
      final Offset head = Offset(at.dx - s * 0.4, at.dy - s * 10.6);
      canvas.drawCircle(head, s * 2, p);
      if (odhni) {
        // The odhni falls from the head down the back.
        canvas.drawPath(
          Path()
            ..moveTo(head.dx - s * 2.4, head.dy - s * 0.5)
            ..quadraticBezierTo(
              head.dx + s * 3.2,
              head.dy - s * 3.2,
              head.dx + s * 3,
              head.dy + s * 1,
            )
            ..quadraticBezierTo(
              head.dx + s * 5.5,
              at.dy - s * 5,
              at.dx + s * 5,
              at.dy - s * 0.3,
            )
            ..lineTo(at.dx + s * 2.5, at.dy - s * 0.3)
            ..quadraticBezierTo(
              head.dx + s * 2,
              head.dy + s * 4,
              head.dx - s * 2.4,
              head.dy - s * 0.5,
            )
            ..close(),
          Paint()..color = cloth ?? AppColors.maroon,
        );
        // Mirror work catching the fire.
        for (int i = 0; i < 4; i++) {
          final double tw = 0.5 + 0.5 * _s(3, i * 0.21);
          canvas.drawCircle(
            Offset(head.dx + s * (2.8 + i * 0.5), head.dy + s * (1 + i * 2)),
            s * 0.35,
            Paint()
              ..color = const Color(0xFFFFE6A8)
                  .withValues(alpha: 0.4 + 0.5 * tw),
          );
        }
      }
    }

    sitter(Offset(w * 0.66, ground + h * 0.12), 1.0, odhni: true);
    sitter(
      Offset(w * 0.76, ground + h * 0.14),
      0.7,
      odhni: true,
      cloth: AppColors.green,
    );
    sitter(Offset(w * 0.88, ground + h * 0.12), 1.05);
  }

  void _flames(Canvas canvas, Offset base, double h) {
    // Logs.
    final Paint log = Paint()
      ..color = const Color(0xFF4A2E22)
      ..strokeWidth = h * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      base.translate(-h * 0.06, h * 0.012),
      base.translate(h * 0.06, -h * 0.006),
      log,
    );
    canvas.drawLine(
      base.translate(-h * 0.06, -h * 0.006),
      base.translate(h * 0.06, h * 0.012),
      log,
    );
    for (int i = 0; i < 3; i++) {
      final double flick = _s(5 + i * 1.7, i * 0.3);
      final double fh = h * (0.17 - i * 0.04) * (1 + 0.12 * flick);
      final double fw = h * (0.06 - i * 0.012);
      final Path flame = Path()
        ..moveTo(base.dx - fw, base.dy)
        ..quadraticBezierTo(
          base.dx - fw * 0.9,
          base.dy - fh * 0.6,
          base.dx + flick * fw * 0.3,
          base.dy - fh,
        )
        ..quadraticBezierTo(
          base.dx + fw * 0.9,
          base.dy - fh * 0.6,
          base.dx + fw,
          base.dy,
        )
        ..close();
      canvas.drawPath(
        flame,
        Paint()
          ..color = <Color>[
            const Color(0xFFE2572C),
            const Color(0xFFFF9A3C),
            const Color(0xFFFFE08A),
          ][i],
      );
    }
  }

  void _sparks(Canvas canvas, Offset base, double h) {
    final math.Random r = math.Random(11);
    for (int i = 0; i < 9; i++) {
      final double phase = r.nextDouble();
      final double life = (t * 3 + phase) % 1;
      final double drift = math.sin((life + phase) * math.pi * 2) * h * 0.04;
      final Offset p = base.translate(
        drift + (r.nextDouble() - 0.5) * h * 0.06,
        -h * 0.12 - life * h * 0.42,
      );
      canvas.drawCircle(
        p,
        1.4 * (1 - life) + 0.4,
        Paint()
          ..color = const Color(0xFFFFC46B).withValues(alpha: (1 - life) * 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(_VartaPainter old) => old.t != t;
}

/// A pothi wrapped in cloth, tied with a string: a book of tales on the
/// shelf. The cloth's colour comes from the book's place in the shelf.
class GSPothiCover extends StatelessWidget {
  const GSPothiCover({
    super.key,
    required this.title,
    required this.index,
    this.subtitle,
    this.width = 132,
    this.height = 176,
  });

  final String title;
  final String? subtitle;
  final int index;
  final double width;
  final double height;

  static const List<Color> cloths = <Color>[
    AppColors.maroon,
    Color(0xFF1F5A5A),
    Color(0xFF7A3E1D),
    AppColors.blue,
    Color(0xFF5A2E5E),
    AppColors.green,
  ];

  @override
  Widget build(BuildContext context) {
    final Color cloth = cloths[index % cloths.length];
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PothiCoverPainter(cloth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            width * 0.14,
            height * 0.2,
            width * 0.14,
            height * 0.16,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heritageH3.copyWith(
                  color: AppColors.lightGold,
                  height: 1.25,
                  fontSize: 15,
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.lightGold.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PothiCoverPainter extends CustomPainter {
  const _PothiCoverPainter(this.cloth);

  final Color cloth;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final RRect outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(10),
    );
    canvas.drawShadow(Path()..addRRect(outer), Colors.black, 3, false);
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.lerp(cloth, Colors.white, 0.08)!,
            Color.lerp(cloth, Colors.black, 0.25)!,
          ],
        ).createShader(Offset.zero & size),
    );
    // A gold zari border.
    final Paint zari = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(outer.deflate(6), zari);
    canvas.drawRRect(outer.deflate(10), zari..strokeWidth = 0.8);
    // Small diamonds along the top and bottom border.
    final Paint dot = Paint()..color = AppColors.gold;
    for (double x = 18; x < w - 12; x += 12) {
      for (final double y in <double>[14, h - 14]) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y - 2.5)
            ..lineTo(x + 2.5, y)
            ..lineTo(x, y + 2.5)
            ..lineTo(x - 2.5, y)
            ..close(),
          dot,
        );
      }
    }
    // The string, wound round and tied with a bead.
    final Paint string = Paint()
      ..color = const Color(0xFFF2D58A)
      ..strokeWidth = 1.6;
    canvas.drawLine(Offset(0, h * 0.62), Offset(w, h * 0.58), string);
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.585),
      3.4,
      Paint()..color = AppColors.terracotta,
    );
    canvas.drawLine(
      Offset(w * 0.78, h * 0.585),
      Offset(w * 0.86, h * 0.72),
      string..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_PothiCoverPainter old) => old.cloth != cloth;
}

/// A person's seal: a round of the colour of what they're remembered for,
/// with the first letter of their name. Drawn instead of a portrait, which
/// the app never invents.
class GSPersonSeal extends StatelessWidget {
  const GSPersonSeal({super.key, required this.entry, this.size = 64});

  final PsEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final PsRole? role = entry.info.roles.firstOrNull;
    final Color ink = role == null ? AppColors.maroon : roleColour(role);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _PersonSealPainter(ink, legend: entry.info.legend),
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(top: size * 0.04),
              child: Text(
                entry.initial,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: AppFontFamilies.serifGujarati,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.36,
                  height: 1.1,
                  color: ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonSealPainter extends CustomPainter {
  const _PersonSealPainter(this.ink, {required this.legend});

  final Color ink;

  /// Figures of legend get a ring of flames instead of petals.
  final bool legend;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    canvas.drawCircle(
      c,
      r * 0.98,
      Paint()..color = Color.lerp(ink, Colors.white, 0.88)!,
    );
    final Paint line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.05;
    canvas.drawCircle(c, r * 0.94, line);
    canvas.drawCircle(c, r * 0.66, line..strokeWidth = r * 0.03);
    const int n = 12;
    final Paint fill = Paint()..color = ink.withValues(alpha: 0.75);
    for (int i = 0; i < n; i++) {
      final double a = i * 2 * math.pi / n;
      final Offset p = c + Offset(math.cos(a), math.sin(a)) * r * 0.8;
      if (legend) {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(a + math.pi / 2);
        canvas.drawPath(
          Path()
            ..moveTo(0, -r * 0.1)
            ..quadraticBezierTo(r * 0.06, 0, 0, r * 0.07)
            ..quadraticBezierTo(-r * 0.06, 0, 0, -r * 0.1)
            ..close(),
          fill,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(p, r * 0.055, fill);
      }
    }
  }

  @override
  bool shouldRepaint(_PersonSealPainter old) =>
      old.ink != ink || old.legend != legend;
}

/// The colour of each role, used on seals and tiles.
Color roleColour(PsRole r) => switch (r) {
  PsRole.freedom => const Color(0xFFB5541C),
  PsRole.leader => AppColors.blue,
  PsRole.saint => const Color(0xFFC77A12),
  PsRole.ruler => const Color(0xFF6A2C70),
  PsRole.hero => AppColors.maroon,
  PsRole.reformer => const Color(0xFF2F7D6D),
  PsRole.science => const Color(0xFF1F5F8B),
  PsRole.business => const Color(0xFF7A5C1E),
  PsRole.arts => const Color(0xFFA23E6B),
  PsRole.music => const Color(0xFF8C4B2A),
  PsRole.film => const Color(0xFF4B4E8C),
  PsRole.sports => AppColors.green,
  PsRole.writer => const Color(0xFF5B3A29),
};

IconData roleIcon(PsRole r) => switch (r) {
  PsRole.freedom => Icons.flag_outlined,
  PsRole.leader => Icons.account_balance_outlined,
  PsRole.saint => Icons.self_improvement,
  PsRole.ruler => Icons.castle_outlined,
  PsRole.hero => Icons.shield_outlined,
  PsRole.reformer => Icons.diversity_3_outlined,
  PsRole.science => Icons.rocket_launch_outlined,
  PsRole.business => Icons.factory_outlined,
  PsRole.arts => Icons.palette_outlined,
  PsRole.music => Icons.music_note_outlined,
  PsRole.film => Icons.theaters_outlined,
  PsRole.sports => Icons.sports_cricket_outlined,
  PsRole.writer => Icons.history_edu_outlined,
};
