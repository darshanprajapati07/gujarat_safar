import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/user_profile.dart';

/// Reads and writes `profiles/{uid}`.
abstract class ProfileRepository {
  /// Emits the profile, or null when there is none yet.
  Stream<UserProfile?> watch(String uid);

  /// Creates the profile, recording when the user agreed to the privacy
  /// policy.
  Future<void> create(String uid, UserProfile profile);

  /// Changes an existing profile, removing optional fields left empty.
  Future<void> update(String uid, UserProfile profile);

  Future<void> delete(String uid);
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._db);

  static const String collection = 'profiles';

  /// Writes are queued by Firestore when offline; past this the app stops
  /// waiting and lets Firestore send the change later.
  static const Duration writeWait = Duration(seconds: 12);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(collection).doc(uid);

  @override
  Stream<UserProfile?> watch(String uid) =>
      _doc(uid).snapshots().map((DocumentSnapshot<Map<String, dynamic>> s) {
        final Map<String, dynamic>? data = s.data();
        if (data == null) return null;
        final Object? created = data['createdAt'];
        return UserProfile.tryFrom(<String, dynamic>{
          ...data,
          'createdAt': created is Timestamp ? created.toDate() : null,
        });
      });

  @override
  Future<void> create(String uid, UserProfile profile) => _wait(
    _doc(uid).set(<String, Object>{
      ...profile.toJson(),
      'acceptedTermsAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> update(String uid, UserProfile profile) {
    final Map<String, Object> json = profile.toJson();
    return _wait(
      _doc(uid).update(<String, Object>{
        ...json,
        for (final String f in UserProfile.optionalFields)
          if (!json.containsKey(f)) f: FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> delete(String uid) => _doc(uid).delete();

  Future<void> _wait(Future<void> write) async {
    try {
      await write.timeout(writeWait);
    } on TimeoutException {
      // Saved in Firestore's local cache; it is sent when back online.
    }
  }
}
