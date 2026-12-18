import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/culture_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/doc_parsing.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/festival.dart';

class FirestoreFestivalsRepository implements FestivalsRepository {
  const FirestoreFestivalsRepository(this._db);

  final FirebaseFirestore _db;
  static const int maxEntries = 400;

  @override
  Future<List<FestEntry>> loadAll() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(FirestoreCollections.culture)
        .where('status', isEqualTo: 'verified')
        .where('category', isEqualTo: 'festivals')
        .limit(maxEntries)
        .get();
    return <FestEntry>[
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs)
        if (ContentMappers.culture(d.id, d.data()) case final CultureItem item)
          FestEntry(
            item: item,
            featured: d.data()['featured'] == true,
            thumbUrl: DocParsing.imageUrl(d.data()['thumbUrl']),
          ),
    ];
  }
}
