import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridden in main() with the result of startup. Tests leave it `false`,
/// so every feature falls back to its empty repository.
final firebaseAvailableProvider = Provider<bool>((ref) => false);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);
