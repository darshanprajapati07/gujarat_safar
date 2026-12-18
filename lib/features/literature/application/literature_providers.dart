import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../../events/application/events_providers.dart';
import '../data/firestore_literature_repository.dart';
import '../domain/literature.dart';

final literatureRepositoryProvider = Provider<LiteratureRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyLiteratureRepository();
  }
  return FirestoreLiteratureRepository(ref.watch(firestoreProvider));
});

/// Every published literature entry, sorted. Kept for 10 minutes.
final literatureProvider = FutureProvider.autoDispose<List<LitEntry>>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortLit(await ref.watch(literatureRepositoryProvider).loadAll());
});

/// Today's line, from every famous line the team has published.
final quoteOfDayProvider = Provider.autoDispose<LitQuote?>((ref) {
  final List<LitEntry> all =
      ref.watch(literatureProvider).value ?? const <LitEntry>[];
  return quoteOfDay(all, ref.watch(todayProvider));
});

final literatureShelfProvider =
    NotifierProvider<LiteratureShelfController, LiteratureShelf>(
      LiteratureShelfController.new,
    );

/// What the user has noted: works read or to read, writers loved.
enum ShelfMark { read, toRead, loved }

class LiteratureShelf {
  const LiteratureShelf([this.marks = const <ShelfMark, Map<String, int>>{}]);

  /// Mark -> entry id -> when it was noted (milliseconds).
  final Map<ShelfMark, Map<String, int>> marks;

  bool has(ShelfMark mark, String id) => marks[mark]?.containsKey(id) ?? false;

  Set<String> ids(ShelfMark mark) =>
      marks[mark]?.keys.toSet() ?? const <String>{};

  int count(ShelfMark mark) => marks[mark]?.length ?? 0;
}

/// Stored as one list of records, so the account backup can merge two
/// phones record by record.
class LiteratureShelfController extends Notifier<LiteratureShelf> {
  static const String storageKey = 'literature_shelf_v1';

  /// For tests.
  DateTime Function() clock = DateTime.now;

  @override
  LiteratureShelf build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const LiteratureShelf();
    final Map<ShelfMark, Map<String, int>> marks =
        <ShelfMark, Map<String, int>>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const LiteratureShelf();
      for (final Object? r in decoded) {
        if (r is! Map) continue;
        final ShelfMark? mark = ShelfMark.values.asNameMap()[r['kind']];
        final Object? id = r['id'];
        final Object? at = r['at'];
        if (mark == null || id is! String || at is! int) continue;
        (marks[mark] ??= <String, int>{})[id] = at;
      }
    } on FormatException {
      return const LiteratureShelf();
    }
    return LiteratureShelf(marks);
  }

  /// Completes with true when the mark is now on. A work that has been read
  /// is no longer one still to read.
  Future<bool> toggle(ShelfMark mark, String id) async {
    final bool on = !state.has(mark, id);
    await set(mark, id, on: on);
    return on;
  }

  Future<void> set(ShelfMark mark, String id, {required bool on}) async {
    if (state.has(mark, id) == on) return;
    final Map<ShelfMark, Map<String, int>> next =
        <ShelfMark, Map<String, int>>{
          for (final ShelfMark m in ShelfMark.values)
            m: Map<String, int>.of(state.marks[m] ?? const <String, int>{}),
        };
    if (on) {
      next[mark]![id] = clock().millisecondsSinceEpoch;
      if (mark == ShelfMark.read) next[ShelfMark.toRead]!.remove(id);
      if (mark == ShelfMark.toRead) next[ShelfMark.read]!.remove(id);
    } else {
      next[mark]!.remove(id);
    }
    state = LiteratureShelf(next);
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object>[
            for (final MapEntry<ShelfMark, Map<String, int>> m in next.entries)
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
