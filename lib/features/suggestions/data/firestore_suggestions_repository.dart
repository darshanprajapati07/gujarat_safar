import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/suggestion.dart';

class FirestoreSuggestionsRepository implements SuggestionsRepository {
  const FirestoreSuggestionsRepository(this._db);

  static const String collection = 'suggestions';

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(collection);

  @override
  Future<void> send({
    required String uid,
    required SuggestionKind kind,
    required String text,
    String? source,
    SuggestionTarget? target,
    SuggestionDetails details = const SuggestionDetails(),
    required String lang,
    String? appVersion,
  }) => _col.add(<String, Object?>{
    'uid': uid,
    'kind': kind.name,
    'text': text.trim(),
    if (source != null && source.trim().isNotEmpty) 'source': source.trim(),
    if (target != null) 'target': target.toJson(),
    ...details.toJson(),
    'lang': lang == 'en' ? 'en' : 'gu',
    if (appVersion != null && appVersion.length <= 20) 'app': appVersion,
    'status': 'new',
    'createdAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<List<Suggestion>> mine(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('uid', isEqualTo: uid)
        .limit(100)
        .get();
    final List<Suggestion> out = <Suggestion>[
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs)
        ?Suggestion.tryFrom(d.id, <String, dynamic>{
          ...d.data(),
          'createdAt': (d.data()['createdAt'] as Timestamp?)?.toDate(),
        }),
    ];
    // Newest first (sorted here: ordering in the query needs an index).
    out.sort(
      (Suggestion a, Suggestion b) => (b.createdAt ?? DateTime(3000)).compareTo(
        a.createdAt ?? DateTime(3000),
      ),
    );
    return out;
  }

  @override
  Future<void> delete(String id) => _col.doc(id).delete();

  @override
  Future<void> deleteAllMine(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('uid', isEqualTo: uid)
        .get();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs) {
      await d.reference.delete();
    }
  }
}
