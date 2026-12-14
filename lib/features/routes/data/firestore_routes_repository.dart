import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/trip_route.dart';
import '../../../services/firebase/content_mappers.dart';
import '../domain/routes_repository.dart';

/// `routes/{id}`: published routes only.
class FirestoreRoutesRepository implements RoutesRepository {
  const FirestoreRoutesRepository(this._db);

  final FirebaseFirestore _db;
  static const String collection = 'routes';

  @override
  Future<List<TripRoute>> loadAll() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(collection)
        .where('status', isEqualTo: 'verified')
        .limit(200)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              ContentMappers.route(d.id, d.data()),
        )
        .whereType<TripRoute>()
        .toList();
  }

  @override
  Future<TripRoute?> load(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> d = await _db
        .collection(collection)
        .doc(id)
        .get();
    final Map<String, dynamic>? data = d.data();
    if (data == null || data['status'] != 'verified') return null;
    return ContentMappers.route(d.id, data);
  }
}
