import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../firebase_options.dart';

/// Starts Firebase. Returns `false` instead of throwing, so the app still
/// runs (with its empty states) if Firebase is missing or misconfigured.
Future<bool> initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Explicit rather than the platform default: content already seen stays
    // readable offline, capped at 100 MB.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: 100 * 1024 * 1024,
    );
    await _startAppCheck();
    return true;
  } catch (e) {
    debugPrint('Firebase failed to start: $e');
    return false;
  }
}

/// Build with `--dart-define=APP_CHECK_DEBUG=true` for test phones that
/// were not installed from Google Play: the phone then prints a debug token
/// to its log, which is added in the Firebase console (App Check → Apps →
/// Manage debug tokens). Never ship a store build with it.
const bool _appCheckDebug = bool.fromEnvironment('APP_CHECK_DEBUG');

/// App Check proves calls come from this app, so the AI trip planner's
/// shared free quota can't be used by anyone else. A failure here only
/// turns the AI off (the app's own planner still works).
Future<void> _startAppCheck() async {
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: _appCheckDebug || kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: _appCheckDebug || kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  } catch (e) {
    debugPrint('App Check failed to start: $e');
  }
}
