import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/festival_event.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/empty_events_repository.dart';
import '../data/firestore_events_repository.dart';
import '../domain/events_repository.dart';

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyEventsRepository();
  }
  return FirestoreEventsRepository(ref.watch(firestoreProvider));
});

/// Today, as a provider so tests can fix the date.
final todayProvider = Provider<DateTime>((ref) => DateTime.now());

/// Events that are on now or still to come, soonest first. Kept for 10
/// minutes after the last screen stops using it.
final upcomingEventsProvider =
    FutureProvider.autoDispose<List<FestivalEvent>>((ref) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  final DateTime now = ref.watch(todayProvider);
  final List<FestivalEvent> all =
      await ref.watch(eventsRepositoryProvider).loadAll();
  return all.where((FestivalEvent e) => !e.isPast(now)).toList()
    ..sort((FestivalEvent a, FestivalEvent b) {
      final int byStart = a.startDate.compareTo(b.startDate);
      return byStart != 0 ? byStart : a.title.gu.compareTo(b.title.gu);
    });
});

final eventProvider =
    FutureProvider.autoDispose.family<FestivalEvent?, String>(
  (ref, String id) => ref.watch(eventsRepositoryProvider).load(id),
);
