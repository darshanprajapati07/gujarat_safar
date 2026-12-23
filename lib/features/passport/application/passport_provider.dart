import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/featured_item.dart';
import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../../../models/visited_place.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../regions/application/region_providers.dart';
import '../domain/passport.dart';

/// The passport, from the places the user visited. Older visits that don't
/// carry their region are matched against each region's list of places,
/// which is read only when such a visit exists.
final passportProvider = Provider.autoDispose<Passport>((ref) {
  final List<VisitedPlace> visited = ref.watch(visitedPlacesProvider);
  final Map<String, Region> regionOf = <String, Region>{};
  if (visited.any((VisitedPlace v) => v.region == null)) {
    for (final Region r in Region.values) {
      final RegionInfo? info = ref.watch(regionInfoProvider(r)).value;
      if (info == null) continue;
      for (final FeaturedItem p in info.places) {
        regionOf.putIfAbsent(p.id, () => r);
      }
    }
  }
  return Passport.from(visited, regionOf: regionOf);
});
