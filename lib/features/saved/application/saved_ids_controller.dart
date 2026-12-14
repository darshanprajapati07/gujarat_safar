import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/localized_text.dart';
import '../../../models/saved_item.dart';
import 'saved_snapshots_controller.dart';

/// IDs the user has saved, kept on the device. Subclasses choose the storage
/// key and the kind. Saving with a [title] also stores a snapshot so the Saved
/// tab can list the item without loading it.
abstract class SavedIdsController extends Notifier<Set<String>> {
  String get storageKey;
  SavedKind get kind;

  @override
  Set<String> build() {
    final List<String> stored =
        ref.watch(sharedPreferencesProvider).getStringList(storageKey) ??
        const <String>[];
    return stored.toSet();
  }

  Future<void> toggle(String id, {LocalizedText? title}) =>
      setSaved(id, !state.contains(id), title: title);

  Future<void> setSaved(String id, bool saved, {LocalizedText? title}) async {
    final Set<String> next = <String>{...state};
    if (saved) {
      next.add(id);
    } else {
      next.remove(id);
    }
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(storageKey, next.toList());

    final SavedSnapshotsController snapshots = ref.read(
      savedSnapshotsProvider.notifier,
    );
    if (!saved) {
      await snapshots.remove(kind, id);
    } else if (title != null) {
      await snapshots.put(kind, id, title);
    }
  }
}
