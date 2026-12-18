import 'featured_item.dart';
import 'localized_text.dart';
import 'verification_status.dart';

/// One video (spec section 24). Everything except [id] and [title] is
/// optional. A video should connect back to a culture item, person, place or
/// story through [related].
///
/// Never invent values (spec section 35).
class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    this.status = VerificationStatus.unverified,
    this.videoUrl,
    this.posterUrl,
    this.duration,
    this.description,
    this.transcript,
    this.related = const <FeaturedItem>[],
    this.references = const <String>[],
  });

  final String id;
  final LocalizedText title;
  final VerificationStatus status;

  /// An https link to the video file.
  final String? videoUrl;

  /// A thumbnail shown before playback, never the original frame grab.
  final String? posterUrl;

  final Duration? duration;
  final LocalizedText? description;

  /// Full text of what is said, for accessibility.
  final LocalizedText? transcript;

  final List<FeaturedItem> related;
  final List<String> references;
}
