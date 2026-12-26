import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/featured_item.dart';
import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../../../models/trip_route.dart';
import '../../../models/visited_place.dart';
import '../../heritage/application/heritage_providers.dart';
import '../../heritage/domain/heritage.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../places/application/places_providers.dart';
import '../../places/domain/places.dart';
import '../../regions/application/region_providers.dart';
import '../../routes/application/routes_providers.dart';
import '../domain/passport.dart';
import '../domain/passport_collections.dart';

/// The passport, from the user's stamps and the published places, heritage
/// sites and yatras. While those lists load it shows the stamps alone.
/// Older visits that don't carry their region are matched against each
/// region's list of places, which is read only when such a visit exists.
final passportProvider = Provider.autoDispose<Passport>((ref) {
  final List<VisitedPlace> visited = ref.watch(visitedPlacesProvider);
  final List<PlEntry> places =
      ref.watch(placesProvider).value ?? const <PlEntry>[];
  final List<HerEntry> heritage =
      ref.watch(heritageProvider).value ?? const <HerEntry>[];
  final List<TripRoute> routes =
      ref.watch(allRoutesProvider).value ?? const <TripRoute>[];
  final List<PassportPlace> all = passportPlaces(places, heritage);
  final Set<String> known = <String>{for (final PassportPlace p in all) p.id};

  final Map<String, Region> regionOf = <String, Region>{};
  if (visited.any(
    (VisitedPlace v) => v.region == null && !known.contains(v.id),
  )) {
    for (final Region r in Region.values) {
      final RegionInfo? info = ref.watch(regionInfoProvider(r)).value;
      if (info == null) continue;
      for (final FeaturedItem p in info.places) {
        regionOf.putIfAbsent(p.id, () => r);
      }
    }
  }
  return Passport.from(
    visited,
    regionOf: regionOf,
    places: all,
    collections: passportCollections(
      places: places,
      heritage: heritage,
      routes: routes,
    ),
  );
});
