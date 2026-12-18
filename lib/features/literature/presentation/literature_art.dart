import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/literature_info.dart';
import '../domain/literature.dart';
import 'literature_presentation.dart';

const Color _night = Color(0xFF1C1F3A);
const Color _dusk = Color(0xFF34264A);
const Color _wood = Color(0xFF7A4A26);
const Color _woodDark = Color(0xFF4E2D15);
const Color _page = Color(0xFFF7EBCF);
const Color _pageShade = Color(0xFFE4D2AC);
const Color _flame = Color(0xFFFFC34D);

/// Letters that rise from the open book. Vowels and consonants from across
/// the varnamala.
const List<String> _risingLetters = <String>[
  'ક',
  'અ',
  'ગ',
  'મ',
  'સ',
  'ર',
  'ન',
  'શ',
  'ભ',
  'ઋ',
];

/// The hero of the literature page: an open book on a carved folding stand
/// by lamplight, under a latticed window. A page turns now and then, the
/// lamp flickers, a peacock-feather pen sways in its inkpot and letters rise
/// from the pages like sparks. Still when animations are off.
class GSPothiScene extends StatefulWidget {
  const GSPothiScene({super.key, this.animate = true});

  final bool animate;

  @override
  State<GSPothiScene> createState() => _GSPothiSceneState();
}

class _GSPothiSceneState extends State<GSPothiScene>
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
  void didUpdateWidget(GSPothiScene old) {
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
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (BuildContext context, _) => CustomPaint(
            painter: _PothiPainter(_c.value),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _PothiPainter extends CustomPainter {
  _PothiPainter(this.t);

  /// 0..1 over twelve seconds.
  final double t;

  static final Map<String, TextPainter> _letters = <String, TextPainter>{};

  static TextPainter _letter(String s, double size) {
    final String key = '$s@${size.round()}';
    return _letters[key] ??= TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: AppFontFamilies.serifGujarati,
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFFFE3A3),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_night, _dusk],
        ).createShader(all),
    );
    _window(canvas, Offset(w * 0.5, h * 0.06), w * 0.34, h * 0.56);
    final Offset lamp = Offset(w * 0.2, h * 0.7);
    final double flicker =
        1 +
        0.07 * math.sin(t * math.pi * 2 * 23) +
        0.04 * math.sin(t * math.pi * 2 * 37);
    // Lamplight over everything.
    canvas.drawCircle(
      lamp,
      h * 0.75,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            _flame.withValues(alpha: 0.30 * flicker),
            _flame.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: lamp, radius: h * 0.75)),
    );
    _floor(canvas, size);
    final Offset spine = Offset(w * 0.5, h * 0.62);
    final double pageW = math.min(w * 0.2, h * 0.5);
    _stand(canvas, spine, pageW, h);
    _book(canvas, spine, pageW, h);
    _rising(canvas, spine, pageW, h);
    _diya(canvas, lamp, h, flicker);
    _inkpot(canvas, Offset(w * 0.8, h * 0.78), h);
  }

  /// An arched window with a lattice, moonlight behind it.
  void _window(Canvas canvas, Offset top, double ww, double wh) {
    final Path arch = Path()
      ..moveTo(top.dx - ww / 2, top.dy + wh)
      ..lineTo(top.dx - ww / 2, top.dy + ww * 0.42)
      ..quadraticBezierTo(top.dx - ww / 2, top.dy, top.dx, top.dy)
      ..quadraticBezierTo(
        top.dx + ww / 2,
        top.dy,
        top.dx + ww / 2,
        top.dy + ww * 0.42,
      )
      ..lineTo(top.dx + ww / 2, top.dy + wh)
      ..close();
    canvas.drawPath(arch, Paint()..color = const Color(0xFF3E3A66));
    canvas.save();
    canvas.clipPath(arch);
    final Offset moon = Offset(top.dx + ww * 0.18, top.dy + wh * 0.3);
    canvas.drawCircle(
      moon,
      ww * 0.12,
      Paint()..color = const Color(0xFFF3E6C4).withValues(alpha: 0.85),
    );
    final Paint lattice = Paint()
      ..color = const Color(0xFF231F3C)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final double step = ww / 7;
    for (double d = -wh; d < ww + wh; d += step) {
      canvas.drawLine(
        Offset(top.dx - ww / 2 + d, top.dy),
        Offset(top.dx - ww / 2 + d - wh, top.dy + wh),
        lattice,
      );
      canvas.drawLine(
        Offset(top.dx - ww / 2 + d - wh, top.dy),
        Offset(top.dx - ww / 2 + d, top.dy + wh),
        lattice,
      );
    }
    canvas.restore();
    canvas.drawPath(
      arch,
      Paint()
        ..color = AppColors.gold.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  /// A rug with rows of tie-dye dots.
  void _floor(Canvas canvas, Size size) {
    final double top = size.height * 0.8;
    final Rect rug = Rect.fromLTRB(0, top, size.width, size.height);
    canvas.drawRect(rug, Paint()..color = const Color(0xFF6E1A26));
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, top + 3),
      Paint()..color = AppColors.gold.withValues(alpha: 0.8),
    );
    final Paint dot = Paint()
      ..color = const Color(0xFFF2D08A).withValues(alpha: 0.7);
    for (double y = top + 10; y < size.height; y += 10) {
      final double shift = ((y - top) ~/ 10).isEven ? 0 : 7;
      for (double x = shift; x < size.width; x += 14) {
        canvas.drawCircle(Offset(x, y), 1.3, dot);
      }
    }
  }

  /// A folding wooden book stand: two crossed boards.
  void _stand(Canvas canvas, Offset spine, double pageW, double h) {
    final double foot = h * 0.94;
    final Paint wood = Paint()..color = _wood;
    final Paint dark = Paint()..color = _woodDark;
    Path board(double fromX, double toX) => Path()
      ..moveTo(spine.dx + fromX - 5, spine.dy + 6)
      ..lineTo(spine.dx + fromX + 5, spine.dy + 6)
      ..lineTo(spine.dx + toX + 6, foot)
      ..lineTo(spine.dx + toX - 6, foot)
      ..close();
    canvas.drawPath(board(-pageW * 0.75, pageW * 0.5), dark);
    canvas.drawPath(board(pageW * 0.75, -pageW * 0.5), wood);
    // Carved notches on the front board.
    final Paint notch = Paint()
      ..color = _woodDark
      ..strokeWidth = 1.2;
    for (int i = 1; i < 5; i++) {
      final double f = i / 5;
      final Offset a = Offset.lerp(
        Offset(spine.dx + pageW * 0.75, spine.dy + 6),
        Offset(spine.dx - pageW * 0.5, foot),
        f,
      )!;
      canvas.drawLine(a.translate(-4, 0), a.translate(4, 0), notch);
    }
  }

  /// The open book; one page turns between 55% and 75% of the cycle.
  void _book(Canvas canvas, Offset spine, double pageW, double h) {
    final double pageH = pageW * 0.78;
    Path page(double dir, double width, double lift) {
      final double x = spine.dx + dir * width;
      return Path()
        ..moveTo(spine.dx, spine.dy)
        ..quadraticBezierTo(
          spine.dx + dir * width * 0.5,
          spine.dy - pageH * 0.12 - lift,
          x,
          spine.dy - pageH * 0.02 - lift,
        )
        ..lineTo(x, spine.dy - pageH - lift)
        ..quadraticBezierTo(
          spine.dx + dir * width * 0.5,
          spine.dy - pageH * 1.1 - lift,
          spine.dx,
          spine.dy - pageH,
        )
        ..close();
    }

    // Cover behind the pages.
    canvas.drawPath(
      Path()
        ..moveTo(spine.dx - pageW - 4, spine.dy - 2)
        ..lineTo(spine.dx + pageW + 4, spine.dy - 2)
        ..lineTo(spine.dx + pageW + 4, spine.dy - pageH - 6)
        ..lineTo(spine.dx - pageW - 4, spine.dy - pageH - 6)
        ..close(),
      Paint()..color = AppColors.maroon,
    );
    for (final double dir in <double>[-1, 1]) {
      final Path p = page(dir, pageW, 0);
      canvas.drawPath(p, Paint()..color = _page);
      canvas.drawPath(
        p,
        Paint()
          ..color = _pageShade
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      _textLines(canvas, spine, dir, pageW, pageH);
    }
    // The ribbon.
    canvas.drawRect(
      Rect.fromLTWH(spine.dx - 2, spine.dy - 4, 4, h * 0.12),
      Paint()..color = const Color(0xFFC0392B),
    );
    final double turn = ((t - 0.55) / 0.2).clamp(0.0, 1.0);
    if (turn > 0 && turn < 1) {
      final double angle = turn * math.pi;
      final double width = pageW * math.cos(angle);
      final double lift = math.sin(angle) * pageH * 0.18;
      final Path p = page(width >= 0 ? 1 : -1, width.abs(), lift);
      canvas.drawPath(
        p,
        Paint()..color = Color.lerp(_page, _pageShade, math.sin(angle) * 0.7)!,
      );
    }
  }

  /// Lines of writing on a page, as short ink strokes.
  void _textLines(
    Canvas canvas,
    Offset spine,
    double dir,
    double pageW,
    double pageH,
  ) {
    final Paint ink = Paint()
      ..color = const Color(0xFF5B4636).withValues(alpha: 0.55)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 6; i++) {
      final double y = spine.dy - pageH * 0.82 + i * pageH * 0.13;
      final double inner = spine.dx + dir * pageW * 0.12;
      final double outer =
          spine.dx + dir * pageW * (0.86 - (i * 37 % 5) * 0.06);
      canvas.drawLine(Offset(inner, y), Offset(outer, y), ink);
    }
  }

  /// Letters drifting up from the book and fading.
  void _rising(Canvas canvas, Offset spine, double pageW, double h) {
    for (int i = 0; i < 7; i++) {
      final double life = (t * 3 + i / 7) % 1.0;
      final String s =
          _risingLetters[(i + (t * 3).floor() * 3) % _risingLetters.length];
      final double y = spine.dy - pageW * 0.85 - life * h * 0.42;
      final double x =
          spine.dx +
          (i - 3) * pageW * 0.22 +
          math.sin((life + i) * math.pi * 2) * 8;
      final double alpha = math.sin(life * math.pi).clamp(0.0, 1.0);
      final TextPainter tp = _letter(s, 13 + (i % 3) * 3.0);
      canvas.saveLayer(
        Rect.fromLTWH(x - 20, y - 20, 40, 40),
        Paint()..color = Colors.white.withValues(alpha: alpha * 0.9),
      );
      tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
      canvas.restore();
    }
  }

  /// A clay lamp on a brass plate.
  void _diya(Canvas canvas, Offset at, double h, double flicker) {
    final double s = h * 0.07;
    canvas.drawOval(
      Rect.fromCenter(
        center: at.translate(0, s * 1.1),
        width: s * 4,
        height: s * 0.9,
      ),
      Paint()..color = AppColors.gold,
    );
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - s * 1.5, at.dy)
        ..quadraticBezierTo(at.dx, at.dy + s * 1.6, at.dx + s * 1.5, at.dy)
        ..quadraticBezierTo(
          at.dx + s * 1.9,
          at.dy - s * 0.3,
          at.dx + s * 2.0,
          at.dy - s * 0.4,
        )
        ..lineTo(at.dx - s * 1.5, at.dy)
        ..close(),
      Paint()..color = AppColors.terracotta,
    );
    final Offset wick = at.translate(s * 1.7, -s * 0.5);
    final double sway = math.sin(t * math.pi * 2 * 11) * s * 0.12;
    final double fh = s * 1.6 * flicker;
    canvas.drawCircle(
      wick.translate(0, -fh * 0.5),
      fh * 1.1,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                _flame.withValues(alpha: 0.55),
                _flame.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: wick.translate(0, -fh * 0.5),
                radius: fh * 1.1,
              ),
            ),
    );
    final Path flame = Path()
      ..moveTo(wick.dx - s * 0.35, wick.dy)
      ..quadraticBezierTo(
        wick.dx - s * 0.4,
        wick.dy - fh * 0.6,
        wick.dx + sway,
        wick.dy - fh,
      )
      ..quadraticBezierTo(
        wick.dx + s * 0.4,
        wick.dy - fh * 0.6,
        wick.dx + s * 0.35,
        wick.dy,
      )
      ..close();
    canvas.drawPath(flame, Paint()..color = _flame);
    canvas.drawPath(
      Path()
        ..moveTo(wick.dx - s * 0.15, wick.dy)
        ..quadraticBezierTo(
          wick.dx,
          wick.dy - fh * 0.55,
          wick.dx + s * 0.15,
          wick.dy,
        )
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  /// An inkpot with a peacock-feather pen.
  void _inkpot(Canvas canvas, Offset at, double h) {
    final double s = h * 0.06;
    final double sway = math.sin(t * math.pi * 2 * 2) * 0.06;
    canvas.save();
    canvas.translate(at.dx, at.dy - s * 0.6);
    canvas.rotate(-0.35 + sway);
    final Paint quill = Paint()
      ..color = const Color(0xFFE9DFC6)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset.zero, Offset(0, -h * 0.5), quill);
    // Barbs along the shaft.
    final Paint barb = Paint()
      ..color = const Color(0xFF2E7D6B).withValues(alpha: 0.8)
      ..strokeWidth = 1;
    for (double y = -h * 0.2; y > -h * 0.46; y -= 3) {
      final double spread = s * 0.9 * math.sin((y / (-h * 0.5)) * math.pi);
      canvas.drawLine(Offset(0, y), Offset(-spread, y - 4), barb);
      canvas.drawLine(Offset(0, y), Offset(spread, y - 4), barb);
    }
    // The eye of the feather.
    final Offset eye = Offset(0, -h * 0.47);
    canvas.drawOval(
      Rect.fromCenter(center: eye, width: s * 1.5, height: s * 2),
      Paint()..color = const Color(0xFF1F8A70),
    );
    canvas.drawOval(
      Rect.fromCenter(center: eye.translate(0, 1), width: s, height: s * 1.35),
      Paint()..color = AppColors.gold,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: eye.translate(0, 2),
        width: s * 0.55,
        height: s * 0.8,
      ),
      Paint()..color = const Color(0xFF1B3F8B),
    );
    canvas.restore();
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - s, at.dy + s)
        ..quadraticBezierTo(
          at.dx - s * 1.3,
          at.dy - s * 0.4,
          at.dx - s * 0.5,
          at.dy - s * 0.6,
        )
        ..lineTo(at.dx + s * 0.5, at.dy - s * 0.6)
        ..quadraticBezierTo(
          at.dx + s * 1.3,
          at.dy - s * 0.4,
          at.dx + s,
          at.dy + s,
        )
        ..close(),
      Paint()..color = const Color(0xFF22252E),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: at.translate(0, -s * 0.65),
        width: s * 1.1,
        height: 3,
      ),
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(_PothiPainter old) => old.t != t;
}

/// A writer's seal: a lotus ring in the ink of their age around the first
/// letter of their name. Drawn instead of a portrait, which the app never
/// invents.
class GSWriterSeal extends StatelessWidget {
  const GSWriterSeal({super.key, required this.entry, this.size = 72});

  final LitEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color ink = inkOf(entry);
    final String name = (entry.info.penName ?? entry.title).gu.trim();
    final String letter = name.isEmpty ? '' : name.characters.first;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _SealPainter(ink),
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(top: size * 0.04),
              child: Text(
                letter,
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

class _SealPainter extends CustomPainter {
  const _SealPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = ink);
    // Lotus petals around the ring.
    final Paint petal = Paint()..color = AppColors.gold.withValues(alpha: 0.9);
    const int n = 16;
    for (int i = 0; i < n; i++) {
      final double a = i * math.pi * 2 / n;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      canvas.drawPath(
        Path()
          ..moveTo(0, -r * 0.7)
          ..quadraticBezierTo(r * 0.09, -r * 0.82, 0, -r * 0.94)
          ..quadraticBezierTo(-r * 0.09, -r * 0.82, 0, -r * 0.7)
          ..close(),
        petal,
      );
      canvas.restore();
    }
    canvas.drawCircle(c, r * 0.68, Paint()..color = AppColors.gold);
    canvas.drawCircle(c, r * 0.63, Paint()..color = AppColors.cream);
    canvas.drawCircle(
      c,
      r * 0.56,
      Paint()
        ..color = ink.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.ink != ink;
}

/// A book cover in the cloth of its form, with gold borders and corner
/// motifs; works older than 1850 are drawn as palm-leaf manuscripts wrapped
/// in red cloth.
class GSBookCover extends StatelessWidget {
  const GSBookCover({
    super.key,
    required this.entry,
    this.width = 120,
    this.showTitle = true,
  });

  final LitEntry entry;
  final double width;
  final bool showTitle;

  bool get _manuscript =>
      entry.era == LitEra.pragNarsinh ||
      entry.era == LitEra.bhakti ||
      (entry.info.year != null && entry.info.year! < 1850);

  @override
  Widget build(BuildContext context) {
    final double height = width * 1.42;
    final Color cloth = entry.info.form?.family.cloth ?? LitFamily.verse.cloth;
    final String title = entry.title.gu;
    final String? by = entry.info.author?.title.gu;
    final double scale = width / 120;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _manuscript
              ? const _PothiCoverPainter()
              : _BookPainter(cloth),
          child: !showTitle
              ? null
              : Padding(
                  padding: _manuscript
                      ? EdgeInsets.fromLTRB(
                          width * 0.26,
                          height * 0.35,
                          width * 0.26,
                          height * 0.35,
                        )
                      : EdgeInsets.fromLTRB(
                          width * 0.2,
                          height * 0.16,
                          width * 0.1,
                          height * 0.1,
                        ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Flexible(
                        child: _CoverTitle(
                          title: title,
                          maxLines: _manuscript ? 2 : 4,
                          style: TextStyle(
                            fontFamily: AppFontFamilies.serifGujarati,
                            fontWeight: FontWeight.w700,
                            fontSize: 14 * scale,
                            height: 1.35,
                            color: _manuscript
                                ? const Color(0xFF4A2A14)
                                : const Color(0xFFF7E3A1),
                          ),
                        ),
                      ),
                      if (by != null && !_manuscript) ...<Widget>[
                        SizedBox(height: 6 * scale),
                        Text(
                          by,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppFontFamilies.sansGujarati,
                            fontSize: 10 * scale,
                            height: 1.4,
                            color: const Color(0xFFF7E3A1)
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _BookPainter extends CustomPainter {
  const _BookPainter(this.cloth);

  final Color cloth;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect body = RRect.fromRectAndCorners(
      Offset.zero & size,
      topRight: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
      topLeft: const Radius.circular(2),
      bottomLeft: const Radius.circular(2),
    );
    canvas.drawShadow(Path()..addRRect(body), Colors.black, 3, false);
    canvas.drawRRect(body, Paint()..color = cloth);
    final double spine = size.width * 0.1;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, spine, size.height),
      Paint()..color = Color.lerp(cloth, Colors.black, 0.35)!,
    );
    canvas.drawLine(
      Offset(spine, 0),
      Offset(spine, size.height),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..strokeWidth = 1.5,
    );
    final Paint gold = Paint()
      ..color = const Color(0xFFD9B45A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final Rect frame = Rect.fromLTRB(
      spine + size.width * 0.06,
      size.height * 0.05,
      size.width * 0.94,
      size.height * 0.95,
    );
    canvas.drawRect(frame, gold);
    canvas.drawRect(frame.deflate(4), gold..strokeWidth = 0.7);
    // Corner buds.
    final Paint bud = Paint()..color = const Color(0xFFD9B45A);
    for (final Offset o in <Offset>[
      frame.topLeft,
      frame.topRight,
      frame.bottomLeft,
      frame.bottomRight,
    ]) {
      canvas.drawCircle(o, 3.2, bud);
    }
    // A small lotus above the title.
    final Offset top = Offset(frame.center.dx, frame.top + size.height * 0.07);
    for (int i = -1; i <= 1; i++) {
      canvas.save();
      canvas.translate(top.dx, top.dy);
      canvas.rotate(i * 0.55);
      canvas.drawPath(
        Path()
          ..moveTo(0, 4)
          ..quadraticBezierTo(4, -2, 0, -7)
          ..quadraticBezierTo(-4, -2, 0, 4)
          ..close(),
        bud,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BookPainter old) => old.cloth != cloth;
}

class _PothiCoverPainter extends CustomPainter {
  const _PothiCoverPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final RRect cloth = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );
    canvas.drawRRect(cloth, Paint()..color = const Color(0xFFA3202E));
    final Paint dot = Paint()
      ..color = const Color(0xFFF6D79A).withValues(alpha: 0.75);
    for (double y = 8; y < size.height; y += 11) {
      final double shift = (y ~/ 11).isEven ? 6 : 0;
      for (double x = 6 + shift; x < size.width; x += 12) {
        canvas.drawCircle(Offset(x, y), 1.4, dot);
      }
    }
    // Three palm leaves in a stack.
    final double lh = size.height * 0.3;
    final double top = size.height * 0.35;
    for (int i = 2; i >= 0; i--) {
      final RRect leaf = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.05 + i * 2,
          top + i * 3,
          size.width * 0.9,
          lh,
        ),
        Radius.circular(lh / 2.4),
      );
      canvas.drawRRect(
        leaf,
        Paint()
          ..color = Color.lerp(
            const Color(0xFFE9CF95),
            const Color(0xFFC6A462),
            i / 3,
          )!,
      );
    }
    final RRect face = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.05, top, size.width * 0.9, lh),
      Radius.circular(lh / 2.4),
    );
    canvas.drawRRect(
      face,
      Paint()
        ..color = const Color(0xFF8A6A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    // The two string holes and the string.
    final Paint hole = Paint()..color = const Color(0xFF6B4B26);
    final Paint string = Paint()
      ..color = const Color(0xFFC0392B)
      ..strokeWidth = 1.4;
    for (final double f in <double>[0.22, 0.78]) {
      final Offset o = Offset(size.width * f, top + lh / 2);
      canvas.drawLine(
        o.translate(0, -lh / 2 - 6),
        o.translate(0, lh / 2 + 6),
        string,
      );
      canvas.drawCircle(o, 2.4, hole);
    }
  }

  @override
  bool shouldRepaint(_PothiCoverPainter old) => false;
}

/// A cover title that never breaks inside a word: Gujarati has no hyphens,
/// so "ઓખાહરણ" split as "ઓખાહર / ણ" reads wrong. A title with no more words
/// than lines puts one word on each line and shrinks to fit; a longer one
/// wraps between words as usual.
class _CoverTitle extends StatelessWidget {
  const _CoverTitle({
    required this.title,
    required this.maxLines,
    required this.style,
  });

  final String title;
  final int maxLines;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final List<String> words = title.trim().split(RegExp(r'\s+'));
    if (words.length <= maxLines) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          words.join('\n'),
          textAlign: TextAlign.center,
          softWrap: false,
          style: style,
        ),
      );
    }
    return Text(
      title,
      textAlign: TextAlign.center,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
