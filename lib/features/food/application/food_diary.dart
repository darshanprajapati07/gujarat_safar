import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';

final foodDiaryProvider = NotifierProvider<FoodDiaryController, FoodDiary>(
  FoodDiaryController.new,
);

/// What the user has noted about a dish.
enum FoodMark { tasted, want, cooked }

/// The dishes the user has tasted, wants to taste, or has cooked.
class FoodDiary {
  const FoodDiary([this.marks = const <FoodMark, Map<String, int>>{}]);

  /// Mark -> dish id -> when it was noted (milliseconds).
  final Map<FoodMark, Map<String, int>> marks;

  bool has(FoodMark mark, String id) => marks[mark]?.containsKey(id) ?? false;

  Set<String> ids(FoodMark mark) =>
      marks[mark]?.keys.toSet() ?? const <String>{};
}

/// Stored as one list of records, so the account backup can merge two
/// phones record by record.
class FoodDiaryController extends Notifier<FoodDiary> {
  static const String storageKey = 'food_progress_v1';

  /// For tests.
  DateTime Function() clock = DateTime.now;

  @override
  FoodDiary build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const FoodDiary();
    final Map<FoodMark, Map<String, int>> marks =
        <FoodMark, Map<String, int>>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const FoodDiary();
      for (final Object? r in decoded) {
        if (r is! Map) continue;
        final FoodMark? mark = FoodMark.values.asNameMap()[r['kind']];
        final Object? id = r['id'];
        final Object? at = r['at'];
        if (mark == null || id is! String || at is! int) continue;
        (marks[mark] ??= <String, int>{})[id] = at;
      }
    } on FormatException {
      return const FoodDiary();
    }
    return FoodDiary(marks);
  }

  /// Completes with true when the mark is now on. A dish that has been
  /// tasted or cooked is no longer one the user still wants to taste.
  Future<bool> toggle(FoodMark mark, String id) async {
    final bool on = !state.has(mark, id);
    await set(mark, id, on: on);
    return on;
  }

  Future<void> set(FoodMark mark, String id, {required bool on}) async {
    if (state.has(mark, id) == on) return;
    final Map<FoodMark, Map<String, int>> next = <FoodMark, Map<String, int>>{
      for (final FoodMark m in FoodMark.values)
        m: Map<String, int>.of(state.marks[m] ?? const <String, int>{}),
    };
    if (on) {
      next[mark]![id] = clock().millisecondsSinceEpoch;
      if (mark != FoodMark.want) next[FoodMark.want]!.remove(id);
    } else {
      next[mark]!.remove(id);
    }
    state = FoodDiary(next);
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object>[
            for (final MapEntry<FoodMark, Map<String, int>> m in next.entries)
              for (final MapEntry<String, int> e in m.value.entries)
                <String, Object>{
                  'kind': m.key.name,
                  'id': e.key,
                  'at': e.value,
                },
          ]),
        );
  }
}
