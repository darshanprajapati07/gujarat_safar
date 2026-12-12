import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'core/utils/frame_log.dart';
import 'core/utils/startup_trace.dart';
import 'services/analytics/analytics_consent_controller.dart';
import 'services/analytics/reporting_setup.dart';
import 'services/firebase/firebase_bootstrap.dart';
import 'services/firebase/firebase_providers.dart';

Future<void> main() async {
  StartupTrace.start();
  WidgetsFlutterBinding.ensureInitialized();
  StartupTrace.mark('binding ready');
  FrameLog.start();
  await SystemChrome.setPreferredOrientations(
    <DeviceOrientation>[DeviceOrientation.portraitUp],
  );

  // Local storage loads while Firebase starts.
  final Future<SharedPreferences> prefsFuture =
  SharedPreferences.getInstance();
  final bool firebaseReady = await initializeFirebase();
  StartupTrace.mark('firebase ready: $firebaseReady');
  final SharedPreferences prefs = await prefsFuture;
  StartupTrace.mark('preferences ready');

  if (firebaseReady) {
    // Nothing is collected unless the user has said yes.
    await setUpReporting(
      enabled: prefs.getBool(AnalyticsConsentController.storageKey) ?? false,
    );
    StartupTrace.mark('reporting set up');
  }

  WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
        (_) => StartupTrace.mark('first frame on screen'),
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseAvailableProvider.overrideWithValue(firebaseReady),
      ],
      child: const GujaratSafarApp(),
    ),
  );
}