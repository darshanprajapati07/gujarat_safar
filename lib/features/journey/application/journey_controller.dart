import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/journey_entry.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';

/// The journey log, most recent first. Stored on the device only; nothing
/// leaves the phone before Phase 14.
final journeyProvider = NotifierProvider<JourneyController, List<JourneyEntry>>(
  JourneyController.new,
);

/// Regions the user has opened.
final exploredRegionsProvider = Provider<Set<Region>>((ref) {
  final Map<String, Region> byName = Region.values.asNameMap();
  final Set<Region> explored = <Region>{};
  for (final JourneyEntry e in ref.watch(journeyProvider)) {
    final Region? region = e.kind == JourneyKind.region ? byName[e.id] : null;
    if (region != null) explored.add(region);
  }
  return explored;
});

/// Explored regions, first explored first (the log is newest first; a
/// revisit moves a region later).
final exploredRegionOrderProvider = Provider<List<Region>>((ref) {
  final Map<String, Region> byName = Region.values.asNameMap();
  return <Region>[
    for (final JourneyEntry e in ref.watch(journeyProvider).reversed)
      if (e.kind == JourneyKind.region && byName[e.id] != null) byName[e.id]!,
  ];
});

class JourneyController extends Notifier<List<JourneyEntry>> {
  static const String storageKey = 'journey_log_v1';
  static const int maxEntries = 500;

  @override
  List<JourneyEntry> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <JourneyEntry>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <JourneyEntry>[];
      return decoded
          .map(JourneyEntry.tryFromJson)
          .whereType<JourneyEntry>()
          .toList();
    } catch (_) {
      return const <JourneyEntry>[];
    }
  }

  /// Records that [id] was opened. One entry per item: reopening moves it to
  /// the top and refreshes its time.
  Future<void> record(
    JourneyKind kind,
    String id, {
    LocalizedText? title,
    bool isPlace = false,
    String? category,
  }) async {
    JourneyEntry? before;
    for (final JourneyEntry e in state) {
      if (e.kind == kind && e.id == id) before = e;
    }
    final DateTime now = DateTime.now();
    final JourneyEntry entry = JourneyEntry(
      kind: kind,
      id: id,
      title: title,
      isPlace: isPlace,
      category: category ?? before?.category,
      visitedAt: now,
      // A passport stamp keeps the day it was first earned.
      firstAt: before?.firstAt ?? now,
    );
    final List<JourneyEntry> next = <JourneyEntry>[
      entry,
      ...state.where((JourneyEntry e) => !(e.kind == kind && e.id == id)),
    ];
    if (next.length > maxEntries) next.removeRange(maxEntries, next.length);
    state = next;
    await _save(next);
  }

  Future<void> clear() async {
    state = const <JourneyEntry>[];
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }

  Future<void> _save(List<JourneyEntry> entries) {
    return ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object?>[
            for (final JourneyEntry e in entries) e.toJson(),
          ]),
        );
  }
}
