import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';

/// What a festival entry is. Names match `festKind` in the database
/// (tools/admin/src/schema.js), as do the other enums here.
enum FestKind {
  /// A festival kept in homes and temples (Diwali, Holi, Janmashtami).
  parv,

  /// A vow kept by fasting or worship over set days (Gauri Vrat, Divaso).
  vrat,

  /// A fair at a temple or a sacred spot (Tarnetar, Vautha).
  mela,

  /// A festival the state or a city organises (Rann Utsav, Kite Festival).
  utsav,
}

/// Which calendar fixes the date.
enum FestCalendar {
  /// The Gujarati lunar calendar (Vikram Samvat, months end on amas).
  lunar,

  /// The sun's path: Uttarayan is on Makar Sankranti, near 14 January.
  solar,

  /// A fixed date such as 1 May or 25 December, or dates set each year
  /// by the organisers.
  gregorian,

  /// The Islamic (Hijri) calendar, which moves about 11 days a year.
  hijri,

  /// The Parsi (Shahenshahi) calendar.
  parsi,
}

/// The twelve months of the Gujarati year, which starts the day after
/// Diwali. Each has a sud (bright) and a vad (dark) half.
enum GujMonth {
  kartak,
  magshar,
  posh,
  maha,
  fagan,
  chaitra,
  vaishakh,
  jeth,
  ashadh,
  shravan,
  bhadarvo,
  aso;

  /// The six seasons, two months each, as the Gujarati year counts them:
  /// Aso and Kartak are Sharad, so a season can cross the new year.
  Ritu get ritu => switch (this) {
    chaitra || vaishakh => Ritu.vasant,
    jeth || ashadh => Ritu.grishma,
    shravan || bhadarvo => Ritu.varsha,
    aso || kartak => Ritu.sharad,
    magshar || posh => Ritu.hemant,
    maha || fagan => Ritu.shishir,
  };

  /// The Gregorian months it usually overlaps, as a rough guide: lunar
  /// months move by up to a month from year to year.
  (int, int) get roughly => (((index + 9) % 12) + 1, ((index + 10) % 12) + 1);
}

/// Seasons in the order the Gujarati year meets them, starting with
/// Vasant (spring) in Fagan and Chaitra.
enum Ritu { vasant, grishma, varsha, sharad, hemant, shishir }

/// sud: the bright half, new moon to full moon; vad: the dark half.
enum Paksha { sud, vad }

enum Faith { hindu, jain, muslim, parsi, christian, sikh }

/// The little picture drawn for a festival, on its card and its page.
enum FestMotif {
  kite,
  diya,
  garba,
  colours,
  chariot,
  rakhi,
  moon,
  fair,
  lotus,
  crescent,
  flame,
  star,
  matki,
  drum,
  sun,
  toran,
}

/// What makes a culture item a festival. Everything is optional: an
/// empty field is better than a guessed one.
class FestivalInfo {
  const FestivalInfo({
    this.kind,
    this.calendar,
    this.month,
    this.paksha,
    this.tithi,
    this.days,
    this.gregMonths = const <int>[],
    this.whenNote,
    this.faiths = const <Faith>[],
    this.people,
    this.regions = const <Region>[],
    this.allGujarat = false,
    this.places = const <LocalizedText>[],
    this.rituals = const <LocalizedText>[],
    this.foods = const <LocalizedText>[],
    this.links = const <FeaturedItem>[],
    this.greeting,
    this.words = const <LocalizedText>[],
    this.tips = const <LocalizedText>[],
    this.motif,
  });

  final FestKind? kind;
  final FestCalendar? calendar;

  /// For lunar festivals: the month, half and day it starts on.
  final GujMonth? month;
  final Paksha? paksha;

  /// 1-15. 15 in sud is the full moon (punam), 15 in vad the new moon
  /// (amas).
  final int? tithi;

  /// How many days it lasts (1 when unknown).
  final int? days;

  /// The Gregorian months it usually falls in, 1-12.
  final List<int> gregMonths;

  /// How the date is set when a tithi does not say it, e.g. "a fortnight
  /// after Holi".
  final LocalizedText? whenNote;

  final List<Faith> faiths;

  /// Who keeps it, e.g. "Rathwa Adivasis", "Sindhi families".
  final LocalizedText? people;

  /// Where it is kept; [allGujarat] when it is kept everywhere.
  final List<Region> regions;
  final bool allGujarat;

  /// Where it is biggest, each with a short note.
  final List<LocalizedText> places;

  /// How it is kept, in order.
  final List<LocalizedText> rituals;

  /// What is cooked or eaten.
  final List<LocalizedText> foods;

  /// Dishes, dances, places and writings that belong with it.
  final List<FeaturedItem> links;

  /// How people greet each other, e.g. "સાલ મુબારક".
  final LocalizedText? greeting;

  /// Festival words, as "word — meaning".
  final List<LocalizedText> words;

  /// For visitors: what to know before going.
  final List<LocalizedText> tips;

  final FestMotif? motif;

  /// The season it falls in, when the month is known.
  Ritu? get ritu => month?.ritu;

  bool get hasDate =>
      month != null || gregMonths.isNotEmpty || whenNote != null;
}
