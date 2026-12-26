import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../../regions/application/region_providers.dart';
import '../../../models/visited_place.dart';

/// Places the user marked "I've been here", most recent first.
/// Stored on the device only.
final visitedPlacesProvider =
    NotifierProvider<VisitedPlacesController, List<VisitedPlace>>(
      VisitedPlacesController.new,
    );

/// Whether the place [id] is marked as visited.
final isPlaceVisitedProvider = Provider.family<bool, String>(
  (ref, String id) =>
      ref.watch(visitedPlacesProvider).any((VisitedPlace p) => p.id == id),
);

/// Visited places per region, matched against each region's place list.
/// Reads the regions only once something has been visited.
final visitedByRegionProvider = Provider.autoDispose<Map<Region, int>>((ref) {
  final Set<String> ids = <String>{
    for (final VisitedPlace p in ref.watch(visitedPlacesProvider)) p.id,
  };
  if (ids.isEmpty) return const <Region, int>{};
  final Map<Region, int> out = <Region, int>{};
  for (final Region region in Region.values) {
    final RegionInfo? info = ref.watch(regionInfoProvider(region)).value;
    if (info == null) continue;
    final int n = info.places
        .where((FeaturedItem p) => ids.contains(p.id))
        .length;
    if (n > 0) out[region] = n;
  }
  return out;
});

class VisitedPlacesController extends Notifier<List<VisitedPlace>> {
  static const String storageKey = 'visited_places_v1';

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

  /// Marks [id] as visited today, or removes the mark if already visited.
  Future<void> toggle(
    String id, {
    required LocalizedText title,
    LocalizedText? location,
    Region? region,
  }) async {
    final bool visited = state.any((VisitedPlace p) => p.id == id);
    final List<VisitedPlace> next = visited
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
  }

  /// Adds a passport stamp for [id], or turns a remembered one into a
  /// check-in. The first visit's date is kept. Returns whether the place
  /// was new.
  Future<bool> stamp(
    String id, {
    required LocalizedText title,
    LocalizedText? location,
    Region? region,
    required bool checkedIn,
  }) async {
    final int i = state.indexWhere((VisitedPlace p) => p.id == id);
    final List<VisitedPlace> next;
    if (i >= 0) {
      if (!checkedIn || state[i].checkedIn) return false;
      next = List<VisitedPlace>.of(state)
        ..[i] = state[i].copyWith(checkedIn: true);
    } else {
      next = <VisitedPlace>[
        VisitedPlace(
          id: id,
          title: title,
          location: location,
          region: region,
          visitedOn: DateTime.now(),
          checkedIn: checkedIn,
        ),
        ...state,
      ];
    }
    state = next;
    await _save(next);
    return i < 0;
  }

  Future<void> clear() async {
    state = const <VisitedPlace>[];
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }

  Future<void> _save(List<VisitedPlace> places) {
    return ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object?>[
            for (final VisitedPlace p in places) p.toJson(),
          ]),
        );
  }
}
