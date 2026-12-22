import '../../../models/artisan_item.dart';
import '../../../models/product_item.dart';

/// The shop: a cart kept on the phone, one order per maker, paid to the
/// maker's own UPI ID or in cash on delivery.
///
/// Prices come only from the published product (`priceInr`), and the
/// database rules check every order's lines and totals against them, so a
/// changed app cannot set its own prices.

/// Most different items in one order (the rules check each one).
const int maxOrderLines = 5;

/// Most pieces of one item in one order.
const int maxQty = 10;

/// One item in the cart.
class CartLine {
  const CartLine({required this.productId, required this.qty});

  final String productId;
  final int qty;

  CartLine withQty(int q) => CartLine(productId: productId, qty: q);

  Map<String, Object> toJson() => <String, Object>{'id': productId, 'qty': qty};

  static CartLine? tryFrom(Object? v) {
    if (v is! Map) return null;
    final Object? id = v['id'];
    final Object? qty = v['qty'];
    if (id is! String || id.isEmpty || qty is! int) return null;
    return CartLine(productId: id, qty: qty.clamp(1, maxQty));
  }
}

/// A cart line with its product loaded.
class CartItem {
  const CartItem({required this.product, required this.qty});

  final ProductItem product;
  final int qty;

  int get price => product.priceInr ?? 0;
  int get lineTotal => price * qty;

  /// Most the maker can sell now (stock, or [maxQty]).
  int get maxAllowed {
    final int? stock = product.stock;
    return stock == null ? maxQty : stock.clamp(0, maxQty);
  }
}

/// The cart's items from one maker: they become one order.
class CartGroup {
  const CartGroup({
    required this.sellerId,
    required this.sellerName,
    required this.items,
    this.seller,
  });

  final String sellerId;
  final String sellerName;
  final List<CartItem> items;

  /// The maker's record, once loaded (shipping, cash on delivery).
  final ArtisanItem? seller;

  int get itemsTotal =>
      items.fold(0, (int sum, CartItem i) => sum + i.lineTotal);
  int get pieces => items.fold(0, (int sum, CartItem i) => sum + i.qty);
  int get shipping => seller?.shippingInr ?? 0;
  int get total => itemsTotal + shipping;

  /// Why this group cannot be ordered yet, or null when it can.
  CartProblem? get problem {
    if (items.length > maxOrderLines) return CartProblem.tooManyLines;
    for (final CartItem i in items) {
      if (!i.product.canBuy) return CartProblem.unavailable;
      if (i.qty > i.maxAllowed) return CartProblem.notEnoughStock;
    }
    if (seller != null && !seller!.takesOrders) {
      return CartProblem.sellerClosed;
    }
    return null;
  }
}

enum CartProblem { tooManyLines, unavailable, notEnoughStock, sellerClosed }

/// Groups cart items by maker, keeping the cart's order.
List<CartGroup> groupBySeller(
  List<CartItem> items, {
  Map<String, ArtisanItem> sellers = const <String, ArtisanItem>{},
}) {
  final Map<String, List<CartItem>> by = <String, List<CartItem>>{};
  final Map<String, String> names = <String, String>{};
  for (final CartItem i in items) {
    final String? id = i.product.artisan?.id;
    if (id == null) continue;
    (by[id] ??= <CartItem>[]).add(i);
    names[id] ??= i.product.artisan!.title.gu;
  }
  return <CartGroup>[
    for (final MapEntry<String, List<CartItem>> e in by.entries)
      CartGroup(
        sellerId: e.key,
        sellerName: sellers[e.key]?.name.gu ?? names[e.key]!,
        items: e.value,
        seller: sellers[e.key],
      ),
  ];
}

/// A delivery address. Kept on the phone, and copied into each order.
class Address {
  const Address({
    required this.name,
    required this.phone,
    required this.line1,
    this.line2,
    required this.city,
    this.district,
    this.state = 'Gujarat',
    required this.pin,
  });

  final String name;
  final String phone;
  final String line1;
  final String? line2;
  final String city;
  final String? district;
  final String state;
  final String pin;

  /// Ten-digit Indian mobile number, without +91.
  static final RegExp phoneRe = RegExp(r'^[6-9][0-9]{9}$');

  /// Six-digit PIN code.
  static final RegExp pinRe = RegExp(r'^[1-9][0-9]{5}$');

  static String digits(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

  /// Indian mobile number from what was typed (spaces, +91 or 0 dropped).
  static String normalPhone(String s) {
    String d = digits(s);
    if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
    if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
    return d;
  }

  bool get isValid =>
      name.trim().length >= 2 &&
      name.length <= 60 &&
      phoneRe.hasMatch(phone) &&
      line1.trim().length >= 3 &&
      line1.length <= 120 &&
      (line2 == null || line2!.length <= 120) &&
      city.trim().length >= 2 &&
      city.length <= 60 &&
      (district == null || district!.length <= 60) &&
      state.trim().length >= 2 &&
      state.length <= 40 &&
      pinRe.hasMatch(pin);

  /// One line, for lists.
  String get oneLine => <String?>[
    line1,
    line2,
    city,
    district,
    '$state $pin',
  ].where((String? s) => s != null && s.trim().isNotEmpty).join(', ');

  Map<String, String> toJson() => <String, String>{
    'name': name.trim(),
    'phone': phone,
    'line1': line1.trim(),
    if (line2 != null && line2!.trim().isNotEmpty) 'line2': line2!.trim(),
    'city': city.trim(),
    if (district != null && district!.trim().isNotEmpty)
      'district': district!.trim(),
    'state': state.trim(),
    'pin': pin,
  };

  static Address? tryFrom(Object? v) {
    if (v is! Map) return null;
    String? s(String k) => v[k] is String ? v[k] as String : null;
    final String? name = s('name'), phone = s('phone'), line1 = s('line1');
    final String? city = s('city'), pin = s('pin');
    if (name == null ||
        phone == null ||
        line1 == null ||
        city == null ||
        pin == null) {
      return null;
    }
    return Address(
      name: name,
      phone: phone,
      line1: line1,
      line2: s('line2'),
      city: city,
      district: s('district'),
      state: s('state') ?? 'Gujarat',
      pin: pin,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Address && other.toJson().toString() == toJson().toString();

  @override
  int get hashCode => toJson().toString().hashCode;
}

enum PaymentMethod {
  /// Paid straight to the maker's UPI ID from the buyer's UPI app.
  upi,

  /// Cash on delivery.
  cod,

  /// Card, UPI and netbanking through Razorpay. Not offered yet: it needs a
  /// merchant account and a small server to create and confirm payments.
  razorpay,
}

/// Turned on once the Razorpay account and server exist.
const bool razorpayEnabled = false;

enum OrderStatus { placed, confirmed, packed, shipped, delivered, cancelled }

/// The steps an order moves through, in order (cancelled is apart).
const List<OrderStatus> orderSteps = <OrderStatus>[
  OrderStatus.placed,
  OrderStatus.confirmed,
  OrderStatus.packed,
  OrderStatus.shipped,
  OrderStatus.delivered,
];

enum PaymentState {
  /// Not paid yet (cash on delivery, or UPI not yet sent).
  pending,

  /// The buyer says they paid by UPI and gave the reference number.
  claimed,

  /// The maker or the team saw the money arrive.
  paid,

  refunded,
}

/// UPI transaction reference (UTR): 6 to 30 letters or digits.
final RegExp utrRe = RegExp(r'^[A-Za-z0-9]{6,30}$');

/// A UPI ID such as "name@okbank".
final RegExp upiRe = RegExp(r'^[A-Za-z0-9._-]{2,256}@[A-Za-z]{2,64}$');

/// One line of a placed order, as it was bought.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.price,
    required this.qty,
  });

  final String productId;
  final String name;
  final int price;
  final int qty;

  int get total => price * qty;

  Map<String, Object> toJson() => <String, Object>{
    'pid': productId,
    'name': name,
    'price': price,
    'qty': qty,
  };

  static OrderLine? tryFrom(Object? v) {
    if (v is! Map) return null;
    final Object? id = v['pid'], name = v['name'];
    final Object? price = v['price'], qty = v['qty'];
    if (id is! String || name is! String || price is! int || qty is! int) {
      return null;
    }
    return OrderLine(productId: id, name: name, price: price, qty: qty);
  }
}

/// A placed order, read back from the database.
class ShopOrder {
  const ShopOrder({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.lines,
    required this.itemsTotal,
    required this.shipping,
    required this.total,
    required this.method,
    required this.status,
    required this.payment,
    required this.address,
    this.note,
    this.utr,
    this.courier,
    this.tracking,
    this.sellerNote,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String sellerId;
  final String sellerName;
  final List<OrderLine> lines;
  final int itemsTotal;
  final int shipping;
  final int total;
  final PaymentMethod method;
  final OrderStatus status;
  final PaymentState payment;
  final Address address;
  final String? note;
  final String? utr;
  final String? courier;
  final String? tracking;
  final String? sellerNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Short number to quote to the maker, e.g. "GS-7F3K2Q".
  String get shortId =>
      'GS-${id.length > 6 ? id.substring(0, 6) : id}'.toUpperCase();

  bool get canCancel => status == OrderStatus.placed;

  bool get needsUpiPayment =>
      method == PaymentMethod.upi &&
      payment == PaymentState.pending &&
      status != OrderStatus.cancelled;

  int get pieces => lines.fold(0, (int s, OrderLine l) => s + l.qty);

  static ShopOrder? tryFrom(String id, Map<String, dynamic> d) {
    final Address? address = Address.tryFrom(d['address']);
    final Object? lines = d['lines'];
    final PaymentMethod? method = PaymentMethod.values.asNameMap()[d['method']];
    final OrderStatus? status = OrderStatus.values.asNameMap()[d['status']];
    final PaymentState? payment = PaymentState.values.asNameMap()[d['payment']];
    int? n(String k) => d[k] is int ? d[k] as int : null;
    String? s(String k) =>
        d[k] is String && (d[k] as String).isNotEmpty ? d[k] as String : null;
    if (address == null ||
        lines is! List ||
        method == null ||
        status == null ||
        payment == null ||
        n('total') == null ||
        s('sellerId') == null) {
      return null;
    }
    return ShopOrder(
      id: id,
      sellerId: s('sellerId')!,
      sellerName: s('sellerName') ?? '',
      lines: <OrderLine>[for (final Object? l in lines) ?OrderLine.tryFrom(l)],
      itemsTotal: n('itemsTotal') ?? n('total')!,
      shipping: n('shipping') ?? 0,
      total: n('total')!,
      method: method,
      status: status,
      payment: payment,
      address: address,
      note: s('note'),
      utr: s('utr'),
      courier: s('courier'),
      tracking: s('tracking'),
      sellerNote: s('sellerNote'),
      createdAt: d['createdAt'] is DateTime ? d['createdAt'] as DateTime : null,
      updatedAt: d['updatedAt'] is DateTime ? d['updatedAt'] as DateTime : null,
    );
  }
}

/// What the app sends to place one order. The rules check all of it.
Map<String, Object> orderJson({
  required String uid,
  required CartGroup group,
  required Address address,
  required PaymentMethod method,
  String? note,
  required String lang,
}) => <String, Object>{
  'uid': uid,
  'sellerId': group.sellerId,
  'sellerName': group.sellerName.length > 120
      ? group.sellerName.substring(0, 120)
      : group.sellerName,
  'lines': <Map<String, Object>>[
    for (final CartItem i in group.items)
      OrderLine(
        productId: i.product.id,
        name: _cut(i.product.name.gu, 120),
        price: i.price,
        qty: i.qty,
      ).toJson(),
  ],
  'itemsTotal': group.itemsTotal,
  'shipping': group.shipping,
  'total': group.total,
  'method': method.name,
  'status': OrderStatus.placed.name,
  'payment': PaymentState.pending.name,
  'address': address.toJson(),
  if (note != null && note.trim().isNotEmpty) 'note': _cut(note.trim(), 300),
  'lang': lang == 'en' ? 'en' : 'gu',
};

String _cut(String s, int max) => s.length > max ? s.substring(0, max) : s;

/// A UPI payment link that opens the buyer's UPI app with the maker, the
/// amount and the order number filled in.
Uri upiPayUri({
  required String upiId,
  required String payee,
  required int amount,
  required String orderRef,
}) => Uri(
  scheme: 'upi',
  host: 'pay',
  queryParameters: <String, String>{
    'pa': upiId,
    'pn': payee,
    'am': '$amount.00',
    'cu': 'INR',
    'tn': 'Gujarat Safar $orderRef',
  },
);

/// "1,25,000": Indian grouping (lakh, crore).
String groupIndian(int n) {
  final String s = n.abs().toString();
  if (s.length <= 3) return n < 0 ? '-$s' : s;
  final String last3 = s.substring(s.length - 3);
  String rest = s.substring(0, s.length - 3);
  final List<String> parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${n < 0 ? '-' : ''}${parts.join(',')},$last3';
}
