import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/festival_event.dart';
import '../../../services/firebase/content_mappers.dart';
import '../domain/events_repository.dart';

/// `events/{id}`. Loads verified events and sorts them on the phone, so no
/// composite index is needed. Past events stay in the collection for the
/// record; the app hides them.
class FirestoreEventsRepository implements EventsRepository {
  const FirestoreEventsRepository(this._db);

  final FirebaseFirestore _db;
  static const String collection = 'events';
  static const int max = 300;

  @override
  Future<List<FestivalEvent>> loadAll() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(collection)
        .where('status', isEqualTo: 'verified')
        .limit(max)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              ContentMappers.event(d.id, d.data()),
        )
        .whereType<FestivalEvent>()
        .toList();
  }

  @override
  Future<FestivalEvent?> load(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> d = await _db
        .collection(collection)
        .doc(id)
        .get();
    final Map<String, dynamic>? data = d.data();
    return data == null ? null : ContentMappers.event(d.id, data);
  }
}
