import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';
import 'verification_status.dart';

/// One step on a region's timeline: when, and what happened.
class RegionStep {
  const RegionStep({required this.when, required this.text});

  final LocalizedText when;
  final LocalizedText text;
}

/// One district of a region, as a source gives it.
class RegionDistrict {
  const RegionDistrict({
    required this.name,
    this.hq,
    this.formed,
    this.areaKm2,
    this.people2011,
    this.lat,
    this.lng,
  });

  final LocalizedText name;

  /// Its headquarters town.
  final LocalizedText? hq;

  /// When it was formed (1 May 1960 for those as old as the state).
  final DateTime? formed;
  final int? areaKm2;

  /// Its population at the 2011 Census.
  final int? people2011;

  /// Where its headquarters is, for the map.
  final double? lat;
  final double? lng;

  bool get onMap => lat != null && lng != null;
}

class RegionInfo {
  const RegionInfo({
    required this.region,
    this.status = VerificationStatus.unverified,
    this.tagline,
    this.intro,
    this.grouping,
    this.land = const <LocalizedText>[],
    this.rivers = const <LocalizedText>[],
    this.nature = const <LocalizedText>[],
    this.history = const <RegionStep>[],
    this.speech = const <LocalizedText>[],
    this.facts = const <LocalizedText>[],
    this.districts = const <RegionDistrict>[],
    this.references = const <String>[],
    this.places = const <FeaturedItem>[],
    this.crafts = const <FeaturedItem>[],
    this.artisans = const <FeaturedItem>[],
    this.stories = const <FeaturedItem>[],
  });

  final Region region;
  final VerificationStatus status;

  /// One line that says what the region is.
  final LocalizedText? tagline;
  final LocalizedText? intro;

  /// Which districts the page counts, and why: Gujarat has no official
  /// regions, so the grouping is customary.
  final LocalizedText? grouping;
  final List<LocalizedText> land;
  final List<LocalizedText> rivers;

  /// Wildlife and protected areas.
  final List<LocalizedText> nature;
  final List<RegionStep> history;

  /// Language and dialects.
  final List<LocalizedText> speech;
  final List<LocalizedText> facts;
  final List<RegionDistrict> districts;
  final List<String> references;
  final List<FeaturedItem> places;
  final List<FeaturedItem> crafts;
  final List<FeaturedItem> artisans;
  final List<FeaturedItem> stories;

  int? get areaKm2 => _sum((RegionDistrict d) => d.areaKm2);
  int? get people2011 => _sum((RegionDistrict d) => d.people2011);

  /// The total, only when every district gives the number.
  int? _sum(int? Function(RegionDistrict) of) {
    if (districts.isEmpty) return null;
    int total = 0;
    for (final RegionDistrict d in districts) {
      final int? n = of(d);
      if (n == null) return null;
      total += n;
    }
    return total;
  }

  /// The same region with [places] in place of its own list; every other
  /// field is kept.
  RegionInfo withPlaces(List<FeaturedItem> places) => RegionInfo(
    region: region,
    status: status,
    tagline: tagline,
    intro: intro,
    grouping: grouping,
    land: land,
    rivers: rivers,
    nature: nature,
    history: history,
    speech: speech,
    facts: facts,
    districts: districts,
    references: references,
    places: places,
    crafts: crafts,
    artisans: artisans,
    stories: stories,
  );

  bool get hasProfile =>
      tagline != null ||
      intro != null ||
      land.isNotEmpty ||
      history.isNotEmpty ||
      speech.isNotEmpty ||
      facts.isNotEmpty ||
      districts.isNotEmpty;

  bool get hasContent =>
      hasProfile ||
      places.isNotEmpty ||
      crafts.isNotEmpty ||
      artisans.isNotEmpty ||
      stories.isNotEmpty;
}
