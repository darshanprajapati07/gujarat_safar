import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';
import 'verification_status.dart';

/// Editorial content for one region. Everything except [region] is optional,
/// and the UI hides whatever is missing.
///
/// [status] covers the whole record. All text must come from verified
/// sources (spec sections 19, 20 and 35).
class RegionInfo {
  const RegionInfo({
    required this.region,
    this.status = VerificationStatus.unverified,
    this.intro,
    this.places = const <FeaturedItem>[],
    this.crafts = const <FeaturedItem>[],
    this.artisans = const <FeaturedItem>[],
    this.stories = const <FeaturedItem>[],
  });

  final Region region;
  final VerificationStatus status;
  final LocalizedText? intro;
  final List<FeaturedItem> places;
  final List<FeaturedItem> crafts;
  final List<FeaturedItem> artisans;
  final List<FeaturedItem> stories;

  bool get hasContent =>
      intro != null ||
          places.isNotEmpty ||
          crafts.isNotEmpty ||
          artisans.isNotEmpty ||
          stories.isNotEmpty;
}