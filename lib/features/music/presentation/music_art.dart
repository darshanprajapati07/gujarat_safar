import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/music.dart';

extension MusicTypePresentation on MusicType {
  String label(AppLocalizations l10n) => switch (this) {
    MusicType.garba => l10n.musicTypeGarba,
    MusicType.raas => l10n.musicTypeRaas,
    MusicType.bhajan => l10n.musicTypeBhajan,
    MusicType.prabhatiya => l10n.musicTypePrabhatiya,
    MusicType.lagnaGeet => l10n.musicTypeLagnaGeet,
    MusicType.halarda => l10n.musicTypeHalarda,
    MusicType.dayro => l10n.musicTypeDayro,
    MusicType.lokgeet => l10n.musicTypeLokgeet,
    MusicType.duhaChhand => l10n.musicTypeDuhaChhand,
    MusicType.sugamSangeet => l10n.musicTypeSugamSangeet,
    MusicType.instrumental => l10n.musicTypeInstrumental,
    MusicType.other => l10n.musicTypeOther,
  };

  /// Cloth colour of covers and the player. Dark enough for white text.
  Color get color => switch (this) {
    MusicType.garba => const Color(0xFFA82B22),
    MusicType.raas => const Color(0xFFB4530F),
    MusicType.bhajan => const Color(0xFF8A5A12),
    MusicType.prabhatiya => const Color(0xFFA8551B),
    MusicType.lagnaGeet => const Color(0xFF9C1F4B),
    MusicType.halarda => MotifColors.indigo,
    MusicType.dayro => const Color(0xFF8C4526),
    MusicType.lokgeet => MotifColors.peacock,
    MusicType.duhaChhand => const Color(0xFF5B3A6B),
    MusicType.sugamSangeet => const Color(0xFF1F5C73),
    MusicType.instrumental => const Color(0xFF3E5F4A),
    MusicType.other => AppColors.maroon,
  };

  CraftPattern get pattern => switch (this) {
    MusicType.garba || MusicType.raas => CraftPattern.bandhani,
    MusicType.lagnaGeet || MusicType.sugamSangeet => CraftPattern.patola,
    MusicType.bhajan || MusicType.prabhatiya => CraftPattern.kairi,
    MusicType.halarda || MusicType.duhaChhand => CraftPattern.ajrakh,
    MusicType.dayro || MusicType.lokgeet => CraftPattern.lippan,
    MusicType.instrumental || MusicType.other => CraftPattern.sankheda,
  };
}

extension MusicOccasionPresentation on MusicOccasion {
  String label(AppLocalizations l10n) => switch (this) {
    MusicOccasion.navratri => l10n.musicOccasionNavratri,
    MusicOccasion.wedding => l10n.musicOccasionWedding,
    MusicOccasion.uttarayan => l10n.musicOccasionUttarayan,
    MusicOccasion.holi => l10n.musicOccasionHoli,
    MusicOccasion.janmashtami => l10n.musicOccasionJanmashtami,
    MusicOccasion.morning => l10n.musicOccasionMorning,
    MusicOccasion.evening => l10n.musicOccasionEvening,
    MusicOccasion.bedtime => l10n.musicOccasionBedtime,
  };
}

/// An embroidered rosette on coloured cloth: the cover of a song without a
/// photo. Each [seed] gives its own petals, so songs are easy to tell apart.
class RosettePainter extends CustomPainter {
  const RosettePainter({required this.color, required this.seed});

  final Color color;
  final int seed;

  static const List<Color> _threads = <Color>[
    MotifColors.haldi,
    MotifColors.marigold,
    MotifColors.lippanWhite,
    MotifColors.mirror,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            Color.lerp(color, Colors.white, 0.14)!,
            Color.lerp(color, Colors.black, 0.22)!,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.4)),
    );
    final int petals = 8 + (seed % 4) * 2;
    final Color a = _threads[seed % 4];
    final Color b = _threads[(seed ~/ 4 + 1 + seed % 4) % 4];
    final double plump = 0.10 + (seed ~/ 16 % 3) * 0.03;

    // Two rings of petals.
    for (final (double inner, double outer, Color thread, double turn)
        in <(double, double, Color, double)>[
          (0.46, 0.80, a, 0),
          (0.24, 0.50, b, math.pi / petals),
        ]) {
      final Paint fill = Paint()..color = thread.withValues(alpha: 0.9);
      for (int i = 0; i < petals; i++) {
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..rotate(2 * math.pi * i / petals + turn);
        final double w = r * plump;
        final Path p = Path()
          ..moveTo(0, -r * inner)
          ..quadraticBezierTo(w, -r * (inner + outer) / 2, 0, -r * outer)
          ..quadraticBezierTo(-w, -r * (inner + outer) / 2, 0, -r * inner);
        canvas
          ..drawPath(p, fill)
          ..restore();
      }
    }
    // Stitched dots round the edge.
    final Paint dot = Paint()..color = a.withValues(alpha: 0.75);
    for (int i = 0; i < petals * 2; i++) {
      final double t = math.pi * i / petals;
      canvas.drawCircle(
        c + Offset(math.cos(t), math.sin(t)) * r * 0.9,
        r * 0.028,
        dot,
      );
    }
    AbhlaPainter.paintMirror(canvas, c, r * 0.15, ring: b);
  }

  @override
  bool shouldRepaint(RosettePainter old) =>
      old.color != color || old.seed != seed;
}

/// Same for every run, unlike [String.hashCode].
int musicSeed(String id) =>
    id.codeUnits.fold(7, (int h, int c) => (h * 31 + c) & 0xFFFFFF);

/// A square cover: the photo, or the song's own rosette.
class MusicCover extends StatelessWidget {
  const MusicCover({
    super.key,
    required this.id,
    required this.color,
    required this.size,
    this.imageUrl,
    this.circle = false,
  });

  MusicCover.track(Track t, {super.key, required this.size})
    : id = t.id,
      color = t.type.color,
      imageUrl = t.imageUrl,
      circle = false;

  MusicCover.singer(Singer s, {super.key, required this.size})
    : id = s.id,
      color = AppColors.terracotta,
      imageUrl = s.photoUrl,
      circle = true;

  final String id;
  final Color color;
  final double size;
  final String? imageUrl;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final Widget art = RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: RosettePainter(color: color, seed: musicSeed(id)),
      ),
    );
    final String? url = imageUrl;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: circle
            ? BorderRadius.circular(size / 2)
            : size < 80
            ? AppRadius.smallBorder
            : AppRadius.imageBorder,
        child: SizedBox.square(
          dimension: size,
          child: url == null
              ? art
              : GSNetworkImage(
                  url: url,
                  width: size,
                  height: size,
                  decodeWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  placeholder: art,
                ),
        ),
      ),
    );
  }
}

/// The player's disc: the song's cover inside a ring of mirror work, with a
/// garba circle of dancers' lamps around it that light up as the song goes.
///
/// The disc turns while the song plays. It stays still for prayer songs and
/// when the user has turned animations off.
class MusicDisc extends StatefulWidget {
  const MusicDisc({
    super.key,
    required this.track,
    required this.size,
    required this.playing,
    this.progress,
  });

  final Track track;
  final double size;
  final bool playing;

  /// 0-1; null leaves the lamps out (mini player).
  final double? progress;

  @override
  State<MusicDisc> createState() => _MusicDiscState();
}

class _MusicDiscState extends State<MusicDisc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  void _sync() {
    final bool go =
        widget.playing &&
        !widget.track.type.isDevotional &&
        !MediaQuery.disableAnimationsOf(context);
    if (go && !_turn.isAnimating) {
      _turn.repeat();
    } else if (!go && _turn.isAnimating) {
      _turn.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MusicDisc old) {
    super.didUpdateWidget(old);
    if (old.track.id != widget.track.id) _turn.value = 0;
    _sync();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double? progress = widget.progress;
    final double disc = progress == null ? widget.size : widget.size * 0.86;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (progress != null)
              Positioned.fill(
                child: CustomPaint(painter: _LampRing(progress.clamp(0, 1))),
              ),
            RotationTransition(
              turns: _turn,
              child: RepaintBoundary(
                child: SizedBox.square(
                  dimension: disc,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _MirrorRim(widget.track.type.color),
                        ),
                      ),
                      MusicCover(
                        id: widget.track.id,
                        color: widget.track.type.color,
                        imageUrl: widget.track.imageUrl,
                        size: disc * 0.74,
                        circle: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The disc's embroidered edge: stitches and a ring of mirrors.
class _MirrorRim extends CustomPainter {
  const _MirrorRim(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    canvas
      ..drawCircle(c, r, Paint()..color = Color.lerp(color, Colors.black, 0.4)!)
      ..drawCircle(
        c,
        r * 0.985,
        Paint()
          ..color = MotifColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.02,
      )
      ..drawCircle(
        c,
        r * 0.765,
        Paint()
          ..color = MotifColors.haldi
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.02,
      );
    final bool small = r < 40;
    final int mirrors = small ? 10 : 18;
    for (int i = 0; i < mirrors; i++) {
      final double a = 2 * math.pi * i / mirrors;
      AbhlaPainter.paintMirror(
        canvas,
        c + Offset(math.cos(a), math.sin(a)) * r * 0.875,
        r * (small ? 0.07 : 0.05),
        ring: i.isEven ? MotifColors.marigold : MotifColors.haldi,
      );
    }
  }

  @override
  bool shouldRepaint(_MirrorRim old) => old.color != color;
}

/// Lamps in a circle, lit up to [progress], clockwise from the top.
class _LampRing extends CustomPainter {
  const _LampRing(this.progress);

  final double progress;
  static const int lamps = 48;

  int get _lit => (progress * lamps).floor();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Paint on = Paint()..color = MotifColors.haldi;
    final Paint glow = Paint()
      ..color = MotifColors.haldi.withValues(alpha: 0.25);
    final Paint off = Paint()
      ..color = AppColors.warmWhite.withValues(alpha: 0.28);
    for (int i = 0; i < lamps; i++) {
      final double a = -math.pi / 2 + 2 * math.pi * i / lamps;
      final Offset p = c + Offset(math.cos(a), math.sin(a)) * r * 0.95;
      if (i < _lit) {
        canvas
          ..drawCircle(p, r * 0.038, glow)
          ..drawCircle(p, r * 0.02, on);
      } else {
        canvas.drawCircle(p, r * 0.013, off);
      }
    }
  }

  @override
  bool shouldRepaint(_LampRing old) => old._lit != _lit;
}

/// Three dancing bars beside the song that is playing.
class PlayingBars extends StatefulWidget {
  const PlayingBars({
    super.key,
    required this.playing,
    this.color = AppColors.maroon,
    this.size = 18,
  });

  final bool playing;
  final Color color;
  final double size;

  @override
  State<PlayingBars> createState() => _PlayingBarsState();
}

class _PlayingBarsState extends State<PlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  void _sync() {
    final bool go = widget.playing && !MediaQuery.disableAnimationsOf(context);
    if (go && !_c.isAnimating) _c.repeat();
    if (!go && _c.isAnimating) _c.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PlayingBars old) {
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
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _Bars(_c, widget.color),
      ),
    ),
  );
}

class _Bars extends CustomPainter {
  _Bars(this.t, this.color) : super(repaint: t);

  final Animation<double> t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width / 5;
    final Paint p = Paint()..color = color;
    for (int i = 0; i < 3; i++) {
      final double h =
          size.height *
          (0.35 + 0.6 * math.sin(math.pi * ((t.value + i * 0.33) % 1)));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * 2 * w, size.height - h, w, h),
          Radius.circular(w / 2),
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.color != color;
}
