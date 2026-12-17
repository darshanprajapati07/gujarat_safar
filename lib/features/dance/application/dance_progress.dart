import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';

final danceProgressProvider =
    NotifierProvider<DanceProgressController, DanceProgress>(
      DanceProgressController.new,
    );

/// The dances the user says they know, and the days they practised.
class DanceProgress {
  const DanceProgress({
    this.learned = const <String, int>{},
    this.days = const <String, int>{},
  });

  /// Dance id -> when it was marked (milliseconds).
  final Map<String, int> learned;

  /// "2026-12-17" -> seconds practised that day.
  final Map<String, int> days;

  /// Nine lamps, for the nine nights of Navratri: one for every day with at
  /// least a minute of practice.
  static const int lamps = 9;
  static const int lampSeconds = 60;

  int get practisedDays =>
      days.values.where((int s) => s >= lampSeconds).length;

  /// Lit lamps in the current set of nine; all nine stay lit until the next
  /// day of practice starts a new set.
  int get litLamps {
    final int n = practisedDays;
    return n == 0 ? 0 : (n - 1) % lamps + 1;
  }

  /// Sets of nine completed.
  int get garlands => practisedDays ~/ lamps;
}

/// Stored as one list of records, so the account backup can merge two
/// phones record by record.
class DanceProgressController extends Notifier<DanceProgress> {
  static const String storageKey = 'dance_progress_v1';

  /// Older days are dropped, which keeps the backup small.
  static const int maxDays = 400;

  /// For tests.
  DateTime Function() clock = DateTime.now;

  final Map<String, int> _dayAt = <String, int>{};

  static String dayKey(DateTime t) =>
      '${t.year}-${'${t.month}'.padLeft(2, '0')}-${'${t.day}'.padLeft(2, '0')}';

  @override
  DanceProgress build() {
    _dayAt.clear();
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const DanceProgress();
    final Map<String, int> learned = <String, int>{};
    final Map<String, int> days = <String, int>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const DanceProgress();
      for (final Object? r in decoded) {
        if (r is! Map) continue;
        final Object? id = r['id'];
        final Object? at = r['at'];
        if (id is! String || at is! int) continue;
        switch (r['kind']) {
          case 'learned':
            learned[id] = at;
          case 'day':
            if (r['secs'] case final int s) {
              days[id] = s;
              _dayAt[id] = at;
            }
        }
      }
    } on FormatException {
      return const DanceProgress();
    }
    return DanceProgress(learned: learned, days: days);
  }

  Future<void> toggleLearned(String danceId) {
    final Map<String, int> next = Map<String, int>.of(state.learned);
    if (next.remove(danceId) == null) {
      next[danceId] = clock().millisecondsSinceEpoch;
    }
    return _save(DanceProgress(learned: next, days: state.days));
  }

  /// Adds practice time to today. Completes with true when this lit today's
  /// lamp.
  Future<bool> practised(Duration time) async {
    if (time.inSeconds <= 0) return false;
    final DateTime now = clock();
    final String day = dayKey(now);
    final int before = state.days[day] ?? 0;
    final int after = before + time.inSeconds;
    final Map<String, int> days = Map<String, int>.of(state.days)
      ..[day] = after;
    _dayAt[day] = now.millisecondsSinceEpoch;
    if (days.length > maxDays) {
      final List<String> old = days.keys.toList()..sort();
      old.take(days.length - maxDays).forEach(days.remove);
    }
    await _save(DanceProgress(learned: state.learned, days: days));
    return before < DanceProgress.lampSeconds &&
        after >= DanceProgress.lampSeconds;
  }

  Future<void> _save(DanceProgress next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object>[
            for (final MapEntry<String, int> e in next.learned.entries)
              <String, Object>{'kind': 'learned', 'id': e.key, 'at': e.value},
            for (final MapEntry<String, int> e in next.days.entries)
              <String, Object>{
                'kind': 'day',
                'id': e.key,
                'at': _dayAt[e.key] ?? 0,
                'secs': e.value,
              },
          ]),
        );
  }
}
