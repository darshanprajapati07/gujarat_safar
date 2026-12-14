import '../../../models/region.dart';
import '../../passport/domain/passport.dart';

/// How far the user has come: points from what they explored and visited,
/// and the level those points reach. Worked out from the passport, so it
/// needs nothing new stored and follows the account backup.
class TravellerProgress {
  const TravellerProgress({
    required this.points,
    required this.regions,
    required this.categories,
    required this.visits,
  });

  factory TravellerProgress.from(Passport p) => TravellerProgress(
    points:
        p.regions.length * regionPoints +
        p.categoriesStamped * categoryPoints +
        p.visits.length * visitPoints +
        p.traditions.length.clamp(0, pageCap) * pagePoints +
        p.artisans.length.clamp(0, pageCap) * pagePoints,
    regions: p.regions.length,
    categories: p.categoriesStamped,
    visits: p.visits.length,
  );

  static const int regionPoints = 3;
  static const int categoryPoints = 2;
  static const int visitPoints = 4;
  static const int pagePoints = 1;

  /// Pages opened count up to this many each, so visiting matters most.
  static const int pageCap = 30;

  /// Points needed for each level, from level 0.
  static const List<int> thresholds = <int>[0, 5, 15, 30, 50, 80];

  /// Visits are shown as a ring towards this many.
  static const int visitsGoal = 10;

  static int get regionsGoal => Region.values.length;
  static int get categoriesGoal => stampCategories.length;

  final int points;
  final int regions;
  final int categories;
  final int visits;

  int get level {
    int l = 0;
    for (int i = 0; i < thresholds.length; i++) {
      if (points >= thresholds[i]) l = i;
    }
    return l;
  }

  bool get isTop => level == thresholds.length - 1;

  /// Points still needed for the next level; 0 at the top.
  int get toNext => isTop ? 0 : thresholds[level + 1] - points;

  /// 0..1 through the current level.
  double get levelFraction {
    if (isTop) return 1;
    final int from = thresholds[level];
    final int to = thresholds[level + 1];
    return ((points - from) / (to - from)).clamp(0.0, 1.0);
  }
}
