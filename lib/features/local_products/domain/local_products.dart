import 'dart:math' as math;

import '../../../models/culture_item.dart';
import '../../../models/local_product_info.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';

/// Loads every published local product.
abstract interface class LocalProductsRepository {
  Future<List<LpEntry>> loadAll();
}

class EmptyLocalProductsRepository implements LocalProductsRepository {
  const EmptyLocalProductsRepository();

  @override
  Future<List<LpEntry>> loadAll() async => const <LpEntry>[];
}

/// A published local product, with the list-only details.
class LpEntry {
  const LpEntry({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  LocalProductInfo get info => item.localProduct ?? const LocalProductInfo();
  LpKind? get kind => info.kind;
  Region? get region => info.region;
  String? get image => thumbUrl ?? item.imageUrl;
  bool get isGi => info.isGi;

  /// In season in [month] (1 to 12): only produce with months set.
  bool inSeason(int month) => info.months.contains(month);
}

/// Featured first, then GI products by the year they were registered,
/// then the rest by name.
List<LpEntry> sortProducts(List<LpEntry> all) => List<LpEntry>.of(all)
  ..sort((LpEntry a, LpEntry b) {
    if (a.featured != b.featured) return a.featured ? -1 : 1;
    if (a.isGi != b.isGi) return a.isGi ? -1 : 1;
    final int byYear = (a.info.giYear ?? 9999).compareTo(b.info.giYear ?? 9999);
    return byYear != 0 ? byYear : a.title.gu.compareTo(b.title.gu);
  });

/// GI products, oldest registration first.
List<LpEntry> giProducts(List<LpEntry> all) =>
    <LpEntry>[
      for (final LpEntry e in all)
        if (e.isGi) e,
    ]..sort((LpEntry a, LpEntry b) {
      final int byYear = (a.info.giYear ?? 9999).compareTo(
        b.info.giYear ?? 9999,
      );
      return byYear != 0 ? byYear : a.info.giNo!.compareTo(b.info.giNo!);
    });

List<LpEntry> ofKind(List<LpEntry> all, LpKind k) => <LpEntry>[
  for (final LpEntry e in all)
    if (e.kind == k) e,
];

List<LpEntry> inRegion(List<LpEntry> all, Region r) => <LpEntry>[
  for (final LpEntry e in all)
    if (e.region == r) e,
];

List<LpEntry> inSeason(List<LpEntry> all, int month) => <LpEntry>[
  for (final LpEntry e in all)
    if (e.inSeason(month)) e,
];

/// The kinds that have at least one product, in their order.
List<LpKind> kindsPresent(List<LpEntry> all) => <LpKind>[
  for (final LpKind k in LpKind.values)
    if (all.any((LpEntry e) => e.kind == k)) k,
];

/// Every word typed must appear in the name, town, district, makers or
/// materials.
bool lpMatches(LpEntry e, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final String hay = <String?>[
    e.title.gu,
    e.title.en,
    e.info.town?.gu,
    e.info.town?.en,
    e.info.district?.gu,
    e.info.district?.en,
    e.info.makers?.gu,
    e.info.makers?.en,
    for (final LocalizedText m in e.info.materials) ...<String?>[m.gu, m.en],
  ].whereType<String>().join(' ').toLowerCase();
  return q.split(RegExp(r'\s+')).every(hay.contains);
}

/// A line of text and the product it is about.
typedef LpLine = ({LpEntry product, LocalizedText text});

/// Every "did you know" fact.
List<LpLine> allFacts(List<LpEntry> all) => <LpLine>[
  for (final LpEntry e in all)
    for (final LocalizedText f in e.info.facts) (product: e, text: f),
];

/// Every "how to tell the real one" tip.
List<LpLine> allSpotTips(List<LpEntry> all) => <LpLine>[
  for (final LpEntry e in all)
    for (final LocalizedText f in e.info.spot) (product: e, text: f),
];

/// Today's pick out of [count]: the same all day, a different one
/// tomorrow.
int ofTheDay(int count, DateTime day) {
  if (count == 0) return 0;
  final int days = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2026)).inDays;
  return days % count;
}

/// One "where is it from?" question.
class TownQuestion {
  const TownQuestion({
    required this.product,
    required this.answer,
    required this.options,
  });

  final LpEntry product;
  final LocalizedText answer;
  final List<LocalizedText> options;
}

/// Whether there are places enough for the quiz: four different ones.
bool canTownQuiz(List<LpEntry> all) =>
    <String>{
      for (final LpEntry e in all)
        if (e.info.town case final LocalizedText t) t.gu,
    }.length >=
    4;

/// Up to [count] questions on products with a town, four towns to pick
/// from. Wrong answers are other products' towns, never the right one.
List<TownQuestion> townQuiz(
  List<LpEntry> all,
  math.Random random, {
  int count = 8,
}) {
  final Map<String, LocalizedText> towns = <String, LocalizedText>{
    for (final LpEntry e in all)
      if (e.info.town case final LocalizedText t) t.gu: t,
  };
  if (towns.length < 4) return const <TownQuestion>[];
  final List<LpEntry> pool = <LpEntry>[
    for (final LpEntry e in all)
      if (e.info.town != null) e,
  ]..shuffle(random);
  return <TownQuestion>[
    for (final LpEntry e in pool.take(count))
      TownQuestion(
        product: e,
        answer: e.info.town!,
        options: <LocalizedText>[
          e.info.town!,
          ...(towns.values
                  .where((LocalizedText t) => t.gu != e.info.town!.gu)
                  .toList()
                ..shuffle(random))
              .take(3),
        ]..shuffle(random),
      ),
  ];
}

/// Food pages that make good gifts to carry home, if they are published.
/// Ids are the food pages' own (tools/admin/drafts/foods.json).
const List<String> takeHomeFoodIds = <String>[
  'surti-ghari',
  'halvasan',
  'bhavnagari-gathiya',
  'khakhra',
  'chhundo',
  'methiya-keri',
  'khari-sing',
  'sutarfeni',
  'khajli',
  'rajkot-ni-chatni',
  'deshi-penda',
  'khambhati-dabda',
];
