import 'package:cloud_firestore/cloud_firestore.dart';

/// The rules refuse unverified and missing documents with "permission-denied".
/// For the user that is simply "not found", so return `null`. Any other
/// failure (offline, server error) still throws and shows the retry state.
Future<T?> notFoundIfDenied<T>(Future<T?> Function() run) async {
  try {
    return await run();
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied') return null;
    rethrow;
  }
}
