import 'localized_text.dart';
import 'region.dart';

/// Where a dish sits in a Gujarati meal. Names match `foodType` in the
/// database (tools/admin/src/schema.js), as do the other enums here.
enum FoodType { farsan, bread, shaak, dalRice, mithai, side }

enum FoodTaste { sweet, hot, sour, salty }

enum FoodMethod {
  steamed,
  fried,
  roasted,
  baked,
  simmered,
  clayPot,
  sunned,
  raw,
}

enum FoodSeason { winter, summer, monsoon }

enum FoodDiet { veg, nonVeg }

/// The shape the app draws for a dish that has no photo.
enum FoodLook {
  flatbread,
  thinBread,
  puffBread,
  crisp,
  cubes,
  rolls,
  pinwheels,
  slab,
  dumplings,
  sticks,
  strands,
  crumble,
  bun,
  parcel,
  curry,
  mash,
  grains,
  fudge,
  laddu,
  disc,
  coil,
  pudding,
  leafWrap,
  jar,
  glass,
  matlu,
}

enum FoodColour { yellow, golden, brown, dark, green, red, white, orange, pink }

/// How an ingredient is measured.
enum FoodUnit {
  cup,
  tbsp,
  tsp,
  g,
  kg,
  ml,
  l,
  piece,
  pinch,
  clove,
  inch,
  handful,
  sprig,
  leaf,
}

/// One ingredient. Without [qty] it goes in to taste, or the source gives
/// no measure.
class Ingredient {
  const Ingredient(this.name, {this.qty, this.qtyTo, this.unit, this.part});

  final LocalizedText name;
  final double? qty;

  /// The upper end of a range, e.g. 2 to 3 chillies.
  final double? qtyTo;

  /// Null with a [qty] means plain pieces.
  final FoodUnit? unit;

  /// Which part of the recipe it is for, e.g. the tempering. Null belongs
  /// with the ingredient before it.
  final LocalizedText? part;
}

/// What makes a culture item a dish. Everything is optional and shown only
/// when the team has filled it in from a source: never guess a value.
class FoodInfo {
  const FoodInfo({
    this.type,
    this.look,
    this.colour,
    this.tastes = const <FoodTaste>[],
    this.method,
    this.region,
    this.season,
    this.diet,
    this.otherNames,
    this.whenEaten,
    this.servedWith = const <LocalizedText>[],
    this.ingredients = const <Ingredient>[],
    this.serves,
    this.makes,
    this.prepMinutes,
    this.cookMinutes,
    this.waitNote,
    this.cookSteps = const <LocalizedText>[],
    this.cookTips = const <LocalizedText>[],
    this.recipeFrom,
  });

  final FoodType? type;
  final FoodLook? look;
  final FoodColour? colour;
  final List<FoodTaste> tastes;
  final FoodMethod? method;

  /// Where it comes from; null when it belongs to all of Gujarat.
  final Region? region;

  /// When it is made; null when it is made all year or no source says.
  final FoodSeason? season;
  final FoodDiet? diet;

  final LocalizedText? otherNames;
  final LocalizedText? whenEaten;
  final List<LocalizedText> servedWith;

  final List<Ingredient> ingredients;

  /// How many people the amounts are for, or what they make ("12 pieces").
  final int? serves;
  final LocalizedText? makes;

  final int? prepMinutes;
  final int? cookMinutes;

  /// Soaking, resting or fermenting, which the minutes leave out.
  final LocalizedText? waitNote;
  final List<LocalizedText> cookSteps;
  final List<LocalizedText> cookTips;

  /// Whose measures these are: "Name - https://...".
  final String? recipeFrom;

  bool get measured => ingredients.any((Ingredient i) => i.qty != null);

  /// Everything needed to cook it: amounts and steps.
  bool get fullRecipe => measured && cookSteps.isNotEmpty;

  /// Minutes at the stove and the board together, when both are known.
  int? get totalMinutes => prepMinutes == null || cookMinutes == null
      ? null
      : prepMinutes! + cookMinutes!;
}
