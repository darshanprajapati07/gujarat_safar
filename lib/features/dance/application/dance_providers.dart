import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/featured_item.dart';
import '../../../models/festival_event.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../events/application/events_providers.dart';
import '../../music/application/music_providers.dart';
import '../../music/domain/music.dart';
import '../data/firestore_dances_repository.dart';
import '../domain/dance.dart';

final dancesRepositoryProvider = Provider<DancesRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyDancesRepository();
  }
  return FirestoreDancesRepository(ref.watch(firestoreProvider));
});

/// Every published dance, featured first. Kept for 10 minutes.
final dancesProvider = FutureProvider.autoDispose<List<Dance>>((ref) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortDances(await ref.watch(dancesRepositoryProvider).loadAll());
});

/// Festivals on now or still to come that the team linked to a dance.
final danceEventsProvider = FutureProvider.autoDispose<List<FestivalEvent>>((
  ref,
) async {
  final List<Dance> dances = await ref.watch(dancesProvider.future);
  final Set<String> ids = <String>{for (final Dance d in dances) d.id};
  final List<FestivalEvent> events = await ref.watch(
    upcomingEventsProvider.future,
  );
  return <FestivalEvent>[
    for (final FestivalEvent e in events)
      if (e.culture.any((FeaturedItem c) => ids.contains(c.id))) e,
  ];
});

/// Festivals where one dance is danced.
final eventsOfDanceProvider = FutureProvider.autoDispose
    .family<List<FestivalEvent>, String>((ref, String id) async {
      final List<FestivalEvent> events = await ref.watch(
        upcomingEventsProvider.future,
      );
      return <FestivalEvent>[
        for (final FestivalEvent e in events)
          if (e.culture.any((FeaturedItem c) => c.id == id)) e,
      ];
    });

/// Garba and raas songs, for the Folk Dance page.
final danceSongsProvider = FutureProvider.autoDispose<List<Track>>((ref) async {
  final MusicCatalog all = await ref.watch(musicCatalogProvider.future);
  return <Track>[
    for (final Track t in all.tracks)
      if (t.type == MusicType.garba || t.type == MusicType.raas) t,
  ];
});

/// Songs the team linked to one dance.
final songsOfDanceProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, String id) async {
      final MusicCatalog all = await ref.watch(musicCatalogProvider.future);
      return <Track>[
        for (final Track t in all.tracks)
          if (t.culture.any((FeaturedItem c) => c.id == id)) t,
      ];
    });
