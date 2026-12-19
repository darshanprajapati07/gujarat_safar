import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/doc_parsing.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/people.dart';

class FirestorePeopleRepository implements PeopleRepository {
  const FirestorePeopleRepository(this._db);

  final FirebaseFirestore _db;
  static const int maxEntries = 400;

  @override
  Future<List<PsEntry>> loadAll() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(FirestoreCollections.culture)
        .where('status', isEqualTo: 'verified')
        .where('category', isEqualTo: 'people')
        .limit(maxEntries)
        .get();
    return <PsEntry>[
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs)
        if (ContentMappers.culture(d.id, d.data()) case final CultureItem item)
          PsEntry(
            item: item,
            featured: d.data()['featured'] == true,
            thumbUrl: DocParsing.imageUrl(d.data()['thumbUrl']),
            tales: talesOf(d.id, item.title, d.data()['stories']),
          ),
    ];
  }

  /// A book's story cards, as the admin tool embeds them, in book order.
  static List<TaleRef> talesOf(
    String bookId,
    LocalizedText bookTitle,
    Object? raw,
  ) {
    if (raw is! List) return const <TaleRef>[];
    final List<TaleRef> out = <TaleRef>[
      for (final Object? r in raw)
        if (r is Map)
          if (DocParsing.str(r['id']) case final String id)
            if (DocParsing.text(r['title']) case final LocalizedText title)
              TaleRef(
                id: id,
                title: title,
                minutes: DocParsing.positiveInt(r['minutes']),
                order: DocParsing.positiveInt(r['order']),
                bookId: bookId,
                bookTitle: bookTitle,
              ),
    ];
    // Keep the listed order, but put numbered tales in their book order.
    final List<int> index = List<int>.generate(out.length, (int i) => i);
    index.sort((int a, int b) {
      final int? oa = out[a].order;
      final int? ob = out[b].order;
      if (oa != null && ob != null && oa != ob) return oa.compareTo(ob);
      return a.compareTo(b);
    });
    return <TaleRef>[for (final int i in index) out[i]];
  }
}
