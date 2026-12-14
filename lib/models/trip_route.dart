import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';

/// One stop on a ready-made route: a published place, tradition or artisan.
class RouteStop {
  const RouteStop({required this.item, this.isPlace = false});

  final FeaturedItem item;

  /// A culture item in the Places category.
  final bool isPlace;
}

/// A ready-made trip route written and checked by the Gujarat Safar team,
/// built only from published items. Users copy it into My trips.
class TripRoute {
  const TripRoute({
    required this.id,
    required this.title,
    required this.region,
    required this.days,
    this.summary,
    this.bestTime,
    this.tips,
    this.imageUrl,
    this.thumbUrl,
    this.imageDescription,
    this.featured = false,
  });

  static const int maxDays = 5;

  final String id;
  final LocalizedText title;
  final Region region;

  /// Each day's stops, in order. Empty days are dropped.
  final List<List<RouteStop>> days;
  final LocalizedText? summary;
  final LocalizedText? bestTime;
  final LocalizedText? tips;
  final String? imageUrl;
  final String? thumbUrl;
  final LocalizedText? imageDescription;
  final bool featured;

  int get stopCount =>
      days.fold<int>(0, (int n, List<RouteStop> d) => n + d.length);

  /// The route's own photo, else the first stop that has one.
  String? get coverImage {
    if (imageUrl != null) return imageUrl;
    for (final List<RouteStop> d in days) {
      for (final RouteStop s in d) {
        if (s.item.imageUrl != null) return s.item.imageUrl;
      }
    }
    return null;
  }
}
