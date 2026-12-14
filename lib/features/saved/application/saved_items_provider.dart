import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/saved_item.dart';
import 'saved_artisan_controller.dart';
import 'saved_culture_controller.dart';
import 'saved_ids_controller.dart';
import 'saved_product_controller.dart';
import 'saved_snapshots_controller.dart';
import 'saved_story_controller.dart';
import 'saved_video_controller.dart';

/// Everything saved, newest first. Older saves with no snapshot come last.
final savedItemsProvider = Provider<List<SavedItem>>((ref) {
  final Map<String, SavedItem> snapshots = ref.watch(savedSnapshotsProvider);
  final List<SavedItem> all = <SavedItem>[];

  void add(SavedKind kind, Set<String> ids) {
    for (final String id in ids) {
      all.add(
        snapshots[SavedItem(kind: kind, id: id).key] ??
            SavedItem(kind: kind, id: id),
      );
    }
  }

  add(SavedKind.culture, ref.watch(savedCultureIdsProvider));
  add(SavedKind.artisan, ref.watch(savedArtisanIdsProvider));
  add(SavedKind.product, ref.watch(savedProductIdsProvider));
  add(SavedKind.story, ref.watch(savedStoryIdsProvider));
  add(SavedKind.video, ref.watch(savedVideoIdsProvider));

  final List<SavedItem> dated =
      all.where((SavedItem i) => i.savedAt != null).toList()
        ..sort((SavedItem a, SavedItem b) => b.savedAt!.compareTo(a.savedAt!));
  final List<SavedItem> undated = all
      .where((SavedItem i) => i.savedAt == null)
      .toList();
  return <SavedItem>[...dated, ...undated];
});

/// The controller that owns saves of this [kind].
SavedIdsController savedControllerFor(WidgetRef ref, SavedKind kind) {
  switch (kind) {
    case SavedKind.culture:
      return ref.read(savedCultureIdsProvider.notifier);
    case SavedKind.artisan:
      return ref.read(savedArtisanIdsProvider.notifier);
    case SavedKind.product:
      return ref.read(savedProductIdsProvider.notifier);
    case SavedKind.story:
      return ref.read(savedStoryIdsProvider.notifier);
    case SavedKind.video:
      return ref.read(savedVideoIdsProvider.notifier);
  }
}
