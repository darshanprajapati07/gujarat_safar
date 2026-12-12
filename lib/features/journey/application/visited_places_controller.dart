import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/localized_text.dart';
import '../../../models/visited_place.dart';

/// Places the user marked "I've been here", most recent first.
/// Stored on the device only.
final visitedPlacesProvider =
    NotifierProvider<VisitedPlacesController, List<VisitedPlace>>(
  VisitedPlacesController.new,
);

/// Whether the place [id] is marked as visited.
final isPlaceVisitedProvider = Provider.family<bool, String>(
  (ref, String id) => ref
      .watch(visitedPlacesProvider)
      .any((VisitedPlace p) => p.id == id),
);

class VisitedPlacesController extends Notifier<List<VisitedPlace>> {
  static const String storageKey = 'visited_places_v1';

  @override
  List<VisitedPlace> build() {
    final String? raw =
        ref.watch(sharedPreferencesProvider).getString(storageKey);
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

  /// Marks [id] as visited today, or removes the mark if already visited.
  Future<void> toggle(
    String id, {
    required LocalizedText title,
    LocalizedText? location,
  }) async {
    final bool visited = state.any((VisitedPlace p) => p.id == id);
    final List<VisitedPlace> next = visited
        ? state.where((VisitedPlace p) => p.id != id).toList()
        : <VisitedPlace>[
            VisitedPlace(
              id: id,
              title: title,
              location: location,
              visitedOn: DateTime.now(),
            ),
            ...state,
          ];
    state = next;
    await _save(next);
  }

  Future<void> clear() async {
    state = const <VisitedPlace>[];
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }

  Future<void> _save(List<VisitedPlace> places) {
    return ref.read(sharedPreferencesProvider).setString(
          storageKey,
          jsonEncode(
            <Object?>[for (final VisitedPlace p in places) p.toJson()],
          ),
        );
  }
}
