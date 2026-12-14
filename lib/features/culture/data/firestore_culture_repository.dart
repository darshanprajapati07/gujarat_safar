import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/culture_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../../../services/firebase/firestore_guard.dart';
import '../domain/culture_repository.dart';

class FirestoreCultureRepository implements CultureRepository {
  const FirestoreCultureRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<CultureItem?> load(String id) =>
      notFoundIfDenied<CultureItem>(() async {
        final DocumentSnapshot<Map<String, dynamic>> doc = await _db
            .collection(FirestoreCollections.culture)
            .doc(id)
            .get();
        final Map<String, dynamic>? data = doc.data();
        return data == null ? null : ContentMappers.culture(doc.id, data);
      });
}
