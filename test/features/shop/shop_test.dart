import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/shop/application/shop_providers.dart';
import 'package:gujarat_safar/features/shop/domain/shop.dart';
import 'package:gujarat_safar/models/artisan_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only; not real makers, items or prices.
const FeaturedItem _maker = FeaturedItem(
  id: 'maker-one',
  title: LocalizedText(gu: 'TEST MAKER'),
);

ProductItem _item(
  String id, {
  int? price = 500,
  int? stock,
  bool sellable = true,
  FeaturedItem? maker = _maker,
}) => ProductItem(
  id: id,
  name: LocalizedText(gu: 'TEST $id'),
  priceInr: price,
  stock: stock,
  sellable: sellable,
  artisan: maker,
);

const Address _home = Address(
  name: 'TEST BUYER',
  phone: '9876543210',
  line1: 'TEST LINE',
  city: 'TEST CITY',
  pin: '380001',
);

void main() {
  test('Indian grouping of rupees', () {
    expect(groupIndian(0), '0');
    expect(groupIndian(950), '950');
    expect(groupIndian(1250), '1,250');
    expect(groupIndian(125000), '1,25,000');
    expect(groupIndian(12500000), '1,25,00,000');
  });

  test('an item can be bought only when the maker is selling it', () {
    expect(_item('a').canBuy, isTrue);
    expect(_item('a', sellable: false).canBuy, isFalse);
    expect(_item('a', price: null).canBuy, isFalse);
    expect(_item('a', maker: null).canBuy, isFalse);
    expect(_item('a', stock: 0).canBuy, isFalse);
    expect(_item('a', stock: 2).canBuy, isTrue);
  });

  test('cart groups one order per maker, with delivery and problems', () {
    const FeaturedItem other = FeaturedItem(
      id: 'maker-two',
      title: LocalizedText(gu: 'TEST TWO'),
    );
    final List<CartGroup> groups = groupBySeller(
      <CartItem>[
        CartItem(product: _item('a'), qty: 2),
        CartItem(product: _item('b', maker: other), qty: 1),
        CartItem(product: _item('c', price: 250), qty: 1),
      ],
      sellers: <String, ArtisanItem>{
        'maker-one': const ArtisanItem(
          id: 'maker-one',
          name: LocalizedText(gu: 'TEST MAKER'),
          takesOrders: true,
          shippingInr: 80,
        ),
      },
    );
    expect(groups.map((CartGroup g) => g.sellerId), <String>[
      'maker-one',
      'maker-two',
    ]);
    final CartGroup one = groups.first;
    expect(one.itemsTotal, 1250);
    expect(one.shipping, 80);
    expect(one.total, 1330);
    expect(one.pieces, 3);
    expect(one.problem, isNull);

    final CartGroup low = groupBySeller(<CartItem>[
      CartItem(product: _item('a', stock: 1), qty: 2),
    ]).single;
    expect(low.problem, CartProblem.notEnoughStock);

    final CartGroup closed = groupBySeller(
      <CartItem>[CartItem(product: _item('a'), qty: 1)],
      sellers: <String, ArtisanItem>{
        'maker-one': const ArtisanItem(
          id: 'maker-one',
          name: LocalizedText(gu: 'TEST MAKER'),
        ),
      },
    ).single;
    expect(closed.problem, CartProblem.sellerClosed);

    final CartGroup many = groupBySeller(<CartItem>[
      for (int i = 0; i <= maxOrderLines; i++)
        CartItem(product: _item('p$i'), qty: 1),
    ]).single;
    expect(many.problem, CartProblem.tooManyLines);
  });

  test('address checks Indian phone and PIN', () {
    expect(_home.isValid, isTrue);
    expect(Address.normalPhone('+91 98765 43210'), '9876543210');
    expect(Address.normalPhone('098765 43210'), '9876543210');
    expect(
      const Address(
        name: 'TEST BUYER',
        phone: '1234567890',
        line1: 'TEST LINE',
        city: 'TEST CITY',
        pin: '380001',
      ).isValid,
      isFalse,
    );
    expect(
      const Address(
        name: 'TEST BUYER',
        phone: '9876543210',
        line1: 'TEST LINE',
        city: 'TEST CITY',
        pin: '012345',
      ).isValid,
      isFalse,
    );
    expect(Address.tryFrom(_home.toJson()), _home);
  });

  test('the order sent to the database matches the cart', () {
    final CartGroup g = groupBySeller(
      <CartItem>[CartItem(product: _item('a'), qty: 2)],
      sellers: <String, ArtisanItem>{
        'maker-one': const ArtisanItem(
          id: 'maker-one',
          name: LocalizedText(gu: 'TEST MAKER'),
          takesOrders: true,
          shippingInr: 60,
        ),
      },
    ).single;
    final Map<String, Object> o = orderJson(
      uid: 'u1',
      group: g,
      address: _home,
      method: PaymentMethod.upi,
      note: '  ',
      lang: 'gu',
    );
    expect(o['sellerId'], 'maker-one');
    expect(o['itemsTotal'], 1000);
    expect(o['shipping'], 60);
    expect(o['total'], 1060);
    expect(o['status'], 'placed');
    expect(o['payment'], 'pending');
    expect(o['method'], 'upi');
    expect(o.containsKey('note'), isFalse);
    expect((o['lines']! as List<Object>).length, 1);
  });

  test('UPI link carries the maker, amount and order number', () {
    final Uri u = upiPayUri(
      upiId: 'test@okbank',
      payee: 'TEST MAKER',
      amount: 1060,
      orderRef: 'GS-ABC123',
    );
    expect(u.scheme, 'upi');
    expect(u.host, 'pay');
    expect(u.queryParameters['pa'], 'test@okbank');
    expect(u.queryParameters['am'], '1060.00');
    expect(u.queryParameters['cu'], 'INR');
    expect(u.queryParameters['tn'], contains('GS-ABC123'));
    expect(upiRe.hasMatch('test@okbank'), isTrue);
    expect(upiRe.hasMatch('not an id'), isFalse);
    expect(utrRe.hasMatch('412345678901'), isTrue);
    expect(utrRe.hasMatch('12'), isFalse);
  });

  test('cart is kept on the phone and capped per item', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    final CartController cart = c.read(cartProvider.notifier);
    cart.add('a');
    cart.add('a', qty: 3);
    cart.add('b');
    expect(c.read(cartCountProvider), 5);
    expect(cart.qtyOf('a'), 4);
    cart.setQty('a', 99);
    expect(cart.qtyOf('a'), maxQty);
    cart.setQty('b', 0);
    expect(cart.qtyOf('b'), 0);
    expect(prefs.getString('cart_v1'), contains('"a"'));

    // A fresh start reads the same cart back.
    final ProviderContainer again = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(again.dispose);
    expect(again.read(cartCountProvider), maxQty);
  });
}
