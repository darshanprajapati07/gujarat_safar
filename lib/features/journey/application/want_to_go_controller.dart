import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/visited_place.dart';

/// Places the user wants to go to, newest first. Each is kept as a
/// [VisitedPlace] whose date is when it was added. Stored on the device and
/// in the account backup.
final wantToGoProvider =
    NotifierProvider<WantToGoController, List<VisitedPlace>>(
      WantToGoController.new,
    );

/// Whether the place [id] is on the want-to-go list.
final isWantedProvider = Provider.family<bool, String>(
  (ref, String id) =>
      ref.watch(wantToGoProvider).any((VisitedPlace p) => p.id == id),
);

class WantToGoController extends Notifier<List<VisitedPlace>> {
  static const String storageKey = 'want_to_go_v1';
  static const int maxPlaces = 200;

  @override
  List<VisitedPlace> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <VisitedPlace>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <VisitedPlace>[];
      return decoded
          .map(VisitedPlace.tryFromJson)
          .whereType<VisitedPlace>()
          .toList();
    } catch (_) {
      return const <VisitedPlace>[];
    }
  }

  /// Adds [id] to the list, or takes it off if it is there already.
  /// Returns false when the list is full.
  Future<bool> toggle(
    String id, {
    required LocalizedText title,
    LocalizedText? location,
    Region? region,
  }) async {
    final bool there = state.any((VisitedPlace p) => p.id == id);
    if (!there && state.length >= maxPlaces) return false;
    final List<VisitedPlace> next = there
        ? state.where((VisitedPlace p) => p.id != id).toList()
        : <VisitedPlace>[
            VisitedPlace(
              id: id,
              title: title,
              location: location,
              region: region,
              visitedOn: DateTime.now(),
            ),
            ...state,
          ];
    state = next;
    await _save(next);
    return true;
  }

  /// Takes [id] off the list, if it is there (for example once visited).
  Future<void> remove(String id) async {
    if (!state.any((VisitedPlace p) => p.id == id)) return;
    final List<VisitedPlace> next = state
        .where((VisitedPlace p) => p.id != id)
        .toList();
    state = next;
    await _save(next);
  }

  Future<void> clear() async {
    state = const <VisitedPlace>[];
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }

  Future<void> _save(List<VisitedPlace> places) {
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    if (places.isEmpty) return prefs.remove(storageKey);
    return prefs.setString(
      storageKey,
      jsonEncode(<Object?>[for (final VisitedPlace p in places) p.toJson()]),
    );
  }
}
