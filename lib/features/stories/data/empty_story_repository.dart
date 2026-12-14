import '../../../models/story_item.dart';
import '../domain/story_repository.dart';

/// Used until verified content exists. Replaced in Phase 14.
class EmptyStoryRepository implements StoryRepository {
  const EmptyStoryRepository();

  @override
  Future<StoryItem?> load(String id) async => null;
}
