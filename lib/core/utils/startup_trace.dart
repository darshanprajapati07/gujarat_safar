import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Prints how long startup steps take. Does nothing in release builds.
/// Numbers from debug builds are misleading: measure with
/// `flutter run --profile` on a real phone.
abstract final class StartupTrace {
  static final Stopwatch _clock = Stopwatch();

  static void start() {
    if (kDebugMode || kProfileMode) _clock.start();
  }

  static void mark(String label) {
    if (!_clock.isRunning) return;
    debugPrint('[startup] ${_clock.elapsedMilliseconds} ms  $label');
    developer.Timeline.instantSync(label);
  }
}
