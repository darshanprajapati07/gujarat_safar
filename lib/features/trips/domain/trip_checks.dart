import '../../../models/heritage_info.dart';
import '../../../models/localized_text.dart';
import '../../../models/place_info.dart';
import '../../../models/region.dart';
import '../../../models/trip.dart';
import '../../../models/festival_event.dart';
import '../../heritage/domain/heritage.dart' show kmBetween;

/// What the app knows about a stop from its published place or heritage
/// page: where it is, its region, its kind and its good months.
class StopFacts {
  const StopFacts({
    this.lat,
    this.lng,
    this.region,
    this.months = const <int>[],
    this.placeKind,
    this.heritageKind,
    this.badges = const <PlBadge>[],
  });

  final double? lat;
  final double? lng;
  final Region? region;

  /// Good months, 1 to 12; empty when the page gives none.
  final List<int> months;
  final PlKind? placeKind;
  final HerKind? heritageKind;
  final List<PlBadge> badges;

  bool get hasPoint => lat != null && lng != null;

  /// A temple, a Jain tirtha, a mosque, a tomb or a pilgrim town.
  bool get isHoly =>
      placeKind == PlKind.pilgrim ||
      heritageKind == HerKind.temple ||
      heritageKind == HerKind.jainTemple ||
      heritageKind == HerKind.mosque ||
      heritageKind == HerKind.tomb ||
      badges.contains(PlBadge.jyotirlinga) ||
      badges.contains(PlBadge.shaktiPeeth) ||
      badges.contains(PlBadge.charDham);
}

/// A permit or booking that a stop needs, with its official page.
class StopPermit {
  const StopPermit({required this.kind, required this.url, this.closed});

  final PermitKind kind;

  /// The official page only, never an agent's.
  final String url;

  /// Months and days the stop is closed every year, if known.
  final ({int fromMonth, int fromDay, int toMonth, int toDay})? closed;
}

enum PermitKind { girSafari, velavadar, whiteRann }

/// Permits checked on the official sites on 23 Dec 2026:
/// - Gir: girlion.gujarat.gov.in is the only official booking site; the
///   safari is closed from 16 June to 15 October and booking opens three
///   months ahead.
/// - Velavadar: booked on the same site.
/// - White Rann at Dhordo: rannpermit.gujarat.gov.in (online for Indian
///   nationals; others at the Bhirandiyara counter).
const Map<String, StopPermit> stopPermits = <String, StopPermit>{
  'pl-gir': StopPermit(
    kind: PermitKind.girSafari,
    url: 'https://girlion.gujarat.gov.in/',
    closed: (fromMonth: 6, fromDay: 16, toMonth: 10, toDay: 15),
  ),
  'pl-velavadar': StopPermit(
    kind: PermitKind.velavadar,
    url: 'https://girlion.gujarat.gov.in/VelavadarBooking.aspx',
  ),
  'place-001': StopPermit(
    kind: PermitKind.whiteRann,
    url: 'https://rannpermit.gujarat.gov.in/',
  ),
  'pl-dhordo': StopPermit(
    kind: PermitKind.whiteRann,
    url: 'https://rannpermit.gujarat.gov.in/',
  ),
};

enum CheckKind {
  /// Set dates to get season checks.
  noDates,

  /// A stop is closed on the trip's dates.
  closed,

  /// A stop's good months don't include the trip's month.
  offSeason,

  /// A day covers a long distance.
  longDay,

  /// The move from one day to the next is long.
  longHop,

  /// A permit is needed.
  permit,

  /// April to June: very hot, more so in Kutch and Saurashtra.
  heat,

  /// July to September: rain, slippery paths, rough sea.
  monsoon,

  /// A fair or festival during the trip: crowds and busy roads.
  festival,

  /// Temples: modest clothes, timings vary.
  temples,
}

enum CheckLevel { warn, info }

class TripCheck {
  const TripCheck({
    required this.kind,
    required this.level,
    this.day,
    this.stop,
    this.km,
    this.months = const <int>[],
    this.permit,
    this.festival,
  });

  final CheckKind kind;
  final CheckLevel level;

  /// The day (from 0) it is about.
  final int? day;
  final LocalizedText? stop;
  final int? km;

  /// For offSeason: the stop's good months.
  final List<int> months;
  final StopPermit? permit;
  final FestivalEvent? festival;
}

/// A day covering more than this, in a straight line, is called long.
const double longDayKm = 250;

/// Straight-line km between the stops of one day, in order; stops without
/// a map point are skipped.
double dayKm(List<TripStop> stops, Map<String, StopFacts> facts) {
  double total = 0;
  StopFacts? last;
  for (final TripStop s in stops) {
    final StopFacts? f = facts[s.id];
    if (f == null || !f.hasPoint) continue;
    if (last != null) {
      total += kmBetween(last.lat!, last.lng!, f.lat!, f.lng!);
    }
    last = f;
  }
  return total;
}

/// Straight-line km over the whole trip, days joined end to start.
double tripKm(Trip trip, Map<String, StopFacts> facts) =>
    dayKm(<TripStop>[for (final List<TripStop> d in trip.days) ...d], facts);

bool _inClosed(
  DateTime d,
  ({int fromMonth, int fromDay, int toMonth, int toDay}) c,
) {
  final int v = d.month * 100 + d.day;
  final int from = c.fromMonth * 100 + c.fromDay;
  final int to = c.toMonth * 100 + c.toDay;
  return from <= to ? v >= from && v <= to : v >= from || v <= to;
}

/// The checks for [trip], most important first. [facts] maps stop ids to
/// what their pages say; [during] are the fairs and festivals on the
/// trip's dates.
List<TripCheck> tripChecks(
  Trip trip,
  Map<String, StopFacts> facts, {
  List<FestivalEvent> during = const <FestivalEvent>[],
}) {
  final List<TripCheck> warn = <TripCheck>[];
  final List<TripCheck> info = <TripCheck>[];
  if (trip.stopCount == 0) return const <TripCheck>[];
  final bool dated = trip.startDate != null;
  final Set<String> seenPermits = <String>{};
  final Set<String> seenSeason = <String>{};
  final Set<int> tripMonths = <int>{
    if (dated)
      for (int d = 0; d < trip.days.length; d++) trip.dateOfDay(d)!.month,
  };

  for (int d = 0; d < trip.days.length; d++) {
    final DateTime? date = trip.dateOfDay(d);
    for (final TripStop s in trip.days[d]) {
      final StopFacts? f = facts[s.id];
      final StopPermit? p = stopPermits[s.id];
      if (p != null &&
          date != null &&
          p.closed != null &&
          _inClosed(date, p.closed!)) {
        warn.add(
          TripCheck(
            kind: CheckKind.closed,
            level: CheckLevel.warn,
            day: d,
            stop: s.title,
            permit: p,
          ),
        );
      } else if (date != null &&
          f != null &&
          f.months.isNotEmpty &&
          !f.months.contains(date.month) &&
          seenSeason.add(s.id)) {
        warn.add(
          TripCheck(
            kind: CheckKind.offSeason,
            level: CheckLevel.warn,
            day: d,
            stop: s.title,
            months: f.months,
          ),
        );
      }
      if (p != null && seenPermits.add(p.kind.name)) {
        info.add(
          TripCheck(
            kind: CheckKind.permit,
            level: CheckLevel.info,
            day: d,
            stop: s.title,
            permit: p,
          ),
        );
      }
    }
    final double km = dayKm(trip.days[d], facts);
    if (km > longDayKm) {
      warn.add(
        TripCheck(
          kind: CheckKind.longDay,
          level: CheckLevel.warn,
          day: d,
          km: (km / 5).round() * 5,
        ),
      );
    }
    if (d + 1 < trip.days.length) {
      final double hop = dayKm(<TripStop>[
        ...trip.days[d].reversed.take(1),
        ...trip.days[d + 1].take(1),
      ], facts);
      if (hop > longDayKm) {
        warn.add(
          TripCheck(
            kind: CheckKind.longHop,
            level: CheckLevel.warn,
            day: d,
            km: (hop / 5).round() * 5,
          ),
        );
      }
    }
  }

  if (!dated) {
    info.insert(
      0,
      const TripCheck(kind: CheckKind.noDates, level: CheckLevel.info),
    );
  } else {
    final bool dry = trip.days.expand((List<TripStop> d) => d).any((
      TripStop s,
    ) {
      final Region? r = facts[s.id]?.region;
      return r == Region.kutch || r == Region.saurashtra;
    });
    if (tripMonths.any((int m) => m >= 4 && m <= 6)) {
      info.add(
        TripCheck(
          kind: CheckKind.heat,
          level: dry ? CheckLevel.warn : CheckLevel.info,
        ),
      );
    }
    if (tripMonths.any((int m) => m >= 7 && m <= 9)) {
      info.add(
        const TripCheck(kind: CheckKind.monsoon, level: CheckLevel.info),
      );
    }
    for (final FestivalEvent e in during.take(3)) {
      info.add(
        TripCheck(
          kind: CheckKind.festival,
          level: CheckLevel.info,
          festival: e,
        ),
      );
    }
  }
  if (trip.days
      .expand((List<TripStop> d) => d)
      .any((TripStop s) => facts[s.id]?.isHoly ?? false)) {
    info.add(const TripCheck(kind: CheckKind.temples, level: CheckLevel.info));
  }
  return <TripCheck>[
    ...warn,
    ...info.where((TripCheck c) => c.level == CheckLevel.warn),
    ...info.where((TripCheck c) => c.level == CheckLevel.info),
  ];
}
