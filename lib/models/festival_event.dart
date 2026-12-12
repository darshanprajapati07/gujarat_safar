import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';
import 'verification_status.dart';

enum EventType { festival, fair, utsav }

/// One dated occurrence of a festival or fair. Lunar festivals move every
/// year, so each year is its own event, with its dates taken from an
/// official source (listed in [references]). Never guess a date.
class FestivalEvent {
  const FestivalEvent({
    required this.id,
    required this.title,
    required this.startDate,
    this.endDate,
    this.status = VerificationStatus.unverified,
    this.type,
    this.region,
    this.location,
    this.about,
    this.imageUrl,
    this.thumbUrl,
    this.imageDescription,
    this.mapQuery,
    this.featured = false,
    this.culture = const <FeaturedItem>[],
    this.references = const <String>[],
  });

  final String id;
  final LocalizedText title;

  /// Calendar days (no time of day), in local time.
  final DateTime startDate;
  final DateTime? endDate;

  final VerificationStatus status;
  final EventType? type;
  final Region? region;
  final LocalizedText? location;
  final LocalizedText? about;
  final String? imageUrl;
  final String? thumbUrl;
  final LocalizedText? imageDescription;
  final String? mapQuery;
  final bool featured;
  final List<FeaturedItem> culture;
  final List<String> references;

  /// The last day of the event (the start day for one-day events).
  DateTime get lastDay => endDate ?? startDate;

  int get dayCount => lastDay.difference(startDate).inDays + 1;

  static DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);

  bool isOngoing(DateTime now) {
    final DateTime d = day(now);
    return !d.isBefore(startDate) && !d.isAfter(lastDay);
  }

  bool isPast(DateTime now) => day(now).isAfter(lastDay);

  /// Days from [now] until it starts (0 = today; negative once started).
  int daysUntilStart(DateTime now) =>
      startDate.difference(day(now)).inDays;

  int daysUntilEnd(DateTime now) => lastDay.difference(day(now)).inDays;

  /// Parses "YYYY-MM-DD" into a local calendar day; null if invalid.
  static DateTime? parseDate(Object? v) {
    if (v is! String) return null;
    final RegExpMatch? m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(v);
    if (m == null) return null;
    final int y = int.parse(m[1]!);
    final int mo = int.parse(m[2]!);
    final int d = int.parse(m[3]!);
    final DateTime date = DateTime(y, mo, d);
    return (date.month == mo && date.day == d) ? date : null;
  }
}
