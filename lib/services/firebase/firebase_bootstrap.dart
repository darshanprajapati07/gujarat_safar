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
    return true;
  } catch (e) {
    debugPrint('Firebase failed to start: $e');
    return false;
  }
}
