import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/video_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../../../services/firebase/firestore_guard.dart';
import '../domain/video_repository.dart';

class FirestoreVideoRepository implements VideoRepository {
  const FirestoreVideoRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<VideoItem?> load(String id) => notFoundIfDenied<VideoItem>(() async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db
        .collection(FirestoreCollections.videos)
        .doc(id)
        .get();
    final Map<String, dynamic>? data = doc.data();
    return data == null ? null : ContentMappers.video(doc.id, data);
  });
}
