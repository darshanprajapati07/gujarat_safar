import 'dart:math' as math;
import 'dart:ui' as ui;

import '../../utils/startup_trace.dart';

import 'package:flutter/painting.dart';

import '../../constants/textile_constants.dart';

/// Generates and caches one seamless tile of plain-weave cloth.
///
/// Warp (vertical) and weft (horizontal) threads pass over and under each
/// other in a checkerboard. Wherever neither thread covers, a small square
/// of the underlay shows through: the visible gap between threads.
/// Each thread has its own slight tone, and a few crossings are uneven.
///
/// The tile is drawn in *device* pixels with an integer thread pitch so the
/// weave stays crisp on every screen density. Generation runs once per
/// pitch and the result is cached for the life of the app.
abstract final class TextileTile {
  static final Map<int, Future<ui.Image>> _cache = <int, Future<ui.Image>>{};

  /// Thread pitch in whole device pixels for a given pixel ratio.
  static int physicalPitch(double devicePixelRatio) {
    return math.max(
      TextileConstants.minPhysicalPitch,
      (TextileConstants.threadPitch * devicePixelRatio).round(),
    );
  }

  static Future<ui.Image> load(double devicePixelRatio) {
    final int pitch = physicalPitch(devicePixelRatio);
    StartupTrace.mark('textile tile ready');
    return _cache.putIfAbsent(pitch, () => _generate(pitch));
  }

  static Future<ui.Image> _generate(int pitch) async {
    final int gap = math.max(1, (pitch * TextileConstants.gapRatio).round());
    const int cells = TextileConstants.cellsPerTile;
    final int side = pitch * cells;
    final double p = pitch.toDouble();
    final double t = (pitch - gap).toDouble();
    final math.Random random = math.Random(TextileConstants.seed);

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final Paint paint = Paint()..isAntiAlias = false;

    // Underlay: what you see through the gaps.
    paint.color = TextileConstants.gap;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
      paint,
    );

    Color randomThread() => Color.lerp(
      TextileConstants.threadDeep,
      TextileConstants.threadLight,
      random.nextDouble(),
    )!;
    final List<Color> warp = List<Color>.generate(cells, (_) => randomThread());
    final List<Color> weft = List<Color>.generate(cells, (_) => randomThread());

    Color slub(Color c) => random.nextInt(TextileConstants.slubOdds) == 0
        ? Color.lerp(c, TextileConstants.gap, 0.5)!
        : c;
    Color shaded(Color c) =>
        Color.lerp(c, TextileConstants.gap, TextileConstants.underThreadShade)!;

    for (int j = 0; j < cells; j++) {
      for (int i = 0; i < cells; i++) {
        final double x = i * p;
        final double y = j * p;
        final Color warpColor = slub(warp[i]);
        final Color weftColor = slub(weft[j]);
        final Rect warpRect = Rect.fromLTWH(x, y, t, p);
        final Rect weftRect = Rect.fromLTWH(x, y, p, t);
        final bool warpOver = (i + j).isEven;

        // Draw the thread that dips under first (shaded), then the top one.
        if (warpOver) {
          paint.color = shaded(weftColor);
          canvas.drawRect(weftRect, paint);
          paint.color = warpColor;
          canvas.drawRect(warpRect, paint);
          paint.color = TextileConstants.highlight;
          canvas.drawRect(
            Rect.fromLTWH(x + (t / 2).floorToDouble(), y, 1, p),
            paint,
          );
        } else {
          paint.color = shaded(warpColor);
          canvas.drawRect(warpRect, paint);
          paint.color = weftColor;
          canvas.drawRect(weftRect, paint);
          paint.color = TextileConstants.highlight;
          canvas.drawRect(
            Rect.fromLTWH(x, y + (t / 2).floorToDouble(), p, 1),
            paint,
          );
        }
      }
    }

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(side, side);
    picture.dispose();
    return image;
  }
}
