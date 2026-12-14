import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/localized_text.dart';
import '../../../models/saved_item.dart';

/// Titles and times for saved items, keyed "kind:id". Stored on the device
/// only. The ID lists remain the source of truth for "is this saved".
final savedSnapshotsProvider =
    NotifierProvider<SavedSnapshotsController, Map<String, SavedItem>>(
      SavedSnapshotsController.new,
    );

class SavedSnapshotsController extends Notifier<Map<String, SavedItem>> {
  static const String storageKey = 'saved_snapshots_v1';

  @override
  Map<String, SavedItem> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <String, SavedItem>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <String, SavedItem>{};
      return <String, SavedItem>{
        for (final SavedItem item
            in decoded.map(SavedItem.tryFromJson).whereType<SavedItem>())
          item.key: item,
      };
    } catch (_) {
      return const <String, SavedItem>{};
    }
  }

  Future<void> put(SavedKind kind, String id, LocalizedText title) {
    final SavedItem item = SavedItem(
      kind: kind,
      id: id,
      title: title,
      savedAt: DateTime.now(),
    );
    state = <String, SavedItem>{...state, item.key: item};
    return _save();
  }

  Future<void> remove(SavedKind kind, String id) {
    final String key = SavedItem(kind: kind, id: id).key;
    if (!state.containsKey(key)) return Future<void>.value();
    state = <String, SavedItem>{...state}..remove(key);
    return _save();
  }

  Future<void> _save() {
    return ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object?>[
            for (final SavedItem i in state.values) i.toJson(),
          ]),
        );
  }
}
