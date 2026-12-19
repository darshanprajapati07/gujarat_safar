import 'culture_category.dart';
import 'dance_info.dart';
import 'featured_item.dart';
import 'food_info.dart';
import 'festival_info.dart';
import 'heritage_info.dart';
import 'literature_info.dart';
import 'local_product_info.dart';
import 'localized_text.dart';
import 'people_info.dart';
import 'place_info.dart';
import 'verification_status.dart';
import 'watch_video.dart';

/// One piece of cultural content: a craft, dance, food, festival and so on
/// (spec section 21). Everything except [id] and [title] is optional, and the
/// UI hides whatever is missing.
///
/// Never invent values: anything uncertain stays `null` or
/// [VerificationStatus.unverified] (spec section 35).
class CultureItem {
  const CultureItem({
    required this.id,
    required this.title,
    this.status = VerificationStatus.unverified,
    this.category,
    this.imageUrl,
    this.imageDescription,
    this.location,
    this.tags = const <LocalizedText>[],
    this.about,
    this.history,
    this.howItsMade,
    this.significance,
    this.videoUrl,
    this.watchVideos = const <WatchVideo>[],
    this.makers = const <FeaturedItem>[],
    this.products = const <FeaturedItem>[],
    this.places = const <FeaturedItem>[],
    this.stories = const <FeaturedItem>[],
    this.references = const <String>[],
    this.audioUrl,
    this.narrator,
    this.bestTime,
    this.timings,
    this.entry,
    this.howToReach,
    this.mapQuery,
    this.dance,
    this.food,
    this.literature,
    this.festival,
    this.heritage,
    this.place,
    this.people,
    this.localProduct,
  });

  final String id;
  final LocalizedText title;
  final VerificationStatus status;

  /// Explore category; `null` when missing or unknown.
  final CultureCategory? category;

  /// Hero image. Large, but still an optimised rendition, not the original.
  final String? imageUrl;

  /// Describes the hero image for screen readers.
  final LocalizedText? imageDescription;

  final LocalizedText? location;
  final List<LocalizedText> tags;

  final LocalizedText? about;
  final LocalizedText? history;
  final LocalizedText? howItsMade;
  final LocalizedText? significance;

  /// Rendered in Phase 10 ("Watch the process").
  final String? videoUrl;

  /// Videos on YouTube, best first.
  final List<WatchVideo> watchVideos;

  final List<FeaturedItem> makers;
  final List<FeaturedItem> products;
  final List<FeaturedItem> places;
  final List<FeaturedItem> stories;

  /// Where the information came from (spec sections 35 and 36).
  final List<String> references;

  /// A recorded narration (https audio file), and who reads it.
  final String? audioUrl;
  final LocalizedText? narrator;

  // Visit details, for places only. Shown only when the content team has
  // filled them in.
  final LocalizedText? bestTime;
  final LocalizedText? timings;
  final LocalizedText? entry;
  final LocalizedText? howToReach;

  /// What to search for in Maps, e.g. "Dholavira, Kutch, Gujarat". When
  /// missing, the title and location are used.
  final String? mapQuery;

  /// Set for dances only (category [CultureCategory.folkDance]).
  final DanceInfo? dance;

  /// Set only for food.
  final FoodInfo? food;

  /// Set only for literature: writers, works, forms, ages, awards.
  final LiteratureInfo? literature;

  /// Set only for festivals: date, region, rituals, food and more.
  final FestivalInfo? festival;

  /// Only for heritage (category 'heritage').
  final HeritageInfo? heritage;

  /// Only for places (category 'places').
  final PlaceInfo? place;

  /// Only for People & stories (category 'people'): a person or a book.
  final PeopleInfo? people;

  /// Only for local products (category 'localProducts').
  final LocalProductInfo? localProduct;

  bool get isPlace => category == CultureCategory.places;

  /// A place one can go to: places and heritage sites get visit details,
  /// directions and trip stops.
  bool get isVisitable => isPlace || category == CultureCategory.heritage;
}
