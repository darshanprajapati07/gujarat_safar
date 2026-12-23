import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../heritage/application/heritage_providers.dart';
import '../../heritage/domain/heritage.dart';
import '../../places/application/places_providers.dart';
import '../../places/domain/places.dart';
import '../domain/trip_checks.dart';

/// What the published place and heritage pages say about each stop, by id.
/// Both lists are loaded once and cached like the Places and Heritage
/// pages; a stop that is neither is simply missing.
final stopFactsProvider = FutureProvider.autoDispose<Map<String, StopFacts>>((
  ref,
) async {
  final List<PlEntry> places = await ref.watch(placesProvider.future);
  final List<HerEntry> heritage = await ref.watch(heritageProvider.future);
  return <String, StopFacts>{
    for (final HerEntry h in heritage)
      h.id: StopFacts(
        lat: h.info.lat,
        lng: h.info.lng,
        region: h.region,
        heritageKind: h.kind,
      ),
    // A place's page has the good months, so it wins.
    for (final PlEntry p in places)
      p.id: StopFacts(
        lat: p.info.lat,
        lng: p.info.lng,
        region: p.region,
        months: p.info.months,
        placeKind: p.kind,
        badges: p.info.badges,
      ),
  };
});
