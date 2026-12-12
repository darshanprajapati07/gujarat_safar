import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../constants/textile_constants.dart';
import '../../theme/app_colors.dart';

/// Fills the canvas with Cream, then repeats the woven tile over it.
class TextilePainter extends CustomPainter {
  const TextilePainter({
    required this.tile,
    required this.devicePixelRatio,
    required this.opacity,
  });

  final ui.Image? tile;
  final double devicePixelRatio;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = AppColors.cream);

    final ui.Image? image = tile;
    if (image == null || opacity <= 0) return;

    // The tile is in device pixels; scale by 1/dpr so it maps 1:1 to the
    // screen, and use no filtering so thread edges stay sharp.
    final double scale = 1 / devicePixelRatio;
    final Paint paint = Paint()
      ..shader = ImageShader(
        image,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.diagonal3Values(scale, scale, 1).storage,
        filterQuality: FilterQuality.none,
      );
    if (opacity < 1) {
      paint.colorFilter = ColorFilter.mode(
        Color.fromRGBO(255, 255, 255, opacity),
        BlendMode.modulate,
      );
    }
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(TextilePainter old) =>
      old.tile != tile ||
      old.devicePixelRatio != devicePixelRatio ||
      old.opacity != opacity;
}

/// Bandhani-inspired dots fading out from the top-right and bottom-left
/// corners. Diagonal lattice; dots shrink and fade with distance; an
/// occasional gold dot. Everything stays in the corners so the centre of the
/// screen remains clean.
///
/// The dots (about 700 circles) are drawn once into an image by
/// [BandhaniCorner.load] and this painter only places that image. Drawing
/// the circles directly cost several milliseconds on every frame of every
/// page transition, because the renderer does not cache them.
class BandhaniCornerPainter extends CustomPainter {
  const BandhaniCornerPainter({required this.corner});

  /// The top-right corner, in device pixels. Null until generated.
  final ui.Image? corner;

  @override
  void paint(Canvas canvas, Size size) {
    final ui.Image? image = corner;
    if (image == null) return;
    const double reach = TextileConstants.bandhaniReach;
    final Rect src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final Paint paint = Paint()..filterQuality = FilterQuality.low;

    // Top right.
    canvas.drawImageRect(
      image,
      src,
      Rect.fromLTWH(size.width - reach, 0, reach, reach),
      paint,
    );
    // Bottom left: the same corner turned half a circle.
    canvas.save();
    canvas.translate(reach, size.height);
    canvas.rotate(math.pi);
    canvas.drawImageRect(
      image,
      src,
      const Rect.fromLTWH(0, 0, reach, reach),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BandhaniCornerPainter old) => old.corner != corner;
}

/// Generates and caches the top-right Bandhani corner as an image.
abstract final class BandhaniCorner {
  static final Map<String, Future<ui.Image>> _cache =
      <String, Future<ui.Image>>{};

  static Future<ui.Image> load(double devicePixelRatio, double opacity) {
    final String key = '${devicePixelRatio.toStringAsFixed(2)}/'
        '${opacity.toStringAsFixed(3)}';
    return _cache.putIfAbsent(
      key,
      () => _generate(devicePixelRatio, opacity),
    );
  }

  static Future<ui.Image> _generate(double dpr, double opacity) async {
    const double reach = TextileConstants.bandhaniReach;
    final int side = (reach * dpr).ceil();
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder)..scale(dpr);
    paintDots(canvas, const Offset(reach, 0), -1, 1, opacity);
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(side, side);
    picture.dispose();
    return image;
  }

  /// Draws one corner of dots spreading from [origin] in direction
  /// ([dirX], [dirY]).
  static void paintDots(
    Canvas canvas,
    Offset origin,
    double dirX,
    double dirY,
    double opacity,
  ) {
    const double step = TextileConstants.bandhaniStep;
    const double reach = TextileConstants.bandhaniReach;
    final int rows = (reach / (step / 2)).ceil();
    final int cols = (reach / step).ceil();
    final Paint paint = Paint();

    for (int r = 0; r <= rows; r++) {
      final double y = r * step / 2;
      final double shift = r.isOdd ? step / 2 : 0;
      for (int c = 0; c <= cols; c++) {
        final double x = c * step + shift;
        final double distance = math.sqrt(x * x + y * y);
        if (distance >= reach) continue;

        final double t = 1 - distance / reach;
        final double eased = t * t;
        final bool isGold = (r ~/ 2 + c) % 5 == 0;
        paint.color = (isGold ? AppColors.gold : AppColors.maroon).withValues(
          alpha: opacity * eased,
        );
        canvas.drawCircle(
          origin + Offset(dirX * x, dirY * y),
          0.8 + 1.4 * eased,
          paint,
        );
      }
    }
  }
}

/// Fine woven-border stripes down both long edges, like the kinari of a
/// saree: a thin Maroon line and a slightly heavier Gold line.
class SelvedgePainter extends CustomPainter {
  const SelvedgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint maroon = Paint()
      ..color = AppColors.maroon.withValues(alpha: 0.30)
      ..strokeWidth = 1.2;
    final Paint gold = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.50)
      ..strokeWidth = 2;

    void line(double x, Paint paint) =>
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);

    line(TextileConstants.selvedgeMaroonInset, maroon);
    line(TextileConstants.selvedgeGoldInset, gold);
    line(size.width - TextileConstants.selvedgeMaroonInset, maroon);
    line(size.width - TextileConstants.selvedgeGoldInset, gold);
  }

  @override
  bool shouldRepaint(SelvedgePainter old) => false;
}
