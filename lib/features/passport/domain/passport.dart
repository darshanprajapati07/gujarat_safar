import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/visited_place.dart';
import '../../heritage/domain/heritage.dart';

/// One postmark: a place the user stamped, on the spot or from memory.
class Stamp {
  const Stamp({
    required this.id,
    required this.title,
    required this.earnedOn,
    this.region,
    this.checkedIn = false,
  });

  final String id;
  final LocalizedText title;
  final DateTime earnedOn;
  final Region? region;

  /// Stamped on the spot (gold); otherwise remembered (outline).
  final bool checkedIn;
}

/// A published place or heritage site that can be stamped.
class PassportPlace {
  const PassportPlace({
    required this.id,
    required this.title,
    this.region,
    this.lat,
    this.lng,
    this.image,
  });

  final String id;
  final LocalizedText title;
  final Region? region;
  final double? lat;
  final double? lng;
  final String? image;

  bool get hasPoint => lat != null && lng != null;
}

/// The kinds of set a passport can complete. Every set is made from the
/// app's own published pages: UNESCO status, the kind of site, or the stops
/// of a ready-made yatra.
enum CollectionKind {
  unesco,
  stepwells,
  forts,
  temples,
  wildlife,
  beaches,
  route,
}

class PassportCollection {
  const PassportCollection({
    required this.kind,
    required this.id,
    required this.members,
    this.title,
    this.region,
  });

  final CollectionKind kind;
  final String id;

  /// A yatra's own name; the other kinds are named by the app.
  final LocalizedText? title;
  final Region? region;
  final List<PassportPlace> members;
}

/// How far a collection is done.
class CollectionProgress {
  const CollectionProgress(this.collection, this.stamped);

  final PassportCollection collection;

  /// Ids of members already stamped.
  final Set<String> stamped;

  int get done => stamped.length;
  int get total => collection.members.length;
  int get left => total - done;
  bool get complete => total > 0 && done >= total;
}

/// A region's visa: stamped on the first visit, with how many of its
/// published places have a stamp.
class RegionVisa {
  const RegionVisa({
    required this.region,
    required this.total,
    required this.stamped,
    required this.checkedIn,
    this.firstVisit,
  });

  final Region region;
  final int total;
  final int stamped;
  final int checkedIn;
  final DateTime? firstVisit;

  bool get entered => firstVisit != null;
  bool get complete => total > 0 && stamped >= total;
}

/// A suggested next stamp and the collection it helps finish.
class NextStamp {
  const NextStamp(this.place, this.progress);

  final PassportPlace place;
  final CollectionProgress progress;
}

class Passport {
  Passport._({
    required this.visits,
    required this.regions,
    required this.collections,
    required this.visas,
    required this.next,
  });

  /// [places] are all published places and heritage sites; [collections]
  /// the sets to complete. Visits to pages that are no longer published
  /// still keep their stamp.
  factory Passport.from(
    List<VisitedPlace> visited, {
    Map<String, Region> regionOf = const <String, Region>{},
    List<PassportPlace> places = const <PassportPlace>[],
    List<PassportCollection> collections = const <PassportCollection>[],
    int nextCount = 5,
  }) {
    final Map<String, PassportPlace> byId = <String, PassportPlace>{
      for (final PassportPlace p in places) p.id: p,
    };
    final List<Stamp> visits = <Stamp>[
      for (final VisitedPlace v in visited)
        Stamp(
          id: v.id,
          title: v.title,
          earnedOn: v.visitedOn,
          region: v.region ?? regionOf[v.id] ?? byId[v.id]?.region,
          checkedIn: v.checkedIn,
        ),
    ]..sort((Stamp a, Stamp b) => a.earnedOn.compareTo(b.earnedOn));
    final Map<Region, DateTime> regions = <Region, DateTime>{};
    for (final Stamp s in visits) {
      final Region? r = s.region;
      if (r != null) regions.putIfAbsent(r, () => s.earnedOn);
    }
    final Set<String> ids = <String>{for (final Stamp s in visits) s.id};
    final Set<String> gold = <String>{
      for (final Stamp s in visits)
        if (s.checkedIn) s.id,
    };

    final List<CollectionProgress> progress = <CollectionProgress>[
      for (final PassportCollection c in collections)
        if (c.members.length >= 2)
          CollectionProgress(c, <String>{
            for (final PassportPlace m in c.members)
              if (ids.contains(m.id)) m.id,
          }),
    ];

    final List<RegionVisa> visas = <RegionVisa>[
      for (final Region r in Region.values)
        () {
          final List<PassportPlace> inR = <PassportPlace>[
            for (final PassportPlace p in places)
              if (p.region == r) p,
          ];
          return RegionVisa(
            region: r,
            total: inR.length,
            stamped: inR.where((PassportPlace p) => ids.contains(p.id)).length,
            checkedIn: inR
                .where((PassportPlace p) => gold.contains(p.id))
                .length,
            firstVisit: regions[r],
          );
        }(),
    ];

    return Passport._(
      visits: visits,
      regions: regions,
      collections: progress,
      visas: visas,
      next: _nextStamps(visits, byId, progress, nextCount),
    );
  }

  /// All stamps, oldest first.
  final List<Stamp> visits;

  /// The day each region's visa was stamped (its first visit).
  final Map<Region, DateTime> regions;

  final List<CollectionProgress> collections;
  final List<RegionVisa> visas;

  /// Places that would move the user closest to finishing a collection.
  final List<NextStamp> next;

  int get stampCount => visits.length;
  int get checkedInCount => visits.where((Stamp s) => s.checkedIn).length;
  bool get isEmpty => visits.isEmpty;

  List<CollectionProgress> get completed =>
      collections.where((CollectionProgress c) => c.complete).toList();

  List<Stamp> visitsIn(Region r) =>
      visits.where((Stamp s) => s.region == r).toList();

  List<Stamp> get visitsWithoutRegion =>
      visits.where((Stamp s) => s.region == null).toList();
}

/// The collections closest to done come first; within one, the places
/// nearest the latest stamp that has a map point. Each place is suggested
/// once.
List<NextStamp> _nextStamps(
  List<Stamp> visits,
  Map<String, PassportPlace> byId,
  List<CollectionProgress> progress,
  int count,
) {
  PassportPlace? anchor;
  for (final Stamp s in visits.reversed) {
    final PassportPlace? p = byId[s.id];
    if (p != null && p.hasPoint) {
      anchor = p;
      break;
    }
  }
  double away(PassportPlace p) {
    if (anchor == null || !p.hasPoint) return double.infinity;
    return kmBetween(anchor.lat!, anchor.lng!, p.lat!, p.lng!);
  }

  final List<CollectionProgress> open =
      progress.where((CollectionProgress c) => !c.complete).toList()
        ..sort((CollectionProgress a, CollectionProgress b) {
          // Started sets first, then the fewest places left.
          final int started = (b.done > 0 ? 1 : 0) - (a.done > 0 ? 1 : 0);
          if (started != 0) return started;
          return a.left.compareTo(b.left);
        });
  final Set<String> taken = <String>{};
  final List<NextStamp> out = <NextStamp>[];
  for (final CollectionProgress c in open) {
    final List<PassportPlace> left =
        c.collection.members
            .where((PassportPlace m) => !c.stamped.contains(m.id))
            .toList()
          ..sort(
            (PassportPlace a, PassportPlace b) => away(a).compareTo(away(b)),
          );
    for (final PassportPlace m in left) {
      if (out.length >= count) return out;
      if (taken.add(m.id)) out.add(NextStamp(m, c));
      // One or two per set keeps the list varied.
      if (out.where((NextStamp n) => n.progress == c).length >= 2) break;
    }
  }
  return out;
}
