import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/trip_kit.dart';

/// Each trip's packing list, people and spending, by trip id. Kept on the
/// phone and in the account backup.
final tripKitsProvider =
    NotifierProvider<TripKitsController, Map<String, TripKit>>(
      TripKitsController.new,
    );

final tripKitProvider = Provider.autoDispose.family<TripKit, String>(
  (ref, id) => ref.watch(tripKitsProvider)[id] ?? const TripKit(),
);

class TripKitsController extends Notifier<Map<String, TripKit>> {
  static const String storageKey = 'trip_kit_v1';
  static const int maxTrips = 50;

  /// Stored as a list of records, one per trip, each with the trip's
  /// [id], so the account backup can merge phones trip by trip.
  @override
  Map<String, TripKit> build() {
    final String? raw = ref
        .read(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <String, TripKit>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <String, TripKit>{};
      return <String, TripKit>{
        for (final Object? e in decoded.take(maxTrips))
          if (e is Map && e['id'] is String)
            e['id'] as String: TripKit.fromJson(e),
      };
    } catch (_) {
      return const <String, TripKit>{};
    }
  }

  TripKit of(String id) => state[id] ?? const TripKit();

  Future<void> update(String id, TripKit Function(TripKit) change) async {
    final TripKit next = change(of(id));
    final Map<String, TripKit> all = <String, TripKit>{...state};
    if (next.isEmpty) {
      all.remove(id);
    } else {
      all[id] = next;
    }
    state = all;
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    if (all.isEmpty) {
      await prefs.remove(storageKey);
    } else {
      await prefs.setString(
        storageKey,
        jsonEncode(<Object?>[
          for (final MapEntry<String, TripKit> e in all.entries)
            <String, Object?>{'id': e.key, ...e.value.toJson()},
        ]),
      );
    }
  }

  /// Adds the ready-made lines for [groups] that aren't on the list yet.
  Future<void> addReadyMade(String id, List<PackGroup> groups) =>
      update(id, (TripKit k) {
        final Set<String> have = <String>{
          for (final PackLine l in k.packing) l.key,
        };
        return k.copyWith(
          started: true,
          packing: <PackLine>[
            ...k.packing,
            for (final PackGroup g in groups)
              for (final PackItem i in packGroups[g]!)
                if (have.add('i:${i.name}')) PackLine(item: i),
          ].take(TripKit.maxLines).toList(),
        );
      });

  Future<void> addLine(String id, String text) => update(id, (TripKit k) {
    final String t = text.trim();
    if (t.isEmpty || k.packing.length >= TripKit.maxLines) return k;
    final String cut = t.length > TripKit.maxText
        ? t.substring(0, TripKit.maxText)
        : t;
    if (k.packing.any((PackLine l) => l.key == 't:$cut')) return k;
    return k.copyWith(
      packing: <PackLine>[
        ...k.packing,
        PackLine(text: cut),
      ],
    );
  });

  Future<void> togglePacked(String id, String key) => update(
    id,
    (TripKit k) => k.copyWith(
      packing: <PackLine>[
        for (final PackLine l in k.packing)
          l.key == key ? l.copyWith(packed: !l.packed) : l,
      ],
    ),
  );

  Future<void> removeLine(String id, String key) => update(
    id,
    (TripKit k) => k.copyWith(
      packing: <PackLine>[
        for (final PackLine l in k.packing)
          if (l.key != key) l,
      ],
    ),
  );

  /// Sets the people sharing the costs. Spending paid by someone who is
  /// taken off goes to the first person.
  Future<void> setPeople(String id, List<String> people) =>
      update(id, (TripKit k) {
        final List<String> names = <String>[
          for (final String p in people.take(TripKit.maxPeople))
            if (p.trim().isNotEmpty)
              p.trim().length > 40 ? p.trim().substring(0, 40) : p.trim(),
        ];
        final int heads = names.isEmpty ? 1 : names.length;
        return k.copyWith(
          people: names,
          expenses: <Expense>[
            for (final Expense e in k.expenses)
              e.paidBy < heads
                  ? e
                  : Expense(
                      id: e.id,
                      what: e.what,
                      rupees: e.rupees,
                      kind: e.kind,
                      paidBy: 0,
                      day: e.day,
                    ),
          ],
        );
      });

  /// Adds or replaces (same id) an expense.
  Future<void> putExpense(String id, Expense e) => update(id, (TripKit k) {
    final List<Expense> list = <Expense>[
      for (final Expense x in k.expenses)
        if (x.id != e.id) x,
    ];
    if (list.length >= TripKit.maxExpenses) return k;
    return k.copyWith(expenses: <Expense>[e, ...list]);
  });

  Future<void> removeExpense(String id, String expenseId) => update(
    id,
    (TripKit k) => k.copyWith(
      expenses: <Expense>[
        for (final Expense x in k.expenses)
          if (x.id != expenseId) x,
      ],
    ),
  );

  /// Forgets everything of a deleted trip.
  Future<void> forget(String id) => update(id, (_) => const TripKit());
}

/// Each trip's bookings, by trip id. Kept on the phone only, never backed
/// up, so a lost account can't show them.
final tripBookingsProvider =
    NotifierProvider<TripBookingsController, Map<String, List<Booking>>>(
      TripBookingsController.new,
    );

class TripBookingsController extends Notifier<Map<String, List<Booking>>> {
  static const String storageKey = 'trip_bookings_v1';
  static const int maxPerTrip = 40;

  @override
  Map<String, List<Booking>> build() {
    final String? raw = ref
        .read(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <String, List<Booking>>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) return const <String, List<Booking>>{};
      return <String, List<Booking>>{
        for (final MapEntry<Object?, Object?> e in decoded.entries)
          if (e.key is String && e.value is List)
            e.key as String: (e.value as List)
                .take(maxPerTrip)
                .map(Booking.tryFromJson)
                .whereType<Booking>()
                .toList(),
      };
    } catch (_) {
      return const <String, List<Booking>>{};
    }
  }

  Future<void> _save(Map<String, List<Booking>> all) async {
    all.removeWhere((String _, List<Booking> v) => v.isEmpty);
    state = all;
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    if (all.isEmpty) {
      await prefs.remove(storageKey);
    } else {
      await prefs.setString(
        storageKey,
        jsonEncode(<String, Object?>{
          for (final MapEntry<String, List<Booking>> e in all.entries)
            e.key: <Object?>[for (final Booking b in e.value) b.toJson()],
        }),
      );
    }
  }

  Future<void> put(String tripId, Booking b) {
    final List<Booking> list = <Booking>[
      for (final Booking x in state[tripId] ?? const <Booking>[])
        if (x.id != b.id) x,
    ];
    if (list.length >= maxPerTrip) return Future<void>.value();
    return _save(<String, List<Booking>>{
      ...state,
      tripId: <Booking>[...list, b],
    });
  }

  Future<void> remove(String tripId, String bookingId) =>
      _save(<String, List<Booking>>{
        ...state,
        tripId: <Booking>[
          for (final Booking x in state[tripId] ?? const <Booking>[])
            if (x.id != bookingId) x,
        ],
      });

  Future<void> forget(String tripId) =>
      _save(<String, List<Booking>>{...state}..remove(tripId));
}
