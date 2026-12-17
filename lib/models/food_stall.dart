import 'featured_item.dart';
import 'gallery_image.dart';
import 'localized_text.dart';
import 'region.dart';
import 'verification_status.dart';
import 'watch_video.dart';

/// A stall, shop or eating house known for a dish. Everything comes from a
/// public source (listed in [references]); whoever runs it is named only
/// when that source names them.
class FoodStall {
  const FoodStall({
    required this.id,
    required this.name,
    this.status = VerificationStatus.unverified,
    this.featured = false,
    this.city,
    this.region,
    this.famousFor,
    this.dishes = const <FeaturedItem>[],
    this.address,
    this.mapQuery,
    this.timings,
    this.branches,
    this.founder,
    this.runBy,
    this.since,
    this.about,
    this.story,
    this.imageUrl,
    this.thumbUrl,
    this.imageDescription,
    this.photos = const <GalleryImage>[],
    this.watchVideos = const <WatchVideo>[],
    this.references = const <String>[],
  });

  final String id;
  final LocalizedText name;
  final VerificationStatus status;
  final bool featured;
  final LocalizedText? city;
  final Region? region;

  /// One short line: what people come here to eat.
  final LocalizedText? famousFor;

  /// The dishes in the app to eat here.
  final List<FeaturedItem> dishes;
  final LocalizedText? address;
  final String? mapQuery;
  final LocalizedText? timings;
  final LocalizedText? branches;
  final LocalizedText? founder;
  final LocalizedText? runBy;

  /// The year it opened.
  final int? since;
  final LocalizedText? about;
  final LocalizedText? story;
  final String? imageUrl;
  final String? thumbUrl;
  final LocalizedText? imageDescription;
  final List<GalleryImage> photos;
  final List<WatchVideo> watchVideos;
  final List<String> references;

  String? get image => thumbUrl ?? imageUrl;

  /// What to search for in Maps: the editors' text, else name and address
  /// (English when known, as Maps reads it more reliably).
  String get mapsText {
    final String? q = mapQuery?.trim();
    if (q != null && q.isNotEmpty) return q;
    String pick(LocalizedText t) =>
        (t.en != null && t.en!.trim().isNotEmpty) ? t.en!.trim() : t.gu;
    return <String>[
      pick(name),
      if (address ?? city case final LocalizedText at) pick(at),
    ].join(', ');
  }
}
