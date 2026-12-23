import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/visited_place.dart';

/// One postmark: a place the user marked "I've been here".
class Stamp {
  const Stamp({
    required this.id,
    required this.title,
    required this.earnedOn,
    this.region,
  });

  final String id;
  final LocalizedText title;
  final DateTime earnedOn;
  final Region? region;
}

enum MilestoneKind {
  firstVisit,
  fiveVisits,
  tenVisits,
  twentyFiveVisits,
  threeRegions,
  allRegions,
}

class Milestone {
  const Milestone(this.kind, this.progress, this.goal);

  final MilestoneKind kind;
  final int progress;
  final int goal;

  bool get earned => progress >= goal;
}

/// A souvenir of real travel. Every stamp is a place the user visited and
/// marked; a region's visa is stamped on the day of the first visit there.
/// Opening pages in the app earns nothing.
class Passport {
  Passport._({required this.visits, required this.regions});

  /// [regionOf] gives the region of older visits that were marked before
  /// visits kept their region.
  factory Passport.from(
    List<VisitedPlace> visited, {
    Map<String, Region> regionOf = const <String, Region>{},
  }) {
    final List<Stamp> visits = <Stamp>[
      for (final VisitedPlace v in visited)
        Stamp(
          id: v.id,
          title: v.title,
          earnedOn: v.visitedOn,
          region: v.region ?? regionOf[v.id],
        ),
    ]..sort((Stamp a, Stamp b) => a.earnedOn.compareTo(b.earnedOn));
    final Map<Region, DateTime> regions = <Region, DateTime>{};
    for (final Stamp s in visits) {
      final Region? r = s.region;
      if (r != null) regions.putIfAbsent(r, () => s.earnedOn);
    }
    return Passport._(visits: visits, regions: regions);
  }

  /// Visits, oldest first.
  final List<Stamp> visits;

  /// Region -> the day of the first visit there.
  final Map<Region, DateTime> regions;

  int get stampCount => visits.length;
  bool get isEmpty => visits.isEmpty;

  List<Stamp> visitsIn(Region r) =>
      visits.where((Stamp s) => s.region == r).toList();

  List<Stamp> get visitsWithoutRegion =>
      visits.where((Stamp s) => s.region == null).toList();

  List<Milestone> get milestones => <Milestone>[
    Milestone(MilestoneKind.firstVisit, visits.length.clamp(0, 1), 1),
    Milestone(MilestoneKind.fiveVisits, visits.length.clamp(0, 5), 5),
    Milestone(MilestoneKind.tenVisits, visits.length.clamp(0, 10), 10),
    Milestone(MilestoneKind.twentyFiveVisits, visits.length.clamp(0, 25), 25),
    Milestone(MilestoneKind.threeRegions, regions.length.clamp(0, 3), 3),
    Milestone(MilestoneKind.allRegions, regions.length, Region.values.length),
  ];
}
