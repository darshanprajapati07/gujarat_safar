import '../../../models/video_item.dart';

abstract interface class VideoRepository {
  /// Returns `null` when no video has this [id].
  Future<VideoItem?> load(String id);
}
