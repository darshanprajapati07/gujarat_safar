import 'dart:math' as math;

import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/place_info.dart';
import '../../../models/region.dart';
import '../../heritage/domain/heritage.dart' show kmBetween;

export '../../heritage/domain/heritage.dart' show factOfDay, kmBetween;

/// Loads every published place.
abstract interface class PlacesRepository {
  Future<List<PlEntry>> loadAll();
}

class EmptyPlacesRepository implements PlacesRepository {
  const EmptyPlacesRepository();

  @override
  Future<List<PlEntry>> loadAll() async => const <PlEntry>[];
}

/// A published place, with the list-only details.
class PlEntry {
  const PlEntry({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  PlaceInfo get info => item.place ?? const PlaceInfo();
  PlKind? get kind => info.kind;
  Region? get region => info.region;
  String? get image => thumbUrl ?? item.imageUrl;
  bool has(PlBadge b) => info.badges.contains(b);
}

/// Featured first, then by name.
List<PlEntry> sortPlaces(List<PlEntry> all) =>
    List<PlEntry>.of(all)..sort((PlEntry a, PlEntry b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      return a.title.gu.compareTo(b.title.gu);
    });

List<PlEntry> ofKind(List<PlEntry> all, PlKind k) => <PlEntry>[
  for (final PlEntry e in all)
    if (e.kind == k) e,
];

List<PlEntry> inRegion(List<PlEntry> all, Region r) => <PlEntry>[
  for (final PlEntry e in all)
    if (e.region == r) e,
];

List<PlEntry> withBadge(List<PlEntry> all, PlBadge b) => <PlEntry>[
  for (final PlEntry e in all)
    if (e.has(b)) e,
];

/// Places the sources say are good to visit in [month] (1 to 12).
List<PlEntry> goodIn(List<PlEntry> all, int month) => <PlEntry>[
  for (final PlEntry e in all)
    if (e.info.goodIn(month)) e,
];

List<PlEntry> featured(List<PlEntry> all) => <PlEntry>[
  for (final PlEntry e in all)
    if (e.featured) e,
];

/// The kinds that have at least one place, in their order.
List<PlKind> kindsPresent(List<PlEntry> all) => <PlKind>[
  for (final PlKind k in PlKind.values)
    if (all.any((PlEntry e) => e.kind == k)) k,
];

/// The badges that at least one place has, in their order.
List<PlBadge> badgesPresent(List<PlEntry> all) => <PlBadge>[
  for (final PlBadge b in PlBadge.values)
    if (all.any((PlEntry e) => e.has(b))) b,
];

/// Every word typed must appear in the name, town, district or place.
bool plMatches(PlEntry e, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final String hay = <String?>[
    e.title.gu,
    e.title.en,
    e.info.city?.gu,
    e.info.city?.en,
    e.info.district?.gu,
    e.info.district?.en,
    e.item.location?.gu,
    e.item.location?.en,
    for (final LocalizedText t in e.item.tags) ...<String?>[t.gu, t.en],
  ].whereType<String>().join(' ').toLowerCase();
  return q.split(RegExp(r'\s+')).every(hay.contains);
}

/// A "did you know" fact and the place it is about.
typedef PlFact = ({PlEntry place, LocalizedText fact});

List<PlFact> allFacts(List<PlEntry> all) => <PlFact>[
  for (final PlEntry e in all)
    for (final LocalizedText f in e.info.facts) (place: e, fact: f),
];

/// The cities one can measure from: places of kind city with a point.
List<PlEntry> hubs(List<PlEntry> all) => <PlEntry>[
  for (final PlEntry e in all)
    if (e.kind == PlKind.city && e.info.hasPoint) e,
];

/// Places with a point within [withinKm] of ([lat], [lng]), nearest
/// first, leaving out [except].
List<(PlEntry, double)> near(
  List<PlEntry> all,
  double lat,
  double lng, {
  String? except,
  double withinKm = 150,
  int count = 30,
}) {
  final List<(PlEntry, double)> out = <(PlEntry, double)>[
    for (final PlEntry e in all)
      if (e.id != except && e.info.hasPoint)
        (e, kmBetween(lat, lng, e.info.lat!, e.info.lng!)),
  ]..removeWhere(((PlEntry, double) x) => x.$2 > withinKm);
  out.sort(((PlEntry, double) a, (PlEntry, double) b) => a.$2.compareTo(b.$2));
  return out.take(count).toList();
}

/// How far a distance band reaches: a day out, a weekend, a long trip.
enum Reach { dayOut, weekend, longer }

Reach reachOf(double km) => km <= 60
    ? Reach.dayOut
    : km <= 150
    ? Reach.weekend
    : Reach.longer;

/// One "which district?" question.
class DistrictQuestion {
  const DistrictQuestion({
    required this.place,
    required this.answer,
    required this.options,
  });

  final PlEntry place;
  final LocalizedText answer;
  final List<LocalizedText> options;
}

/// Whether there are districts enough for the quiz: four different ones.
bool canDistrictQuiz(List<PlEntry> all) =>
    <String>{
      for (final PlEntry e in all)
        if (e.info.district case final LocalizedText d) d.gu,
    }.length >=
    4;

/// Up to [count] questions on places with a district, four to pick from.
/// Wrong answers are other places' districts, never the right one again.
List<DistrictQuestion> districtQuiz(
  List<PlEntry> all,
  math.Random random, {
  int count = 8,
}) {
  final Map<String, LocalizedText> districts = <String, LocalizedText>{
    for (final PlEntry e in all)
      if (e.info.district case final LocalizedText d) d.gu: d,
  };
  if (districts.length < 4) return const <DistrictQuestion>[];
  final List<PlEntry> pool = <PlEntry>[
    for (final PlEntry e in all)
      if (e.info.district != null) e,
  ]..shuffle(random);
  return <DistrictQuestion>[
    for (final PlEntry e in pool.take(count))
      DistrictQuestion(
        place: e,
        answer: e.info.district!,
        options: <LocalizedText>[
          e.info.district!,
          ...(districts.values
                  .where((LocalizedText d) => d.gu != e.info.district!.gu)
                  .toList()
                ..shuffle(random))
              .take(3),
        ]..shuffle(random),
      ),
  ];
}
