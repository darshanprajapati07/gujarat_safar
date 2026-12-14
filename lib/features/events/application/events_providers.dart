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

/// Every published event, past ones included (the month view shows a whole
/// month), soonest first. Kept for 10 minutes after the last screen stops
/// using it.
final allEventsProvider = FutureProvider.autoDispose<List<FestivalEvent>>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  final List<FestivalEvent> all = await ref
      .watch(eventsRepositoryProvider)
      .loadAll();
  return List<FestivalEvent>.of(all)..sort((FestivalEvent a, FestivalEvent b) {
    final int byStart = a.startDate.compareTo(b.startDate);
    return byStart != 0 ? byStart : a.title.gu.compareTo(b.title.gu);
  });
});

/// Events that are on now or still to come, soonest first.
final upcomingEventsProvider = FutureProvider.autoDispose<List<FestivalEvent>>((
  ref,
) async {
  final DateTime now = ref.watch(todayProvider);
  final List<FestivalEvent> all = await ref.watch(allEventsProvider.future);
  return all.where((FestivalEvent e) => !e.isPast(now)).toList();
});

/// The events that touch [day] (multi-day events count on every day).
List<FestivalEvent> eventsOnDay(List<FestivalEvent> events, DateTime day) {
  final DateTime d = FestivalEvent.day(day);
  return events
      .where(
        (FestivalEvent e) => !d.isBefore(e.startDate) && !d.isAfter(e.lastDay),
      )
      .toList();
}

/// The events that touch the month of [month].
List<FestivalEvent> eventsInMonth(List<FestivalEvent> events, DateTime month) {
  final DateTime first = DateTime(month.year, month.month);
  final DateTime last = DateTime(month.year, month.month + 1, 0);
  return events
      .where(
        (FestivalEvent e) =>
            !e.lastDay.isBefore(first) && !e.startDate.isAfter(last),
      )
      .toList();
}

final eventProvider = FutureProvider.autoDispose.family<FestivalEvent?, String>(
  (ref, String id) => ref.watch(eventsRepositoryProvider).load(id),
);
