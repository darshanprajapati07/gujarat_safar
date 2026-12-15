import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/artisan_item.dart';
import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../models/journey_entry.dart';
import '../../../models/paged_result.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../artisans/application/artisan_providers.dart';
import '../../explore/application/explore_providers.dart';
import '../../journey/application/journey_controller.dart';
import '../data/firestore_crafts_repository.dart';
import '../domain/craft.dart';

final craftsRepositoryProvider = Provider<CraftsRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyCraftsRepository();
  }
  return FirestoreCraftsRepository(ref.watch(firestoreProvider));
});

/// Every published craft, featured first. Kept for 10 minutes.
final craftsProvider = FutureProvider.autoDispose<List<Craft>>((ref) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortCrafts(await ref.watch(craftsRepositoryProvider).loadAll());
});

/// Artisans who practise a published craft: linked from the craft or
/// listing it themselves.
final craftMakersProvider = FutureProvider.autoDispose<List<ArtisanItem>>((
  ref,
) async {
  final List<Craft> crafts = await ref.watch(craftsProvider.future);
  final List<ArtisanItem> all = await ref.watch(
    artisanDirectoryProvider.future,
  );
  final Set<String> craftIds = <String>{for (final Craft c in crafts) c.id};
  final Set<String> makerIds = <String>{
    for (final Craft c in crafts)
      for (final FeaturedItem m in c.item.makers) m.id,
  };
  return <ArtisanItem>[
    for (final ArtisanItem a in all)
      if (makerIds.contains(a.id) ||
          a.crafts.any((FeaturedItem c) => craftIds.contains(c.id)))
        a,
  ];
});

/// Published products, for "Buy directly from artisans".
final craftProductsProvider = FutureProvider.autoDispose<List<FeaturedItem>>((
  ref,
) async {
  final PagedResult<FeaturedItem> page = await ref
      .watch(categoryRepositoryProvider)
      .load(CultureCategory.localProducts);
  return <FeaturedItem>[
    for (final FeaturedItem i in page.items)
      if (i.kind == FeaturedKind.product) i,
  ];
});

/// Which culture pages this user has opened.
final discoveredCultureIdsProvider = Provider<Set<String>>((ref) {
  return <String>{
    for (final JourneyEntry e in ref.watch(journeyProvider))
      if (e.kind == JourneyKind.culture) e.id,
  };
});
