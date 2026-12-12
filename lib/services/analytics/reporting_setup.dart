
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'collection_switch.dart';

/// Applies the saved consent at startup and, in release builds, routes
/// uncaught errors to Crashlytics. With consent off, nothing is sent.
Future<void> setUpReporting({required bool enabled}) async {
  try {
    await CollectionSwitch.apply(enabled);
    if (kDebugMode) return;
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (e) {
    debugPrint('Reporting setup failed: $e');
  }
}