import '../../../models/video_item.dart';
import '../domain/video_repository.dart';

/// Used until verified content exists. Replaced in Phase 14.
class EmptyVideoRepository implements VideoRepository {
  const EmptyVideoRepository();

  @override
  Future<VideoItem?> load(String id) async => null;
}
