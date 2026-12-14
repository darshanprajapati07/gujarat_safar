import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/story_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../../../services/firebase/firestore_guard.dart';
import '../domain/story_repository.dart';

class FirestoreStoryRepository implements StoryRepository {
  const FirestoreStoryRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<StoryItem?> load(String id) => notFoundIfDenied<StoryItem>(() async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db
        .collection(FirestoreCollections.stories)
        .doc(id)
        .get();
    final Map<String, dynamic>? data = doc.data();
    return data == null ? null : ContentMappers.story(doc.id, data);
  });
}
