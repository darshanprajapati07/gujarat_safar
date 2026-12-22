import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/artisan_contact.dart';
import '../../../models/artisan_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/doc_parsing.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../../../services/firebase/firestore_guard.dart';
import '../domain/artisan_repository.dart';

class FirestoreArtisanRepository implements ArtisanRepository {
  const FirestoreArtisanRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<ArtisanItem?> load(String id) =>
      notFoundIfDenied<ArtisanItem>(() async {
        final DocumentSnapshot<Map<String, dynamic>> doc = await _db
            .collection(FirestoreCollections.artisans)
            .doc(id)
            .get();
        final Map<String, dynamic>? data = doc.data();
        if (data == null) return null;
        return ContentMappers.artisan(
          doc.id,
          data,
          contact: await _loadContact(id),
        );
      });

  static const int maxDirectory = 300;

  /// Verified artisans only (the rules refuse anything else), without their
  /// contact details: those load one artisan at a time, on their page.
  @override
  Future<List<ArtisanItem>> loadAll() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection(FirestoreCollections.artisans)
        .where('status', isEqualTo: 'verified')
        .limit(maxDirectory)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              ContentMappers.artisan(d.id, d.data()),
        )
        .whereType<ArtisanItem>()
        .toList();
  }

  /// The server refuses this read without consent and verification. Any
  /// failure simply means "no contact section", never a broken page.
  Future<ArtisanContact?> _loadContact(String id) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc = await _db
          .collection(FirestoreCollections.artisanContacts)
          .doc(id)
          .get();
      final Map<String, dynamic>? d = doc.data();
      if (d == null || d['consent'] != true) return null;
      final ArtisanContact contact = ArtisanContact(
        phone: DocParsing.str(d['phone']),
        whatsapp: DocParsing.str(d['whatsapp']),
        email: DocParsing.str(d['email']),
        website: DocParsing.str(d['website']),
        upi: DocParsing.str(d['upi']),
        address: DocParsing.str(d['address']),
      );
      return contact.hasAny ? contact : null;
    } catch (_) {
      return null;
    }
  }
}
