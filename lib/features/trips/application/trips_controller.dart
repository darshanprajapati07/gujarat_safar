import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/trip.dart';

final tripsProvider = NotifierProvider<TripsController, List<Trip>>(
  TripsController.new,
);

/// One trip by id, or null once deleted.
final tripProvider = Provider.family<Trip?, String>((ref, id) {
  for (final Trip t in ref.watch(tripsProvider)) {
    if (t.id == id) return t;
  }
  return null;
});

/// Why a stop wasn't added.
enum AddStopResult { added, alreadyThere, full, noTrip }

/// The user's trips, most recently changed first. Stored on the device
/// (and in the account backup, through the library sync).
class TripsController extends Notifier<List<Trip>> {
  static const String storageKey = 'trips_v1';
  static const int maxTrips = 30;

  /// For tests.
  DateTime Function() clock = DateTime.now;

  @override
  List<Trip> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <Trip>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <Trip>[];
      return decoded.map(Trip.tryFromJson).whereType<Trip>().toList()
        ..sort((Trip a, Trip b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (_) {
      return const <Trip>[];
    }
  }

  /// Creates a trip with one empty day and returns its id, or null when
  /// the limit is reached.
  Future<String?> create(String title) async {
    if (state.length >= maxTrips) return null;
    final DateTime now = clock();
    final Trip trip = Trip(
      id: 't${now.microsecondsSinceEpoch.toRadixString(36)}',
      title: title.trim(),
      days: const <List<TripStop>>[<TripStop>[]],
      updatedAt: now,
    );
    await _save(<Trip>[trip, ...state]);
    return trip.id;
  }

  /// Creates a trip already filled with [days] of stops (for example from a
  /// region's places) and returns its id, or null when the limit is reached.
  Future<String?> createWithDays(
    String title,
    List<List<TripStop>> days, {
    DateTime? startDate,
  }) async {
    if (state.length >= maxTrips) return null;
    final DateTime now = clock();
    final List<List<TripStop>> kept = <List<TripStop>>[
      for (final List<TripStop> d in days.take(Trip.maxDays))
        List<TripStop>.unmodifiable(d),
    ];
    final Trip trip = Trip(
      id: 't${now.microsecondsSinceEpoch.toRadixString(36)}',
      title: title.trim(),
      days: kept.isEmpty ? const <List<TripStop>>[<TripStop>[]] : kept,
      startDate: startDate == null
          ? null
          : DateTime(startDate.year, startDate.month, startDate.day),
      updatedAt: now,
    );
    await _save(<Trip>[trip, ...state]);
    return trip.id;
  }

  /// Replaces all of a trip's days (the AI "rearrange" after the user
  /// accepted it). Ticked-off stops stay ticked.
  Future<void> setDays(String id, List<List<TripStop>> days) =>
      _update(id, (Trip t) {
        final List<List<TripStop>> kept = <List<TripStop>>[
          for (final List<TripStop> d in days.take(Trip.maxDays))
            List<TripStop>.unmodifiable(d.take(Trip.maxStops)),
        ];
        return t.copyWith(
          days: kept.isEmpty ? const <List<TripStop>>[<TripStop>[]] : kept,
        );
      });

  Future<void> delete(String id) =>
      _save(state.where((Trip t) => t.id != id).toList());

  Future<void> rename(String id, String title) =>
      _update(id, (Trip t) => t.copyWith(title: title.trim()));

  Future<void> setStartDate(String id, DateTime? date) => _update(
    id,
    (Trip t) => date == null
        ? t.copyWith(clearStartDate: true)
        : t.copyWith(startDate: DateTime(date.year, date.month, date.day)),
  );

  /// Ticks a stop off on the way, or unticks it.
  Future<void> setDone(String id, TripStop stop, bool done) =>
      _update(id, (Trip t) {
        final Set<String> next = <String>{...t.done};
        done ? next.add(stop.key) : next.remove(stop.key);
        return t.copyWith(done: next);
      });

  Future<void> setNotes(String id, String notes) =>
      _update(id, (Trip t) => t.copyWith(notes: notes));

  Future<AddStopResult> addStop(String id, TripStop stop, {int day = 0}) async {
    final Trip? trip = _find(id);
    if (trip == null) return AddStopResult.noTrip;
    if (trip.contains(stop)) return AddStopResult.alreadyThere;
    if (trip.stopCount >= Trip.maxStops) return AddStopResult.full;
    final int d = day.clamp(0, trip.days.length - 1);
    await _update(id, (Trip t) {
      final List<List<TripStop>> days = _copyDays(t);
      days[d].add(stop);
      return t.copyWith(days: days);
    });
    return AddStopResult.added;
  }

  Future<void> removeStop(String id, int day, int index) =>
      _update(id, (Trip t) {
        final List<List<TripStop>> days = _copyDays(t);
        if (day < days.length && index < days[day].length) {
          days[day].removeAt(index);
        }
        return t.copyWith(days: days);
      });

  /// Moves a stop; [toIndex] counts positions after the stop is taken out.
  Future<void> moveStop(
    String id, {
    required int fromDay,
    required int fromIndex,
    required int toDay,
    required int toIndex,
  }) => _update(id, (Trip t) {
    final List<List<TripStop>> days = _copyDays(t);
    if (fromDay >= days.length ||
        toDay >= days.length ||
        fromIndex >= days[fromDay].length) {
      return t;
    }
    final TripStop s = days[fromDay].removeAt(fromIndex);
    days[toDay].insert(toIndex.clamp(0, days[toDay].length), s);
    return t.copyWith(days: days);
  });

  Future<void> addDay(String id) => _update(id, (Trip t) {
    if (t.days.length >= Trip.maxDays) return t;
    return t.copyWith(days: <List<TripStop>>[..._copyDays(t), <TripStop>[]]);
  });

  /// Removes a day and its stops; a trip always keeps one day.
  Future<void> removeDay(String id, int day) => _update(id, (Trip t) {
    if (t.days.length <= 1 || day >= t.days.length) return t;
    return t.copyWith(days: _copyDays(t)..removeAt(day));
  });

  Trip? _find(String id) {
    for (final Trip t in state) {
      if (t.id == id) return t;
    }
    return null;
  }

  static List<List<TripStop>> _copyDays(Trip t) => <List<TripStop>>[
    for (final List<TripStop> d in t.days) List<TripStop>.of(d),
  ];

  Future<void> _update(String id, Trip Function(Trip) change) async {
    final Trip? trip = _find(id);
    if (trip == null) return;
    final Trip next = change(trip).copyWith(updatedAt: clock());
    await _save(<Trip>[
      next,
      for (final Trip t in state)
        if (t.id != id) t,
    ]);
  }

  Future<void> _save(List<Trip> trips) async {
    state = trips;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object?>[for (final Trip t in trips) t.toJson()]),
        );
  }
}
