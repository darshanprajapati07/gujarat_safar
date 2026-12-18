import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/festival_event.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../events/application/events_providers.dart';
import '../data/firestore_festivals_repository.dart';
import '../domain/festival.dart';

final festivalsRepositoryProvider = Provider<FestivalsRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyFestivalsRepository();
  }
  return FirestoreFestivalsRepository(ref.watch(firestoreProvider));
});

/// Every published festival, in the order of the Gujarati year. Kept for
/// 10 minutes.
final festivalsProvider = FutureProvider.autoDispose<List<FestEntry>>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortByYear(await ref.watch(festivalsRepositoryProvider).loadAll());
});

/// Festival id -> its next official date from the events calendar. Empty
/// while the calendar loads or fails: the pages then simply show the tithi.
final festivalDatesProvider = Provider.autoDispose<Map<String, FestivalEvent>>((
  ref,
) {
  final List<FestivalEvent> upcoming =
      ref.watch(upcomingEventsProvider).value ?? const <FestivalEvent>[];
  return nextDates(upcoming, ref.watch(todayProvider));
});
