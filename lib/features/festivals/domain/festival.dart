import 'dart:math' as math;

import '../../../models/culture_item.dart';
import '../../../models/festival_event.dart';
import '../../../models/festival_info.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';

/// Loads every published festival.
abstract interface class FestivalsRepository {
  Future<List<FestEntry>> loadAll();
}

class EmptyFestivalsRepository implements FestivalsRepository {
  const EmptyFestivalsRepository();

  @override
  Future<List<FestEntry>> loadAll() async => const <FestEntry>[];
}

/// A published festival, with the list-only details.
class FestEntry {
  const FestEntry({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  FestivalInfo get info => item.festival ?? const FestivalInfo();
  FestKind? get kind => info.kind;
  GujMonth? get month => info.month;
  String? get image => thumbUrl ?? item.imageUrl;

  /// Its faiths; a festival with none named is counted as Hindu, as the
  /// drafts leave the field out for Hindu festivals.
  List<Faith> get faiths =>
      info.faiths.isEmpty && info.calendar != FestCalendar.gregorian
      ? const <Faith>[Faith.hindu]
      : info.faiths;

  /// Where in the Gujarati year it starts, for sorting: month, then sud
  /// before vad, then the day. Festivals without a tithi go by their
  /// English month, placed where that month sits in the Gujarati year.
  double get yearPosition {
    final GujMonth? m = info.month;
    if (m != null) {
      final int half = info.paksha == Paksha.vad ? 15 : 0;
      return (m.index * 30 +
              half +
              (info.tithi ?? (info.paksha == null ? 0 : 1)))
          .toDouble();
    }
    final List<int> g = info.gregMonths;
    if (g.isNotEmpty) return gujIndexOfGreg(g.first) * 30.0 + 15;
    return 400;
  }
}

/// Where an English month falls in the Gujarati year (Kartak is roughly
/// October-November, so October is 0).
int gujIndexOfGreg(int gregMonth) => (gregMonth + 2) % 12;

/// The Gujarati month that mostly covers [day]: a rough guide, since lunar
/// months drift by up to a month from year to year.
GujMonth roughGujMonth(DateTime day) {
  // Kartak starts after Diwali, usually in late October or November:
  // count a month as starting around the 20th of the English month.
  final int g = day.day >= 20 ? day.month : day.month - 1;
  final int gm = g == 0 ? 12 : g;
  return GujMonth.values[gujIndexOfGreg(gm)];
}

/// Featured first is for shelves; this is for the year: calendar order,
/// then by Gujarati name.
List<FestEntry> sortByYear(List<FestEntry> all) =>
    List<FestEntry>.of(all)..sort((FestEntry a, FestEntry b) {
      final int byPos = a.yearPosition.compareTo(b.yearPosition);
      return byPos != 0 ? byPos : a.title.gu.compareTo(b.title.gu);
    });

List<FestEntry> ofKind(List<FestEntry> all, FestKind kind) => <FestEntry>[
  for (final FestEntry e in all)
    if (e.kind == kind) e,
];

/// The festivals of one Gujarati month.
List<FestEntry> inMonth(List<FestEntry> all, GujMonth m) => <FestEntry>[
  for (final FestEntry e in all)
    if (e.month == m) e,
];

/// Festivals on English, Hijri or Parsi dates: they have no Gujarati month.
List<FestEntry> withoutMonth(List<FestEntry> all) => <FestEntry>[
  for (final FestEntry e in all)
    if (e.month == null) e,
];

/// Those that usually fall in the English month of [day]: by their own
/// months when given, else by the Gujarati month's rough span.
List<FestEntry> aroundNow(List<FestEntry> all, DateTime day) {
  final int g = day.month;
  return <FestEntry>[
    for (final FestEntry e in all)
      if (e.info.gregMonths.contains(g) ||
          (e.info.gregMonths.isEmpty &&
              e.month != null &&
              (e.month!.roughly.$1 == g || e.month!.roughly.$2 == g)))
        e,
  ];
}

/// Kept in [r]: in it by name, or kept all over Gujarat.
bool keptIn(FestEntry e, Region r) =>
    e.info.allGujarat || e.info.regions.contains(r);

List<FestEntry> ofFaith(List<FestEntry> all, Faith f) => <FestEntry>[
  for (final FestEntry e in all)
    if (e.faiths.contains(f)) e,
];

/// Every word typed must appear in the title, place or people.
bool festMatches(FestEntry e, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final String hay = <String?>[
    e.title.gu,
    e.title.en,
    e.item.location?.gu,
    e.item.location?.en,
    e.info.people?.gu,
    e.info.people?.en,
  ].whereType<String>().join(' ').toLowerCase();
  return q.split(RegExp(r'\s+')).every(hay.contains);
}

/// The next dated occurrence of each festival, from the events calendar:
/// an event belongs to a festival when it links to it.
Map<String, FestivalEvent> nextDates(
  List<FestivalEvent> upcoming,
  DateTime now,
) {
  final Map<String, FestivalEvent> out = <String, FestivalEvent>{};
  for (final FestivalEvent e in upcoming) {
    if (e.isPast(now)) continue;
    for (final FeaturedItem c in e.culture) {
      final FestivalEvent? had = out[c.id];
      if (had == null || e.startDate.isBefore(had.startDate)) out[c.id] = e;
    }
  }
  return out;
}

/// One "which month?" question.
class MonthQuestion {
  const MonthQuestion({required this.festival, required this.options});

  final FestEntry festival;
  final List<GujMonth> options;

  GujMonth get answer => festival.month!;
}

/// Up to [count] questions on festivals with a known month, each with
/// four months to choose from, one of them right.
List<MonthQuestion> monthQuiz(
  List<FestEntry> all,
  math.Random random, {
  int count = 8,
}) {
  final List<FestEntry> pool = <FestEntry>[
    for (final FestEntry e in all)
      if (e.month != null) e,
  ]..shuffle(random);
  return <MonthQuestion>[
    for (final FestEntry e in pool.take(count))
      MonthQuestion(
        festival: e,
        options: (<GujMonth>[
          e.month!,
          ...(List<GujMonth>.of(GujMonth.values)
                ..remove(e.month)
                ..shuffle(random))
              .take(3),
        ]..shuffle(random)),
      ),
  ];
}
