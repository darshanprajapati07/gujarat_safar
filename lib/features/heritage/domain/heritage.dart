import 'dart:math' as math;

import '../../../models/culture_item.dart';
import '../../../models/heritage_info.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';

/// Loads every published heritage site.
abstract interface class HeritageRepository {
  Future<List<HerEntry>> loadAll();
}

class EmptyHeritageRepository implements HeritageRepository {
  const EmptyHeritageRepository();

  @override
  Future<List<HerEntry>> loadAll() async => const <HerEntry>[];
}

/// A published heritage site, with the list-only details.
class HerEntry {
  const HerEntry({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  HeritageInfo get info => item.heritage ?? const HeritageInfo();
  HerKind? get kind => info.kind;
  HerEra? get era => info.era;
  Region? get region => info.region;
  String? get image => thumbUrl ?? item.imageUrl;
  bool get isUnesco => info.status == HerStatus.unesco;

  /// Its age in years in [year], when the build year is known.
  int? ageIn(int year) =>
      info.builtYear == null ? null : year - info.builtYear!;
}

/// Oldest first: by age, then by build year, then by name.
List<HerEntry> sortByAge(List<HerEntry> all) =>
    List<HerEntry>.of(all)..sort((HerEntry a, HerEntry b) {
      final int byEra = (a.era?.index ?? 99).compareTo(b.era?.index ?? 99);
      if (byEra != 0) return byEra;
      final int byYear = (a.info.builtYear ?? 99999).compareTo(
        b.info.builtYear ?? 99999,
      );
      return byYear != 0 ? byYear : a.title.gu.compareTo(b.title.gu);
    });

List<HerEntry> ofKind(List<HerEntry> all, HerKind k) => <HerEntry>[
  for (final HerEntry e in all)
    if (e.kind == k) e,
];

List<HerEntry> ofEra(List<HerEntry> all, HerEra era) => <HerEntry>[
  for (final HerEntry e in all)
    if (e.era == era) e,
];

List<HerEntry> inRegion(List<HerEntry> all, Region r) => <HerEntry>[
  for (final HerEntry e in all)
    if (e.region == r) e,
];

/// UNESCO sites first by year listed, then the tentative list.
List<HerEntry> worldHeritage(List<HerEntry> all) =>
    <HerEntry>[
      for (final HerEntry e in all)
        if (e.isUnesco) e,
    ]..sort(
      (HerEntry a, HerEntry b) =>
          (a.info.statusYear ?? 9999).compareTo(b.info.statusYear ?? 9999),
    );

/// The kinds that have at least one site, in their order.
List<HerKind> kindsPresent(List<HerEntry> all) => <HerKind>[
  for (final HerKind k in HerKind.values)
    if (all.any((HerEntry e) => e.kind == k)) k,
];

/// Every word typed must appear in the name, town, place, builder or
/// style.
bool herMatches(HerEntry e, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final String hay = <String?>[
    e.title.gu,
    e.title.en,
    e.info.city?.gu,
    e.info.city?.en,
    e.item.location?.gu,
    e.item.location?.en,
    e.info.builtBy?.gu,
    e.info.builtBy?.en,
    e.info.style?.gu,
    e.info.style?.en,
  ].whereType<String>().join(' ').toLowerCase();
  return q.split(RegExp(r'\s+')).every(hay.contains);
}

/// A "did you know" fact and the site it is about.
typedef HerFact = ({HerEntry site, LocalizedText fact});

List<HerFact> allFacts(List<HerEntry> all) => <HerFact>[
  for (final HerEntry e in all)
    for (final LocalizedText f in e.info.facts) (site: e, fact: f),
];

/// Today's fact: the same all day, a different one tomorrow.
int factOfDay(int count, DateTime day) {
  if (count == 0) return 0;
  final int days = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2026)).inDays;
  return days % count;
}

/// Distance in km along the earth's surface.
double kmBetween(double lat1, double lng1, double lat2, double lng2) {
  const double r = 6371;
  double rad(double d) => d * math.pi / 180;
  final double dLat = rad(lat2 - lat1);
  final double dLng = rad(lng2 - lng1);
  final double a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}

/// Up to [count] other sites within [withinKm], nearest first.
List<(HerEntry, double)> nearby(
  List<HerEntry> all,
  HerEntry of, {
  int count = 8,
  double withinKm = 120,
}) {
  if (!of.info.hasPoint) return const <(HerEntry, double)>[];
  final List<(HerEntry, double)> out = <(HerEntry, double)>[
    for (final HerEntry e in all)
      if (e.id != of.id && e.info.hasPoint)
        (e, kmBetween(of.info.lat!, of.info.lng!, e.info.lat!, e.info.lng!)),
  ]..removeWhere(((HerEntry, double) x) => x.$2 > withinKm);
  out.sort(
    ((HerEntry, double) a, (HerEntry, double) b) => a.$2.compareTo(b.$2),
  );
  return out.take(count).toList();
}

/// One "where is it?" question.
class CityQuestion {
  const CityQuestion({
    required this.site,
    required this.answer,
    required this.options,
  });

  final HerEntry site;
  final LocalizedText answer;
  final List<LocalizedText> options;
}

/// Whether there are towns enough for the quiz: four different ones.
bool canCityQuiz(List<HerEntry> all) =>
    <String>{
      for (final HerEntry e in all)
        if (e.info.city case final LocalizedText c) c.gu,
    }.length >=
    4;

/// Up to [count] questions on sites with a town, four towns to pick from.
/// Wrong answers are other sites' towns, never the right one again.
List<CityQuestion> cityQuiz(
  List<HerEntry> all,
  math.Random random, {
  int count = 8,
}) {
  final Map<String, LocalizedText> cities = <String, LocalizedText>{
    for (final HerEntry e in all)
      if (e.info.city case final LocalizedText c) c.gu: c,
  };
  if (cities.length < 4) return const <CityQuestion>[];
  final List<HerEntry> pool = <HerEntry>[
    for (final HerEntry e in all)
      if (e.info.city != null) e,
  ]..shuffle(random);
  return <CityQuestion>[
    for (final HerEntry e in pool.take(count))
      CityQuestion(
        site: e,
        answer: e.info.city!,
        options: <LocalizedText>[
          e.info.city!,
          ...(cities.values
                  .where((LocalizedText c) => c.gu != e.info.city!.gu)
                  .toList()
                ..shuffle(random))
              .take(3),
        ]..shuffle(random),
      ),
  ];
}
