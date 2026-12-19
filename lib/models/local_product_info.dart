import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';

/// What a local product is. Names match `lpKind` in the database
/// (tools/admin/src/schema.js), as do the other enums here.
enum LpKind {
  /// Woven cloth: patola, shawls, mashru, sujani.
  weave,

  /// Needlework: Kutch embroidery, suf, zari.
  embroidery,

  /// Dyed or printed cloth: bandhani, ajrakh, block prints, rogan.
  print,

  /// Painting: pithora, warli, mata ni pachedi.
  painting,

  /// Wood: Sankheda furniture, lacquer work, printing blocks, sadeli.
  wood,

  /// Stone and gems: agate, marble, diamonds.
  stone,

  /// Metal: copper bells, brass parts.
  metal,

  /// Clay: pottery, terracotta.
  clay,

  /// Beadwork.
  beads,

  /// Leather.
  leather,

  /// Paper: kites.
  paper,

  /// Grown on a farm: mango, wheat, dates, chikoo, cotton.
  farm,

  /// Spices and seeds: cumin, fennel, isabgol.
  spice,

  /// Taken from nature: salt.
  natural,

  /// Made in a factory town: clocks, tiles.
  industry,
}

/// The picture drawn for a product when there is no photo.
enum LpMotif {
  ikat,
  bandhani,
  ajrakh,
  mirror,
  shawl,
  block,
  lacquer,
  agate,
  diamond,
  marble,
  mango,
  wheat,
  dates,
  chikoo,
  seeds,
  cotton,
  pot,
  horse,
  bell,
  kite,
  beads,
  mojari,
  clock,
  salt,
  brass,
}

/// The local-product details of a culture item with
/// `category: localProducts`.
class LocalProductInfo {
  const LocalProductInfo({
    this.kind,
    this.giNo,
    this.giYear,
    this.giHolder,
    this.town,
    this.district,
    this.region,
    this.makers,
    this.since,
    this.materials = const <LocalizedText>[],
    this.steps = const <LocalizedText>[],
    this.spot = const <LocalizedText>[],
    this.uses = const <LocalizedText>[],
    this.months = const <int>[],
    this.facts = const <LocalizedText>[],
    this.buy = const <LocalizedText>[],
    this.links = const <FeaturedItem>[],
    this.motif,
  });

  final LpKind? kind;

  /// Its Geographical Indication application number, when registered.
  final int? giNo;

  /// The year its GI certificate was issued.
  final int? giYear;

  /// Who holds the GI: an association, a cooperative or a body.
  final LocalizedText? giHolder;

  /// Where it is made or grown: a town, villages or a belt.
  final LocalizedText? town;
  final LocalizedText? district;
  final Region? region;

  /// Who makes it: a community, families or farmers.
  final LocalizedText? makers;

  /// How old the tradition is, in words, as the sources give it.
  final LocalizedText? since;

  final List<LocalizedText> materials;

  /// How it is made, in order.
  final List<LocalizedText> steps;

  /// How to tell the real thing.
  final List<LocalizedText> spot;

  /// What it is used or worn for.
  final List<LocalizedText> uses;

  /// For farm produce: the months it is in season (1 to 12).
  final List<int> months;

  /// Short "did you know" facts.
  final List<LocalizedText> facts;

  /// Where to buy it or see it made.
  final List<LocalizedText> buy;

  /// Crafts, places, foods and festivals that belong with it.
  final List<FeaturedItem> links;

  final LpMotif? motif;

  bool get isGi => giNo != null;
}
