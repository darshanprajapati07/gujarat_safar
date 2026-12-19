import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/culture_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/doc_parsing.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/places.dart';

class FirestorePlacesRepository implements PlacesRepository {
  const FirestorePlacesRepository(this._db);

  final FirebaseFirestore _db;
  static const int maxEntries = 400;

  @override
  Future<List<PlEntry>> loadAll() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(FirestoreCollections.culture)
        .where('status', isEqualTo: 'verified')
        .where('category', isEqualTo: 'places')
        .limit(maxEntries)
        .get();
    return <PlEntry>[
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs)
        if (ContentMappers.culture(d.id, d.data()) case final CultureItem item)
          PlEntry(
            item: item,
            featured: d.data()['featured'] == true,
            thumbUrl: DocParsing.imageUrl(d.data()['thumbUrl']),
          ),
    ];
  }
}
