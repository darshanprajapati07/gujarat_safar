import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';

/// Ids the user has saved, kept locally. Phase 12 builds the Saved tab on
/// this. It stores ids only: before listing an id, Phase 12 must re-check
/// that the item is still visible under the content policy.
final savedItemIdsProvider = NotifierProvider<SavedItemIds, Set<String>>(
  SavedItemIds.new,
);

class SavedItemIds extends Notifier<Set<String>> {
  static const String _key = 'saved_item_ids';

  @override
  Set<String> build() {
    final List<String> stored =
        ref.watch(sharedPreferencesProvider).getStringList(_key) ??
        const <String>[];
    return stored.toSet();
  }

  Future<void> toggle(String id) async {
    final Set<String> next = Set<String>.of(state);
    if (!next.remove(id)) next.add(id);
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(_key, next.toList());
  }
}
