import 'localized_text.dart';
import 'region.dart';

/// Kinds of dance. Names match `danceType` in the database
/// (tools/admin/src/schema.js), as do the other enums here.
enum DanceType { garba, raas, adivasi, work, devotional, theatre, other }

enum DanceFormation { circle, rows, pairs, seated, free }

enum DancedBy { women, men, everyone }

/// What the dancers do or hold with their hands.
enum DanceHands {
  claps,
  sticks,
  cymbals,
  poles,
  swords,
  pots,
  scarves,
  props,
  empty,
}

enum DancePace { slow, medium, fast, rising }

/// What makes a culture item a dance. Everything is optional and shown only
/// when the team has filled it in from a source: never guess a value.
class DanceInfo {
  const DanceInfo({
    this.type,
    this.formation,
    this.dancedBy,
    this.hands,
    this.pace,
    this.region,
    this.community,
    this.whenDanced,
    this.taalName,
    this.beats,
    this.clapBeats = const <int>[],
    this.tempo,
    this.steps = const <LocalizedText>[],
    this.womenWear,
    this.menWear,
    this.instruments = const <LocalizedText>[],
  });

  final DanceType? type;
  final DanceFormation? formation;
  final DancedBy? dancedBy;
  final DanceHands? hands;
  final DancePace? pace;

  /// Where it comes from; null when it belongs to all of Gujarat.
  final Region? region;
  final LocalizedText? community;
  final LocalizedText? whenDanced;

  final LocalizedText? taalName;

  /// Beats (matra) in one round of the taal, [minBeats] to [maxBeats].
  final int? beats;

  /// Which beats carry a clap or a strike, counted from 1.
  final List<int> clapBeats;

  /// Beats per minute.
  final int? tempo;

  final List<LocalizedText> steps;
  final LocalizedText? womenWear;
  final LocalizedText? menWear;
  final List<LocalizedText> instruments;

  static const int minBeats = 2;
  static const int maxBeats = 16;
}
