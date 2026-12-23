import '../../../models/heritage_info.dart';
import '../../../models/localized_text.dart';
import '../../../models/place_info.dart';
import '../../../models/region.dart';
import '../../../models/trip.dart';
import '../../../models/trip_route.dart';
import '../../heritage/domain/heritage.dart' show kmBetween;
import '../../trips/domain/trip_checks.dart';

/// What the user likes, for "Find a yatra for me".
enum Interest { temples, wildlife, heritage, nature, beaches, desert, villages }

/// One place or heritage site the finder can suggest.
class FinderPlace {
  const FinderPlace({
    required this.id,
    required this.title,
    required this.lat,
    required this.lng,
    this.location,
    this.region,
    this.months = const <int>[],
    this.placeKind,
    this.heritageKind,
    this.badges = const <PlBadge>[],
    this.image,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText? location;
  final double lat;
  final double lng;
  final Region? region;
  final List<int> months;
  final PlKind? placeKind;
  final HerKind? heritageKind;
  final List<PlBadge> badges;
  final String? image;

  bool get isHeritage => heritageKind != null;

  StopFacts get facts => StopFacts(
    lat: lat,
    lng: lng,
    region: region,
    months: months,
    placeKind: placeKind,
    heritageKind: heritageKind,
    badges: badges,
  );

  bool likes(Interest i) => switch (i) {
    Interest.temples => facts.isHoly,
    Interest.wildlife =>
      placeKind == PlKind.wildlife || placeKind == PlKind.birds,
    Interest.heritage => isHeritage,
    Interest.nature =>
      placeKind == PlKind.hill ||
          placeKind == PlKind.waterfall ||
          placeKind == PlKind.lake ||
          placeKind == PlKind.dam ||
          placeKind == PlKind.garden,
    Interest.beaches => placeKind == PlKind.beach || placeKind == PlKind.island,
    Interest.desert => placeKind == PlKind.desert,
    Interest.villages =>
      placeKind == PlKind.village || placeKind == PlKind.museum,
  };

  TripStop toStop() => TripStop(
    kind: TripStopKind.culture,
    id: id,
    title: title,
    location: location,
    isPlace: true,
    image: image,
  );
}

/// How far, in a straight line, a trip of [days] days reaches from its
/// start: about 100 km a day out and back; 5 days or more, anywhere.
double? reachKm(int days) => days >= 5 ? null : days * 100.0;

/// The places that fit: within reach of the start (if any), good in
/// [month] (places with no good months always fit), and liked (any
/// interest; none chosen means all). Nearest first, then by name.
List<(FinderPlace, double?)> findPlaces(
  List<FinderPlace> all, {
  required int days,
  required int month,
  ({double lat, double lng})? from,
  Set<Interest> interests = const <Interest>{},
  int max = 40,
}) {
  final double? reach = reachKm(days);
  final List<(FinderPlace, double?)> out = <(FinderPlace, double?)>[];
  for (final FinderPlace p in all) {
    if (p.months.isNotEmpty && !p.months.contains(month)) continue;
    if (interests.isNotEmpty && !interests.any(p.likes)) continue;
    final double? km = from == null
        ? null
        : kmBetween(from.lat, from.lng, p.lat, p.lng);
    if (km != null && reach != null && km > reach) continue;
    out.add((p, km));
  }
  out.sort(((FinderPlace, double?) a, (FinderPlace, double?) b) {
    if (a.$2 != null && b.$2 != null && a.$2 != b.$2) {
      return a.$2!.compareTo(b.$2!);
    }
    return a.$1.title.gu.compareTo(b.$1.title.gu);
  });
  return out.take(max).toList();
}

/// Ready-made yatras that fit in [days] and, with a start, begin within
/// reach of it (judged by their first stop with a map point).
List<TripRoute> findRoutes(
  List<TripRoute> routes,
  Map<String, StopFacts> facts, {
  required int days,
  ({double lat, double lng})? from,
}) {
  final double? reach = reachKm(days < 2 ? 2 : days);
  final List<(TripRoute, double)> out = <(TripRoute, double)>[];
  for (final TripRoute r in routes) {
    if (r.days.length > days && days < 5) continue;
    double km = 0;
    if (from != null) {
      StopFacts? first;
      for (final List<RouteStop> d in r.days) {
        for (final RouteStop s in d) {
          final StopFacts? f = facts[s.item.id];
          if (f != null && f.hasPoint) {
            first = f;
            break;
          }
        }
        if (first != null) break;
      }
      if (first != null) {
        km = kmBetween(from.lat, from.lng, first.lat!, first.lng!);
        if (reach != null && km > reach) continue;
      }
    }
    out.add((r, km));
  }
  out.sort(
    ((TripRoute, double) a, (TripRoute, double) b) => a.$2.compareTo(b.$2),
  );
  return <TripRoute>[for (final (TripRoute, double) x in out) x.$1];
}

/// Splits [picked] into [days] days: starting nearest to [from] (or the
/// first picked), always going on to the nearest place not yet visited,
/// then cut into days of nearly equal size.
List<List<TripStop>> planDays(
  List<FinderPlace> picked, {
  required int days,
  ({double lat, double lng})? from,
}) {
  if (picked.isEmpty) return <List<TripStop>>[<TripStop>[]];
  final List<FinderPlace> left = List<FinderPlace>.of(picked);
  final List<FinderPlace> order = <FinderPlace>[];
  double lat = from?.lat ?? left.first.lat;
  double lng = from?.lng ?? left.first.lng;
  while (left.isNotEmpty) {
    left.sort(
      (FinderPlace a, FinderPlace b) => kmBetween(
        lat,
        lng,
        a.lat,
        a.lng,
      ).compareTo(kmBetween(lat, lng, b.lat, b.lng)),
    );
    final FinderPlace next = left.removeAt(0);
    order.add(next);
    lat = next.lat;
    lng = next.lng;
  }
  final int n = days.clamp(1, Trip.maxDays);
  final int perDay = (order.length / n).ceil();
  return <List<TripStop>>[
    for (int d = 0; d < n; d++)
      <TripStop>[
        for (final FinderPlace p in order.skip(d * perDay).take(perDay))
          p.toStop(),
      ],
  ]..removeWhere((List<TripStop> d) => d.isEmpty);
}
