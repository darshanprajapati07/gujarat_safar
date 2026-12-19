import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';

/// What kind of place it is. Names match `plKind` in the database
/// (tools/admin/src/schema.js), as do the other enums here.
enum PlKind {
  /// A beach (Shivrajpur, Tithal).
  beach,

  /// An island (Pirotan, Bet Dwarka).
  island,

  /// A hill or hill station (Saputara, Girnar).
  hill,

  /// A waterfall (Gira, Ninai).
  waterfall,

  /// A lake, a pond or a reservoir (Hamirsar, Sursagar).
  lake,

  /// A dam (Sardar Sarovar, Ukai).
  dam,

  /// A national park, a sanctuary or a forest for animals (Gir).
  wildlife,

  /// A bird sanctuary or a wetland (Nal Sarovar, Thol).
  birds,

  /// The Rann and the salt desert (White Rann, Little Rann).
  desert,

  /// A pilgrim place: a temple town, a shrine (Ambaji, Virpur).
  pilgrim,

  /// A city (Vadodara, Rajkot).
  city,

  /// A village worth the journey (Dhordo, Hodka).
  village,

  /// A museum or a science centre.
  museum,

  /// A garden, a park or a zoo.
  garden,

  /// A modern landmark: a riverfront, a bridge, a statue.
  landmark,

  /// Anything else.
  other,
}

/// What it is known or protected as.
enum PlBadge {
  /// A national park.
  nationalPark,

  /// A wildlife or bird sanctuary.
  sanctuary,

  /// A wetland of international importance under the Ramsar Convention.
  ramsar,

  /// A beach with the Blue Flag certificate.
  blueFlag,

  /// One of the twelve Jyotirlingas of Shiva.
  jyotirlinga,

  /// One of the Shakti Peethas of the Goddess.
  shaktiPeeth,

  /// One of the four Char Dham.
  charDham,

  /// A conservation reserve.
  conservationReserve,
}

/// The picture drawn for it when there is no photo.
enum PlMotif {
  sea,
  island,
  hill,
  waterfall,
  lake,
  dam,
  lion,
  deer,
  flamingo,
  desert,
  temple,
  city,
  village,
  museum,
  garden,
  landmark,
}

/// The place details of a culture item with `category: places`.
class PlaceInfo {
  const PlaceInfo({
    this.kind,
    this.badges = const <PlBadge>[],
    this.city,
    this.district,
    this.region,
    this.lat,
    this.lng,
    this.months = const <int>[],
    this.height,
    this.area,
    this.things = const <LocalizedText>[],
    this.facts = const <LocalizedText>[],
    this.stories = const <LocalizedText>[],
    this.tips = const <LocalizedText>[],
    this.reach = const <LocalizedText>[],
    this.links = const <FeaturedItem>[],
    this.motif,
  });

  final PlKind? kind;
  final List<PlBadge> badges;

  /// The town, taluka or nearest town.
  final LocalizedText? city;

  /// The district it is in.
  final LocalizedText? district;

  final Region? region;

  /// Where it is, in degrees, for the map, distances and directions.
  final double? lat;
  final double? lng;

  /// The best months to go, 1 (January) to 12, as the sources say.
  final List<int> months;

  /// Height above sea level, in metres.
  final int? height;

  /// Area in square kilometres.
  final double? area;

  /// What to do and see there.
  final List<LocalizedText> things;

  /// Short "did you know" facts.
  final List<LocalizedText> facts;

  /// Legends, told as legends.
  final List<LocalizedText> stories;

  /// What to know before going.
  final List<LocalizedText> tips;

  /// How to get there: nearest station, airport, road.
  final List<LocalizedText> reach;

  /// Heritage sites, festivals, crafts and food that go with it.
  final List<FeaturedItem> links;

  final PlMotif? motif;

  bool get hasPoint => lat != null && lng != null;

  /// Whether [month] (1 to 12) is a good month to go.
  bool goodIn(int month) => months.contains(month);
}
