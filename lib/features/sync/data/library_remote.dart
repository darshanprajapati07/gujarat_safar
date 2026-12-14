import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/library_snapshot.dart';

/// Where a signed-in user's library is backed up.
abstract interface class LibraryRemote {
  /// The latest backup, or null if there is none yet.
  Future<LibrarySnapshot?> fetch(String uid);

  /// Replaces the backup. Firestore keeps the write on the device while
  /// offline and sends it when the network returns.
  Future<void> push(String uid, LibrarySnapshot library);

  /// Backups written by the user's other phones.
  Stream<LibrarySnapshot?> watch(String uid);

  /// Deletes the backup (used when the user deletes their account).
  Future<void> delete(String uid);
}

/// One document per user: `users/{uid}`, readable and writable only by
/// that user (see firebase/firestore.rules).
class FirestoreLibraryRemote implements LibraryRemote {
  FirestoreLibraryRemote(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, Object?>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  static LibrarySnapshot? _parse(DocumentSnapshot<Map<String, Object?>> s) {
    final Object? library = s.data()?['library'];
    return library is Map<String, Object?>
        ? LibrarySnapshot.fromMap(library)
        : null;
  }

  @override
  Future<LibrarySnapshot?> fetch(String uid) async =>
      _parse(await _doc(uid).get());

  @override
  Future<void> push(String uid, LibrarySnapshot library) {
    // Not awaited by callers while offline: the local cache holds it.
    return _doc(uid).set(<String, Object?>{
      'schema': 1,
      'library': library.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<LibrarySnapshot?> watch(String uid) => _doc(uid)
      .snapshots()
      // Our own pending writes echo back first; skip them.
      .where(
        (DocumentSnapshot<Map<String, Object?>> s) =>
            !s.metadata.hasPendingWrites,
      )
      .map(_parse);

  @override
  Future<void> delete(String uid) => _doc(uid).delete();
}
