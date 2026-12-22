import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_routes.dart';
import '../../../models/artisan_item.dart';
import '../../../models/food_stall.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../artisans/application/artisan_providers.dart';
import '../../dance/application/dance_providers.dart';
import '../../dance/domain/dance.dart';
import '../../festivals/application/festival_providers.dart';
import '../../festivals/domain/festival.dart';
import '../../food/application/food_providers.dart';
import '../../food/application/stall_providers.dart';
import '../../food/domain/food.dart';
import '../../heritage/application/heritage_providers.dart';
import '../../heritage/domain/heritage.dart';
import '../../local_products/application/local_products_providers.dart';
import '../../local_products/domain/local_products.dart';
import '../../people/application/people_providers.dart';
import '../../people/domain/people.dart';
import '../../places/application/places_providers.dart';
import '../../places/domain/places.dart';

/// The kinds of things a region page gathers from the rest of the app.
enum RegionShelf {
  places(Icons.landscape_outlined),
  heritage(Icons.account_balance_outlined),
  festivals(Icons.celebration_outlined),
  food(Icons.restaurant_outlined),
  stalls(Icons.storefront_outlined),
  crafts(Icons.palette_outlined),
  dances(Icons.music_note_outlined),
  people(Icons.person_outline),
  makers(Icons.handyman_outlined);

  const RegionShelf(this.icon);
  final IconData icon;
}

/// One published thing from the region, ready for a card.
class RegionThing {
  const RegionThing({
    required this.id,
    required this.title,
    required this.route,
    this.where,
    this.image,
    this.featured = false,
  });

  final String id;
  final LocalizedText title;

  /// Its town or district, when known.
  final LocalizedText? where;
  final String? image;
  final String route;
  final bool featured;
}

typedef RegionContent = Map<RegionShelf, List<RegionThing>>;

/// What one list holds for the region; a list that fails to load counts as
/// empty, so one bad list does not hide the others.
Future<List<RegionThing>> _gather<T>(
  Future<List<T>> load,
  bool Function(T) inRegion,
  RegionThing Function(T) toThing,
) async {
  try {
    final List<RegionThing> out = <RegionThing>[
      for (final T x in await load)
        if (inRegion(x)) toThing(x),
    ];
    // Featured first, the rest in the list's own order.
    return <RegionThing>[
      ...out.where((RegionThing t) => t.featured),
      ...out.where((RegionThing t) => !t.featured),
    ];
  } catch (_) {
    return const <RegionThing>[];
  }
}

/// Everything published in the app that belongs to [region].
final regionContentProvider = FutureProvider.autoDispose
    .family<RegionContent, Region>((ref, Region region) async {
      String culture(String id) => AppRoutes.cultureItem(id);
      final List<List<RegionThing>> lists = await Future.wait(
        <Future<List<RegionThing>>>[
          _gather<PlEntry>(
            ref.watch(placesProvider.future),
            (PlEntry e) => e.region == region,
            (PlEntry e) => RegionThing(
              id: e.id,
              title: e.title,
              where: e.info.city ?? e.info.district,
              image: e.image,
              route: culture(e.id),
              featured: e.featured,
            ),
          ),
          _gather<HerEntry>(
            ref.watch(heritageProvider.future),
            (HerEntry e) => e.region == region,
            (HerEntry e) => RegionThing(
              id: e.id,
              title: e.title,
              where: e.info.city,
              image: e.image,
              route: culture(e.id),
              featured: e.featured,
            ),
          ),
          _gather<FestEntry>(
            ref.watch(festivalsProvider.future),
            (FestEntry e) => e.info.regions.contains(region),
            (FestEntry e) => RegionThing(
              id: e.id,
              title: e.title,
              where: e.item.location,
              image: e.image,
              route: culture(e.id),
              featured: e.featured,
            ),
          ),
          _gather<Food>(
            ref.watch(foodsProvider.future),
            (Food e) => e.info.region == region,
            (Food e) => RegionThing(
              id: e.id,
              title: e.title,
              where: e.item.location,
              image: e.image,
              route: culture(e.id),
              featured: e.featured,
            ),
          ),
          _gather<FoodStall>(
            ref.watch(stallsProvider.future),
            (FoodStall s) => s.region == region,
            (FoodStall s) => RegionThing(
              id: s.id,
              title: s.name,
              where: s.city,
              image: s.thumbUrl ?? s.imageUrl,
              route: AppRoutes.stallItem(s.id),
              featured: s.featured,
            ),
          ),
          _gather<LpEntry>(
            ref.watch(localProductsProvider.future),
            (LpEntry e) => e.region == region,
            (LpEntry e) => RegionThing(
              id: e.id,
              title: e.title,
              where: e.item.location,
              image: e.image,
              route: culture(e.id),
              featured: e.featured,
            ),
          ),
          _gather<Dance>(
            ref.watch(dancesProvider.future),
            (Dance e) => e.info.region == region,
            (Dance e) => RegionThing(
              id: e.id,
              title: e.title,
              where: e.item.location,
              image: e.image,
              route: culture(e.id),
              featured: e.featured,
            ),
          ),
          _gather<PsEntry>(
            ref.watch(peopleProvider.future),
            (PsEntry e) => e.isPerson && e.region == region,
            (PsEntry e) => RegionThing(
              id: e.id,
              title: e.title,
              where: e.item.location,
              image: e.image,
              route: culture(e.id),
              featured: e.featured,
            ),
          ),
          _gather<ArtisanItem>(
            ref.watch(artisanDirectoryProvider.future),
            (ArtisanItem a) => a.region == region,
            (ArtisanItem a) => RegionThing(
              id: a.id,
              title: a.name,
              where: a.location,
              image: a.photoUrl,
              route: AppRoutes.artisanItem(a.id),
            ),
          ),
        ],
      );
      const List<RegionShelf> order = <RegionShelf>[
        RegionShelf.places,
        RegionShelf.heritage,
        RegionShelf.festivals,
        RegionShelf.food,
        RegionShelf.stalls,
        RegionShelf.crafts,
        RegionShelf.dances,
        RegionShelf.people,
        RegionShelf.makers,
      ];
      return <RegionShelf, List<RegionThing>>{
        for (int i = 0; i < order.length; i++)
          if (lists[i].isNotEmpty) order[i]: lists[i],
      };
    });
