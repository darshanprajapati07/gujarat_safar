import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/product_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../../../services/firebase/firestore_guard.dart';
import '../domain/product_repository.dart';

class FirestoreProductRepository implements ProductRepository {
  const FirestoreProductRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<ProductItem?> load(String id) =>
      notFoundIfDenied<ProductItem>(() async {
        final DocumentSnapshot<Map<String, dynamic>> doc = await _db
            .collection(FirestoreCollections.products)
            .doc(id)
            .get();
        final Map<String, dynamic>? data = doc.data();
        return data == null ? null : ContentMappers.product(doc.id, data);
      });
}
