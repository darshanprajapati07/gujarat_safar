import 'dart:async';
import 'dart:ui' show FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Measures jank on a real phone without `flutter drive`. Off unless the
/// app is built with `--profile --dart-define=GS_FRAME_LOG=true`; never runs
/// in release. Prints one line per second that had frames:
/// `[frames] n=36 slow=12 worstRaster=14.5 worstBuild=0.9`
/// where "slow" means over the 120 Hz budget (8.3 ms).
abstract final class FrameLog {
  static const bool _enabled = bool.fromEnvironment('GS_FRAME_LOG');
  static const int _budgetMicros = 8333;

  static int _frames = 0;
  static int _slow = 0;
  static int _worstRaster = 0;
  static int _worstBuild = 0;

  static void start() {
    if (!_enabled || kReleaseMode) return;
    SchedulerBinding.instance.addTimingsCallback((List<FrameTiming> timings) {
      for (final FrameTiming t in timings) {
        final int build = t.buildDuration.inMicroseconds;
        final int raster = t.rasterDuration.inMicroseconds;
        _frames++;
        if (build > _budgetMicros || raster > _budgetMicros) _slow++;
        if (raster > _worstRaster) _worstRaster = raster;
        if (build > _worstBuild) _worstBuild = build;
      }
    });
    Timer.periodic(const Duration(seconds: 1), (_) {
      if (_frames == 0) return;
      debugPrint('[frames] n=$_frames slow=$_slow '
          'worstRaster=${(_worstRaster / 1000).toStringAsFixed(1)} '
          'worstBuild=${(_worstBuild / 1000).toStringAsFixed(1)}');
      _frames = 0;
      _slow = 0;
      _worstRaster = 0;
      _worstBuild = 0;
    });
  }
}
