import '../../../models/story_item.dart';

abstract interface class StoryRepository {
  /// Returns `null` when no story has this [id].
  Future<StoryItem?> load(String id);
}
