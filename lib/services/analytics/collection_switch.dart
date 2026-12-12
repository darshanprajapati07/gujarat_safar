import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract final class CollectionSwitch {
  /// Turns analytics and crash reporting on or off together.
  static Future<void> apply(bool enabled) async {
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
  }
}

/// A provider so tests can replace the real Firebase call.
final collectionSwitchProvider = Provider<Future<void> Function(bool enabled)>(
      (ref) => CollectionSwitch.apply,
);