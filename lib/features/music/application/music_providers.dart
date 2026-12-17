import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/festival_event.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../events/application/events_providers.dart';
import '../data/firestore_music_repository.dart';
import '../domain/music.dart';

final musicRepositoryProvider = Provider<MusicRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyMusicRepository();
  }
  return FirestoreMusicRepository(ref.watch(firestoreProvider));
});

/// Every published song, singer and team playlist. Kept for 10 minutes
/// after the last music page closes.
final musicCatalogProvider = FutureProvider.autoDispose<MusicCatalog>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return ref.watch(musicRepositoryProvider).load();
});

/// Team playlists with songs in them. Those for a festival that is on now
/// or within three weeks come first, then featured ones.
final musicPlaylistsProvider = FutureProvider.autoDispose<List<TeamPlaylist>>((
  ref,
) async {
  final MusicCatalog catalog = await ref.watch(musicCatalogProvider.future);
  final List<TeamPlaylist> lists = <TeamPlaylist>[
    for (final TeamPlaylist p in catalog.playlists)
      if (catalog.resolve(p.trackIds).isNotEmpty) p,
  ];
  final Set<String> soon = <String>{};
  if (lists.any((TeamPlaylist p) => p.eventId != null)) {
    final DateTime limit = ref
        .watch(todayProvider)
        .add(const Duration(days: 21));
    // The music page still works if the calendar can't be loaded.
    final List<FestivalEvent> events = await ref
        .watch(upcomingEventsProvider.future)
        .catchError((Object _) => <FestivalEvent>[]);
    for (final FestivalEvent e in events) {
      if (e.startDate.isBefore(limit)) soon.add(e.id);
    }
  }
  int rank(TeamPlaylist p) => soon.contains(p.eventId)
      ? 0
      : p.featured
      ? 1
      : 2;
  return lists..sort((TeamPlaylist a, TeamPlaylist b) {
    final int by = rank(a).compareTo(rank(b));
    return by != 0 ? by : a.title.gu.compareTo(b.title.gu);
  });
});

enum MusicHour { morning, evening, night }

/// The part of the day that has its own songs, if any.
MusicHour? musicHourOf(int hour) => hour >= 4 && hour < 10
    ? MusicHour.morning
    : hour >= 21 || hour < 4
    ? MusicHour.night
    : hour >= 17
    ? MusicHour.evening
    : null;

/// Morning songs, evening songs, or lullabies (halarda) at night.
List<Track> songsForHour(List<Track> tracks, MusicHour? hour) => <Track>[
  for (final Track t in tracks)
    if (switch (hour) {
      MusicHour.morning =>
        t.type == MusicType.prabhatiya || t.occasion == MusicOccasion.morning,
      MusicHour.evening => t.occasion == MusicOccasion.evening,
      MusicHour.night =>
        t.type == MusicType.halarda || t.occasion == MusicOccasion.bedtime,
      null => false,
    })
      t,
];
