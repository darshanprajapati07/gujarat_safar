import 'localized_text.dart';
import 'region.dart';

/// Where a dish sits in a Gujarati meal. Names match `foodType` in the
/// database (tools/admin/src/schema.js), as do the other enums here.
enum FoodType { farsan, bread, shaak, dalRice, mithai, side }

enum FoodTaste { sweet, hot, sour, salty }

enum FoodMethod { steamed, fried, roasted, baked, simmered, clayPot, sunned, raw }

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
    this.ingredients = const <LocalizedText>[],
    this.cookSteps = const <LocalizedText>[],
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

  /// Main ingredients, without amounts: those differ from home to home.
  final List<LocalizedText> ingredients;
  final List<LocalizedText> cookSteps;
}
