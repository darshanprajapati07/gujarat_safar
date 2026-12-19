import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';

/// What a heritage entry is. Names match `herKind` in the database
/// (tools/admin/src/schema.js), as do the other enums here.
enum HerKind {
  /// An excavated ancient city or settlement (Lothal, Dholavira).
  archaeological,

  /// A step well, vav (Rani ki Vav, Adalaj).
  stepwell,

  /// A fort, its walls and gates (Uparkot, Bhadra).
  fort,

  /// A royal palace (Laxmi Vilas, Aina Mahal).
  palace,

  /// A Hindu temple (Modhera, Somnath).
  temple,

  /// A Jain temple or a hill of temples (Palitana, Taranga).
  jainTemple,

  /// A mosque (Jama Masjid, Sidi Saiyyed).
  mosque,

  /// A tomb, rauza or maqbara (Sarkhej Roza, Mahabat Maqbara).
  tomb,

  /// Rock-cut caves (Uparkot, Talaja).
  caves,

  /// A built lake or tank (Sahastralinga, Kankaria).
  lake,

  /// A museum (Calico, Baroda Museum).
  museum,

  /// A memorial or an ashram (Sabarmati Ashram, Kirti Mandir).
  memorial,

  /// A walled old city or a heritage town (Ahmedabad, Vadnagar).
  oldCity,

  /// A rock inscription (Ashoka's edicts at Junagadh).
  inscription,

  /// Anything else: a bridge, a gateway, a fire temple.
  other,
}

/// The age it was built in, oldest first.
enum HerEra {
  /// The Harappan (Indus Valley) civilisation.
  harappan,

  /// From the Mauryas to the Maitrakas of Vallabhi, before the 10th
  /// century.
  ancient,

  /// The Chaulukya (Solanki) and Vaghela kings, 10th to 13th century.
  solanki,

  /// The Gujarat Sultanate and its forerunners, 14th to 16th century.
  sultanate,

  /// Mughal Gujarat, 16th to 18th century.
  mughal,

  /// The Marathas and the Gaekwads, 18th century on.
  maratha,

  /// Princely states and British rule, 19th century to 1947.
  princely,

  /// After independence.
  modern,
}

/// How it is protected or honoured.
enum HerStatus {
  /// On UNESCO's World Heritage List.
  unesco,

  /// On UNESCO's tentative list for India.
  unescoTentative,

  /// A monument of national importance (Archaeological Survey of India).
  national,

  /// Protected by the State of Gujarat.
  state,
}

/// The picture drawn for it when there is no photo.
enum HerMotif {
  stepwell,
  fort,
  shikhara,
  dome,
  minaret,
  palace,
  caves,
  ruins,
  gate,
  jali,
  ashram,
  lake,
}

/// The heritage details of a culture item with `category: heritage`.
class HeritageInfo {
  const HeritageInfo({
    this.kind,
    this.era,
    this.status,
    this.statusYear,
    this.built,
    this.builtYear,
    this.builtBy,
    this.style,
    this.material,
    this.city,
    this.region,
    this.lat,
    this.lng,
    this.features = const <LocalizedText>[],
    this.facts = const <LocalizedText>[],
    this.stories = const <LocalizedText>[],
    this.tips = const <LocalizedText>[],
    this.links = const <FeaturedItem>[],
    this.motif,
  });

  final HerKind? kind;
  final HerEra? era;
  final HerStatus? status;

  /// The year it was inscribed or listed.
  final int? statusYear;

  /// When it was built, in words: "1063", "15th century", "c. 2650 BCE".
  final LocalizedText? built;

  /// The year it was built or begun (CE), for sorting and the "how old"
  /// count. Not set for BCE sites or for guesses.
  final int? builtYear;

  /// Who built it: a ruler, a dynasty, a merchant or a queen.
  final LocalizedText? builtBy;

  /// Its style of building, e.g. "Maru-Gurjara".
  final LocalizedText? style;

  /// What it is built of.
  final LocalizedText? material;

  /// The town or city it is in.
  final LocalizedText? city;

  final Region? region;

  /// Where it is, in degrees, for the map and for directions.
  final double? lat;
  final double? lng;

  /// What to see there.
  final List<LocalizedText> features;

  /// Short "did you know" facts.
  final List<LocalizedText> facts;

  /// Legends and stories, told as stories, with who tells them.
  final List<LocalizedText> stories;

  /// For visitors: what to know before going.
  final List<LocalizedText> tips;

  /// Places, crafts, festivals and writings that belong with it.
  final List<FeaturedItem> links;

  final HerMotif? motif;

  bool get hasPoint => lat != null && lng != null;
}
