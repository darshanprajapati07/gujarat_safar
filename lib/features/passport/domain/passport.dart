import '../../../models/culture_category.dart';
import '../../../models/journey_entry.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/visited_place.dart';

/// One stamp in the passport.
class Stamp {
  const Stamp({
    required this.id,
    required this.title,
    required this.earnedOn,
    this.category,
  });

  final String id;
  final LocalizedText title;
  final DateTime earnedOn;
  final CultureCategory? category;
}

/// Something to aim for. [progress] of [goal].
enum MilestoneKind {
  firstStamp,
  threeRegions,
  allRegions,
  fiveTraditions,
  tenTraditions,
  everyCategory,
  firstVisit,
  fiveVisits,
}

class Milestone {
  const Milestone(this.kind, this.progress, this.goal);

  final MilestoneKind kind;
  final int progress;
  final int goal;

  bool get earned => progress >= goal;
}

/// The culture categories that hold traditions to stamp (places are
/// stamped by real visits, people and products by their own pages).
const List<CultureCategory> stampCategories = <CultureCategory>[
  CultureCategory.crafts,
  CultureCategory.folkMusic,
  CultureCategory.folkDance,
  CultureCategory.food,
  CultureCategory.literature,
  CultureCategory.festivals,
  CultureCategory.heritage,
];

/// Built from what the app already keeps: the journey (pages opened) and
/// places marked "I've been here". Nothing is invented and nothing extra is
/// stored, so clearing the journey also clears these stamps.
class Passport {
  Passport._({
    required this.regions,
    required this.traditions,
    required this.visits,
    required this.artisans,
    required this.storiesAndVideos,
  });

  factory Passport.from(
    List<JourneyEntry> journey,
    List<VisitedPlace> visited,
  ) {
    final Map<Region, DateTime> regions = <Region, DateTime>{};
    final List<Stamp> traditions = <Stamp>[];
    final List<Stamp> artisans = <Stamp>[];
    int media = 0;
    for (final JourneyEntry e in journey) {
      switch (e.kind) {
        case JourneyKind.region:
          final Region? r = Region.values.asNameMap()[e.id];
          if (r != null) regions[r] = e.firstAt;
        case JourneyKind.culture:
          if (e.isPlace || e.title == null) continue;
          final CultureCategory? c = CultureCategory.values
              .asNameMap()[e.category];
          if (c != null && !stampCategories.contains(c)) continue;
          traditions.add(
            Stamp(id: e.id, title: e.title!, earnedOn: e.firstAt, category: c),
          );
        case JourneyKind.artisan:
          if (e.title == null) continue;
          artisans.add(Stamp(id: e.id, title: e.title!, earnedOn: e.firstAt));
        case JourneyKind.story:
        case JourneyKind.video:
          media++;
      }
    }
    int byDate(Stamp a, Stamp b) => a.earnedOn.compareTo(b.earnedOn);
    return Passport._(
      regions: regions,
      traditions: traditions..sort(byDate),
      visits: <Stamp>[
        for (final VisitedPlace v in visited)
          Stamp(id: v.id, title: v.title, earnedOn: v.visitedOn),
      ]..sort(byDate),
      artisans: artisans..sort(byDate),
      storiesAndVideos: media,
    );
  }

  /// Explored regions and the day each was first opened.
  final Map<Region, DateTime> regions;

  /// Crafts, music, dance, food... opened, oldest first.
  final List<Stamp> traditions;

  /// Places the user marked as visited in person.
  final List<Stamp> visits;

  final List<Stamp> artisans;
  final int storiesAndVideos;

  int get stampCount =>
      regions.length + traditions.length + visits.length + artisans.length;

  bool get isEmpty => stampCount == 0;

  /// Traditions in [c] (unknown-category ones count as crafts' neighbours
  /// under [otherTraditions]).
  List<Stamp> traditionsIn(CultureCategory c) =>
      traditions.where((Stamp s) => s.category == c).toList();

  List<Stamp> get otherTraditions =>
      traditions.where((Stamp s) => s.category == null).toList();

  int get categoriesStamped => stampCategories
      .where(
        (CultureCategory c) => traditions.any((Stamp s) => s.category == c),
      )
      .length;

  List<Milestone> get milestones => <Milestone>[
    Milestone(MilestoneKind.firstStamp, stampCount.clamp(0, 1), 1),
    Milestone(MilestoneKind.threeRegions, regions.length.clamp(0, 3), 3),
    Milestone(MilestoneKind.allRegions, regions.length, Region.values.length),
    Milestone(MilestoneKind.fiveTraditions, traditions.length.clamp(0, 5), 5),
    Milestone(MilestoneKind.tenTraditions, traditions.length.clamp(0, 10), 10),
    Milestone(
      MilestoneKind.everyCategory,
      categoriesStamped,
      stampCategories.length,
    ),
    Milestone(MilestoneKind.firstVisit, visits.length.clamp(0, 1), 1),
    Milestone(MilestoneKind.fiveVisits, visits.length.clamp(0, 5), 5),
  ];
}
