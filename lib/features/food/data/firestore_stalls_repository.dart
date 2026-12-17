import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/food_stall.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/stall.dart';

class FirestoreStallsRepository implements StallsRepository {
  const FirestoreStallsRepository(this._db);

  final FirebaseFirestore _db;
  static const int maxStalls = 300;

  CollectionReference<Map<String, dynamic>> get _stalls =>
      _db.collection(FirestoreCollections.stalls);

  @override
  Future<List<FoodStall>> loadAll() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _stalls
        .where('status', isEqualTo: 'verified')
        .limit(maxStalls)
        .get();
    return <FoodStall>[
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs)
        ?ContentMappers.stall(d.id, d.data()),
    ];
  }

  @override
  Future<FoodStall?> load(String id) async {
    final Map<String, dynamic>? data = (await _stalls.doc(id).get()).data();
    return data == null ? null : ContentMappers.stall(id, data);
  }
}
