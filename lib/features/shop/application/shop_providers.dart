import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/artisan_item.dart';
import '../../../models/product_item.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../artisans/application/artisan_providers.dart';
import '../../auth/application/auth_controller.dart';
import '../../products/application/product_providers.dart';
import '../data/sample_shop.dart';
import '../data/shop_repository.dart';
import '../domain/shop.dart';

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) return const EmptyShopRepository();
  return FirestoreShopRepository(ref.watch(firestoreProvider));
});

/// Every item for sale, kept while the app runs; pull to refresh on the
/// shop reloads it. A price that changed meanwhile is caught when the order
/// is placed: the database checks each line against the item.
final shopListingsProvider = FutureProvider.autoDispose<List<ProductItem>>((
  ref,
) async {
  ref.keepAlive();
  final List<ProductItem> all = <ProductItem>[
    ...await ref.watch(shopRepositoryProvider).listings(),
    if (ref.watch(sampleModeProvider)) ...sampleItems,
  ];
  return all.where((ProductItem p) => p.priceInr != null).toList()
    ..sort((ProductItem a, ProductItem b) {
      if (a.canBuy != b.canBuy) return a.canBuy ? -1 : 1;
      return a.name.gu.compareTo(b.name.gu);
    });
});

/// Items for sale of one craft or local product.
final shopListingsForProvider = FutureProvider.autoDispose
    .family<List<ProductItem>, String>((ref, cultureId) async {
      final List<ProductItem> all = <ProductItem>[
        ...await ref.watch(shopRepositoryProvider).listingsFor(cultureId),
        if (ref.watch(sampleModeProvider))
          for (final ProductItem p in sampleItems)
            if (p.craft?.id == cultureId) p,
      ];
      return all.where((ProductItem p) => p.priceInr != null).toList();
    });

/// The cart, kept on the phone.
class CartController extends Notifier<List<CartLine>> {
  static const String storageKey = 'cart_v1';

  @override
  List<CartLine> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <CartLine>[];
    try {
      final Object? list = jsonDecode(raw);
      if (list is! List) return const <CartLine>[];
      return <CartLine>[for (final Object? v in list) ?CartLine.tryFrom(v)];
    } catch (_) {
      return const <CartLine>[];
    }
  }

  Future<void> _save(List<CartLine> next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object>[for (final CartLine l in next) l.toJson()]),
        );
  }

  int qtyOf(String productId) {
    for (final CartLine l in state) {
      if (l.productId == productId) return l.qty;
    }
    return 0;
  }

  /// Adds [qty] pieces (more of it if already in the cart), up to [max].
  Future<void> add(String productId, {int qty = 1, int max = maxQty}) {
    final int have = qtyOf(productId);
    final int next = (have + qty).clamp(1, max.clamp(1, maxQty));
    if (have == 0) {
      return _save(<CartLine>[
        ...state,
        CartLine(productId: productId, qty: next),
      ]);
    }
    return setQty(productId, next);
  }

  Future<void> setQty(String productId, int qty) {
    if (qty <= 0) return remove(productId);
    return _save(<CartLine>[
      for (final CartLine l in state)
        l.productId == productId ? l.withQty(qty.clamp(1, maxQty)) : l,
    ]);
  }

  Future<void> remove(String productId) => _save(<CartLine>[
    for (final CartLine l in state)
      if (l.productId != productId) l,
  ]);

  Future<void> removeAll(Iterable<String> productIds) {
    final Set<String> ids = productIds.toSet();
    return _save(<CartLine>[
      for (final CartLine l in state)
        if (!ids.contains(l.productId)) l,
    ]);
  }
}

final cartProvider = NotifierProvider<CartController, List<CartLine>>(
  CartController.new,
);

/// Pieces in the cart, for the badge.
final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold(0, (int s, CartLine l) => s + l.qty),
);

/// The cart with products and makers loaded, grouped by maker. Lines whose
/// product is gone are left out (and stay in the cart until removed).
final cartGroupsProvider = FutureProvider.autoDispose<List<CartGroup>>((
  ref,
) async {
  final List<CartLine> lines = ref.watch(cartProvider);
  final List<CartItem> items = <CartItem>[];
  for (final CartLine l in lines) {
    final ProductItem? p = await ref.watch(
      productItemProvider(l.productId).future,
    );
    if (p != null) items.add(CartItem(product: p, qty: l.qty));
  }
  final Map<String, ArtisanItem> sellers = <String, ArtisanItem>{};
  for (final CartItem i in items) {
    final String id = i.product.artisan!.id;
    if (sellers.containsKey(id)) continue;
    final ArtisanItem? a = await ref.watch(artisanItemProvider(id).future);
    if (a != null) sellers[id] = a;
  }
  return groupBySeller(items, sellers: sellers);
});

/// Cart lines whose product could not be loaded (removed or unpublished).
final cartMissingProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  final List<CartLine> lines = ref.watch(cartProvider);
  return <String>[
    for (final CartLine l in lines)
      if (await ref.watch(productItemProvider(l.productId).future) == null)
        l.productId,
  ];
});

/// Saved delivery addresses, on the phone only (never backed up).
class AddressBook extends Notifier<List<Address>> {
  static const String storageKey = 'addresses_v1';
  static const int max = 5;

  @override
  List<Address> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <Address>[];
    try {
      final Object? list = jsonDecode(raw);
      if (list is! List) return const <Address>[];
      return <Address>[for (final Object? v in list) ?Address.tryFrom(v)];
    } catch (_) {
      return const <Address>[];
    }
  }

  Future<void> _save(List<Address> next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object>[for (final Address a in next) a.toJson()]),
        );
  }

  /// Puts [a] first (the default), replacing [old] if given.
  Future<void> put(Address a, {Address? old}) => _save(
    <Address>[
      a,
      for (final Address x in state)
        if (x != a && x != old) x,
    ].take(max).toList(),
  );

  Future<void> remove(Address a) => _save(<Address>[
    for (final Address x in state)
      if (x != a) x,
  ]);
}

final addressBookProvider = NotifierProvider<AddressBook, List<Address>>(
  AddressBook.new,
);

/// The signed-in buyer's orders.
final myOrdersProvider = FutureProvider.autoDispose<List<ShopOrder>>((
  ref,
) async {
  final User? user = ref.watch(currentUserProvider);
  if (user == null) return const <ShopOrder>[];
  return ref.watch(shopRepositoryProvider).mine(user.uid);
});

final orderProvider = FutureProvider.autoDispose.family<ShopOrder?, String>(
  (ref, id) => ref.watch(shopRepositoryProvider).order(id),
);
