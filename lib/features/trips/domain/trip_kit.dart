import '../../../models/place_info.dart';
import '../../../models/trip.dart';
import 'trip_checks.dart';

/// Ready-made packing items. Each is shown in the user's language from the
/// app's translations, so the list follows a language change.
enum PackItem {
  // Always.
  idCard,
  phoneCharger,
  powerBank,
  medicines,
  waterBottle,
  cash,
  // Winter, November to February.
  woollens,
  // Hot months, March to June.
  sunHat,
  sunscreen,
  cottonClothes,
  // Monsoon, July to October.
  umbrella,
  rainShoes,
  // Temples.
  templeClothes,
  slipOnShoes,
  // Wildlife.
  binoculars,
  safariPermit,
  earthColours,
  // Desert and the Rann.
  sunglasses,
  lipBalm,
  rannPermit,
  // Beaches.
  swimwear,
  // Hills and walks.
  walkingShoes,
}

enum PackGroup {
  always,
  winter,
  summer,
  monsoon,
  temples,
  wildlife,
  desert,
  beach,
  hills,
}

const Map<PackGroup, List<PackItem>> packGroups = <PackGroup, List<PackItem>>{
  PackGroup.always: <PackItem>[
    PackItem.idCard,
    PackItem.phoneCharger,
    PackItem.powerBank,
    PackItem.medicines,
    PackItem.waterBottle,
    PackItem.cash,
  ],
  PackGroup.winter: <PackItem>[PackItem.woollens],
  PackGroup.summer: <PackItem>[
    PackItem.sunHat,
    PackItem.sunscreen,
    PackItem.cottonClothes,
  ],
  PackGroup.monsoon: <PackItem>[PackItem.umbrella, PackItem.rainShoes],
  PackGroup.temples: <PackItem>[PackItem.templeClothes, PackItem.slipOnShoes],
  PackGroup.wildlife: <PackItem>[
    PackItem.binoculars,
    PackItem.safariPermit,
    PackItem.earthColours,
  ],
  PackGroup.desert: <PackItem>[
    PackItem.sunglasses,
    PackItem.lipBalm,
    PackItem.rannPermit,
  ],
  PackGroup.beach: <PackItem>[PackItem.swimwear],
  PackGroup.hills: <PackItem>[PackItem.walkingShoes],
};

/// The packing groups that fit [trip]: by its months (all seasons when it
/// has no dates) and the kinds of its stops.
List<PackGroup> packGroupsFor(Trip trip, Map<String, StopFacts> facts) {
  final Set<int> months = <int>{
    if (trip.startDate != null)
      for (int d = 0; d < trip.days.length; d++) trip.dateOfDay(d)!.month,
  };
  bool any(bool Function(StopFacts f) test) => trip.days
      .expand((List<TripStop> d) => d)
      .any((TripStop s) => facts[s.id] != null && test(facts[s.id]!));
  return <PackGroup>[
    PackGroup.always,
    if (months.isEmpty || months.any((int m) => m >= 11 || m <= 2))
      PackGroup.winter,
    if (months.isEmpty || months.any((int m) => m >= 3 && m <= 6))
      PackGroup.summer,
    if (months.isEmpty || months.any((int m) => m >= 7 && m <= 10))
      PackGroup.monsoon,
    if (any((StopFacts f) => f.isHoly)) PackGroup.temples,
    if (any(
      (StopFacts f) =>
          f.placeKind == PlKind.wildlife || f.placeKind == PlKind.birds,
    ))
      PackGroup.wildlife,
    if (any((StopFacts f) => f.placeKind == PlKind.desert)) PackGroup.desert,
    if (any(
      (StopFacts f) =>
          f.placeKind == PlKind.beach || f.placeKind == PlKind.island,
    ))
      PackGroup.beach,
    if (any(
      (StopFacts f) =>
          f.placeKind == PlKind.hill || f.placeKind == PlKind.waterfall,
    ))
      PackGroup.hills,
  ];
}

/// A line on the packing list: a ready-made [item], or the user's own
/// [text].
class PackLine {
  const PackLine({this.item, this.text, this.packed = false});

  final PackItem? item;
  final String? text;
  final bool packed;

  String get key => item != null ? 'i:${item!.name}' : 't:$text';

  PackLine copyWith({bool? packed}) =>
      PackLine(item: item, text: text, packed: packed ?? this.packed);

  Map<String, Object?> toJson() => <String, Object?>{
    if (item != null) 'i': item!.name,
    if (text != null) 't': text,
    if (packed) 'p': true,
  };

  static PackLine? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final PackItem? item = PackItem.values.asNameMap()[json['i']];
    final Object? t = json['t'];
    final String? text = t is String && t.trim().isNotEmpty
        ? t.trim().substring(0, t.trim().length.clamp(0, TripKit.maxText))
        : null;
    if (item == null && text == null) return null;
    return PackLine(
      item: item,
      text: item == null ? text : null,
      packed: json['p'] == true,
    );
  }
}

enum SpendKind { travel, stay, food, tickets, shopping, other }

/// Money spent on the trip, in whole rupees, paid by one person and shared
/// equally by everyone on the trip.
class Expense {
  const Expense({
    required this.id,
    required this.what,
    required this.rupees,
    required this.kind,
    required this.paidBy,
    this.day,
  });

  final String id;
  final String what;
  final int rupees;
  final SpendKind kind;

  /// Index into [TripKit.people].
  final int paidBy;

  /// The trip day (from 0), if given.
  final int? day;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'w': what,
    'r': rupees,
    'k': kind.name,
    'by': paidBy,
    if (day != null) 'd': day,
  };

  static Expense? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final Object? id = json['id'];
    final Object? w = json['w'];
    final Object? r = json['r'];
    final Object? by = json['by'];
    final SpendKind? k = SpendKind.values.asNameMap()[json['k']];
    if (id is! String || w is! String || r is! int || by is! int || k == null) {
      return null;
    }
    if (r <= 0 || r > TripKit.maxRupees || by < 0) return null;
    final Object? d = json['d'];
    return Expense(
      id: id,
      what: w.length > TripKit.maxText ? w.substring(0, TripKit.maxText) : w,
      rupees: r,
      kind: k,
      paidBy: by,
      day: d is int && d >= 0 && d < Trip.maxDays ? d : null,
    );
  }
}

/// One payment that settles the trip: [from] pays [to] [rupees].
typedef Settlement = ({int from, int to, int rupees});

/// The packing list, the people and the money of one trip.
class TripKit {
  const TripKit({
    this.packing = const <PackLine>[],
    this.started = false,
    this.people = const <String>[],
    this.expenses = const <Expense>[],
  });

  static const int maxLines = 80;
  static const int maxPeople = 12;
  static const int maxExpenses = 300;
  static const int maxText = 80;
  static const int maxRupees = 10000000;

  final List<PackLine> packing;

  /// Whether the ready-made list was added once (so deleting all its lines
  /// doesn't bring them back).
  final bool started;

  /// Names of the people sharing the costs; empty means only "me".
  final List<String> people;
  final List<Expense> expenses;

  bool get isEmpty =>
      packing.isEmpty && !started && people.isEmpty && expenses.isEmpty;

  int get packedCount => packing.where((PackLine l) => l.packed).length;

  int get total => expenses.fold<int>(0, (int n, Expense e) => n + e.rupees);

  /// How many people share: the named ones, at least one.
  int get headCount => people.isEmpty ? 1 : people.length;

  Map<SpendKind, int> byKind() => <SpendKind, int>{
    for (final SpendKind k in SpendKind.values)
      if (expenses.any((Expense e) => e.kind == k))
        k: expenses
            .where((Expense e) => e.kind == k)
            .fold<int>(0, (int n, Expense e) => n + e.rupees),
  };

  /// What each person paid.
  List<int> paidByPerson() {
    final List<int> paid = List<int>.filled(headCount, 0);
    for (final Expense e in expenses) {
      if (e.paidBy < headCount) paid[e.paidBy] += e.rupees;
    }
    return paid;
  }

  /// Paid minus fair share, in paise so equal shares stay exact.
  List<int> balancesPaise() {
    final List<int> paid = paidByPerson();
    final int totalPaise = paid.fold<int>(0, (int n, int p) => n + p) * 100;
    final int share = totalPaise ~/ headCount;
    int rest = totalPaise - share * headCount;
    return <int>[
      for (int i = 0; i < headCount; i++)
        paid[i] * 100 - share - (rest-- > 0 ? 1 : 0),
    ];
  }

  /// The fewest simple payments, largest first, that even everyone out.
  /// Amounts are rounded to whole rupees; differences under a rupee are
  /// left out.
  List<Settlement> settle() {
    final List<int> bal = balancesPaise();
    final List<Settlement> out = <Settlement>[];
    while (true) {
      int debtor = -1, creditor = -1;
      for (int i = 0; i < bal.length; i++) {
        if (debtor < 0 || bal[i] < bal[debtor]) debtor = i;
        if (creditor < 0 || bal[i] > bal[creditor]) creditor = i;
      }
      if (debtor < 0 || bal[debtor] > -100 || bal[creditor] < 100) break;
      final int pay = -bal[debtor] < bal[creditor]
          ? -bal[debtor]
          : bal[creditor];
      bal[debtor] += pay;
      bal[creditor] -= pay;
      out.add((from: debtor, to: creditor, rupees: (pay / 100).round()));
    }
    return out;
  }

  TripKit copyWith({
    List<PackLine>? packing,
    bool? started,
    List<String>? people,
    List<Expense>? expenses,
  }) => TripKit(
    packing: packing ?? this.packing,
    started: started ?? this.started,
    people: people ?? this.people,
    expenses: expenses ?? this.expenses,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    if (packing.isNotEmpty)
      'pack': <Object?>[for (final PackLine l in packing) l.toJson()],
    if (started) 'started': true,
    if (people.isNotEmpty) 'people': people,
    if (expenses.isNotEmpty)
      'spend': <Object?>[for (final Expense e in expenses) e.toJson()],
  };

  static TripKit fromJson(Object? json) {
    if (json is! Map) return const TripKit();
    final Object? pack = json['pack'];
    final Object? people = json['people'];
    final Object? spend = json['spend'];
    final List<String> names = <String>[
      if (people is List)
        for (final Object? p in people.take(maxPeople))
          if (p is String && p.trim().isNotEmpty)
            p.trim().length > 40 ? p.trim().substring(0, 40) : p.trim(),
    ];
    final int heads = names.isEmpty ? 1 : names.length;
    return TripKit(
      packing: <PackLine>[
        if (pack is List)
          ...pack
              .take(maxLines)
              .map(PackLine.tryFromJson)
              .whereType<PackLine>(),
      ],
      started: json['started'] == true,
      people: names,
      expenses: <Expense>[
        if (spend is List)
          ...spend
              .take(maxExpenses)
              .map(Expense.tryFromJson)
              .whereType<Expense>()
              .where((Expense e) => e.paidBy < heads),
      ],
    );
  }
}

/// A booking kept on the phone only: a bus, train or flight, a room, a
/// safari or permit. [reference] is the PNR or booking number.
enum BookingKind { bus, train, flight, stay, safari, permit, other }

class Booking {
  const Booking({
    required this.id,
    required this.kind,
    required this.title,
    this.reference = '',
    this.note = '',
    this.day,
  });

  static const int maxText = 120;

  final String id;
  final BookingKind kind;
  final String title;
  final String reference;
  final String note;
  final int? day;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'k': kind.name,
    't': title,
    if (reference.isNotEmpty) 'ref': reference,
    if (note.isNotEmpty) 'n': note,
    if (day != null) 'd': day,
  };

  static String _cap(Object? v, int max) {
    if (v is! String) return '';
    final String t = v.trim();
    return t.length > max ? t.substring(0, max) : t;
  }

  static Booking? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final Object? id = json['id'];
    final BookingKind? k = BookingKind.values.asNameMap()[json['k']];
    final String title = _cap(json['t'], maxText);
    if (id is! String || k == null || title.isEmpty) return null;
    final Object? d = json['d'];
    return Booking(
      id: id,
      kind: k,
      title: title,
      reference: _cap(json['ref'], 60),
      note: _cap(json['n'], 300),
      day: d is int && d >= 0 && d < Trip.maxDays ? d : null,
    );
  }
}

/// A long run of digits, like a card, Aadhaar or bank number, which should
/// not be stored here. PNRs (10 digits) and booking codes are fine.
bool looksLikeIdNumber(String text) =>
    RegExp(r'(?:\d[ -]?){12,}').hasMatch(text);
