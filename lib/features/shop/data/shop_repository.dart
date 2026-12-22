import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/product_item.dart';
import '../../../services/firebase/content_mappers.dart';
import '../../../services/firebase/firestore_collections.dart';
import '../domain/shop.dart';

abstract class ShopRepository {
  /// Every published item with a price: sold in the app or on the maker's
  /// own shop.
  Future<List<ProductItem>> listings();

  /// Published, priced items that belong to one craft or local product.
  Future<List<ProductItem>> listingsFor(String cultureId);

  /// Places one order and returns its id.
  Future<String> place(Map<String, Object> order);

  /// The signed-in buyer's orders, newest first.
  Future<List<ShopOrder>> mine(String uid);

  Future<ShopOrder?> order(String id);

  Future<void> cancel(String id, {String? reason});

  /// The buyer says they paid by UPI, with the reference number.
  Future<void> claimPaid(String id, String utr);
}

/// No Firebase: nothing for sale, and orders cannot be placed.
class EmptyShopRepository implements ShopRepository {
  const EmptyShopRepository();

  @override
  Future<List<ProductItem>> listings() async => const <ProductItem>[];

  @override
  Future<List<ProductItem>> listingsFor(String cultureId) async =>
      const <ProductItem>[];

  @override
  Future<String> place(Map<String, Object> order) =>
      Future<String>.error(StateError('offline'));

  @override
  Future<List<ShopOrder>> mine(String uid) async => const <ShopOrder>[];

  @override
  Future<ShopOrder?> order(String id) async => null;

  @override
  Future<void> cancel(String id, {String? reason}) async {}

  @override
  Future<void> claimPaid(String id, String utr) async {}
}

class FirestoreShopRepository implements ShopRepository {
  const FirestoreShopRepository(this._db);

  static const String ordersCollection = 'orders';
  static const int maxListings = 300;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(ordersCollection);

  Query<Map<String, dynamic>> get _forSale => _db
      .collection(FirestoreCollections.products)
      .where('status', isEqualTo: 'verified');

  /// Only items with a price belong in the bazaar.
  List<ProductItem> _items(QuerySnapshot<Map<String, dynamic>> snap) =>
      <ProductItem>[
        for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs)
          ?ContentMappers.product(d.id, d.data()),
      ].where((ProductItem p) => p.priceInr != null).toList();

  @override
  Future<List<ProductItem>> listings() async =>
      _items(await _forSale.limit(maxListings).get());

  @override
  Future<List<ProductItem>> listingsFor(String cultureId) async =>
      _items(await _forSale.where('craft.id', isEqualTo: cultureId).get());

  @override
  Future<String> place(Map<String, Object> order) async {
    final DocumentReference<Map<String, dynamic>> ref = await _orders.add(
      <String, Object>{
        ...order,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
    return ref.id;
  }

  static ShopOrder? _from(DocumentSnapshot<Map<String, dynamic>> d) {
    final Map<String, dynamic>? data = d.data();
    if (data == null) return null;
    DateTime? t(Object? v) => v is Timestamp ? v.toDate() : null;
    return ShopOrder.tryFrom(d.id, <String, dynamic>{
      ...data,
      'createdAt': t(data['createdAt']),
      'updatedAt': t(data['updatedAt']),
    });
  }

  @override
  Future<List<ShopOrder>> mine(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _orders
        .where('uid', isEqualTo: uid)
        .limit(200)
        .get();
    final List<ShopOrder> out = <ShopOrder>[
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs)
        ?_from(d),
    ];
    // Newest first (sorted here: ordering in the query needs an index).
    out.sort(
      (ShopOrder a, ShopOrder b) => (b.createdAt ?? DateTime(3000)).compareTo(
        a.createdAt ?? DateTime(3000),
      ),
    );
    return out;
  }

  @override
  Future<ShopOrder?> order(String id) async =>
      _from(await _orders.doc(id).get());

  @override
  Future<void> cancel(String id, {String? reason}) =>
      _orders.doc(id).update(<String, Object>{
        'status': OrderStatus.cancelled.name,
        if (reason != null && reason.trim().isNotEmpty)
          'cancelReason': reason.trim().length > 200
              ? reason.trim().substring(0, 200)
              : reason.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> claimPaid(String id, String utr) =>
      _orders.doc(id).update(<String, Object>{
        'payment': PaymentState.claimed.name,
        'utr': utr.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
