import 'featured_item.dart';
import 'gallery_image.dart';
import 'localized_text.dart';
import 'verification_status.dart';

/// An editorial story (spec section 24). Everything except [id] and [title]
/// is optional, and the UI hides whatever is missing.
class StoryItem {
  const StoryItem({
    required this.id,
    required this.title,
    this.status = VerificationStatus.unverified,
    this.imageUrl,
    this.imageDescription,
    this.location,
    this.summary,
    this.body = const <LocalizedText>[],
    this.photos = const <GalleryImage>[],
    this.videos = const <FeaturedItem>[],
    this.crafts = const <FeaturedItem>[],
    this.artisans = const <FeaturedItem>[],
    this.places = const <FeaturedItem>[],
    this.references = const <String>[],
    this.audioUrl,
    this.narrator,
  });

  final String id;
  final LocalizedText title;
  final VerificationStatus status;

  /// Hero image: an optimised rendition, not the original.
  final String? imageUrl;
  final LocalizedText? imageDescription;

  final LocalizedText? location;

  /// A short lead paragraph.
  final LocalizedText? summary;

  /// The story text, one entry per paragraph.
  final List<LocalizedText> body;

  final List<GalleryImage> photos;
  final List<FeaturedItem> videos;
  final List<FeaturedItem> crafts;
  final List<FeaturedItem> artisans;
  final List<FeaturedItem> places;

  final List<String> references;

  /// A recorded narration (https audio file), and who reads it.
  final String? audioUrl;
  final LocalizedText? narrator;
}
