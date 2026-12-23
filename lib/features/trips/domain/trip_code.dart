import 'dart:convert';
import 'dart:io' show gzip;

import '../../../models/localized_text.dart';
import '../../../models/trip.dart';

/// A trip packed into the text of a QR code, so family can copy a plan
/// phone to phone with no server. Only the plan travels: name, start date
/// and the stops of each day. Notes, ticks, packing, money and bookings
/// stay on the phone that made it.
class TripCode {
  const TripCode._();

  static const String prefix = 'GSTRIP1:';

  /// A QR code holds about 2,900 characters at low error correction; stay
  /// well under so it scans easily on any phone.
  static const int maxLength = 1800;

  /// The code for [trip], or null when the trip is too big for one QR code.
  static String? encode(Trip trip) {
    final Map<String, Object?> json = <String, Object?>{
      't': trip.title,
      if (trip.startDate != null)
        's':
            '${trip.startDate!.year.toString().padLeft(4, '0')}-'
            '${trip.startDate!.month.toString().padLeft(2, '0')}-'
            '${trip.startDate!.day.toString().padLeft(2, '0')}',
      'd': <Object?>[
        for (final List<TripStop> day in trip.days)
          <Object?>[
            for (final TripStop s in day)
              <Object?>[
                // The kind, and whether it is a place, in one number.
                s.kind.index * 2 + (s.isPlace ? 1 : 0),
                s.id,
                s.title.gu,
                if (s.title.en != null && s.title.en != s.title.gu) s.title.en,
              ],
          ],
      ],
    };
    final String code =
        prefix + base64Url.encode(gzip.encode(utf8.encode(jsonEncode(json))));
    return code.length <= maxLength ? code : null;
  }

  /// The plan in [code], or null when it isn't a Gujarat Safar trip code.
  static ({String title, DateTime? start, List<List<TripStop>> days})? decode(
    String code,
  ) {
    final String c = code.trim();
    if (!c.startsWith(prefix) || c.length > 4000) return null;
    try {
      final Object? json = jsonDecode(
        utf8.decode(gzip.decode(base64Url.decode(c.substring(prefix.length)))),
      );
      if (json is! Map) return null;
      final Object? t = json['t'];
      final Object? d = json['d'];
      if (t is! String || d is! List) return null;
      final String title = t.trim().isEmpty
          ? ''
          : t.trim().substring(0, t.trim().length.clamp(0, 80));
      DateTime? start;
      final Object? s = json['s'];
      if (s is String) {
        final RegExpMatch? m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$')
            .firstMatch(s);
        if (m != null) {
          final DateTime v = DateTime(
            int.parse(m[1]!),
            int.parse(m[2]!),
            int.parse(m[3]!),
          );
          if (v.month == int.parse(m[2]!)) start = v;
        }
      }
      int count = 0;
      final List<List<TripStop>> days = <List<TripStop>>[];
      for (final Object? day in d.take(Trip.maxDays)) {
        final List<TripStop> stops = <TripStop>[];
        if (day is List) {
          for (final Object? x in day) {
            if (count >= Trip.maxStops) break;
            if (x is! List || x.length < 3) continue;
            final Object? k = x[0];
            final Object? id = x[1];
            final Object? gu = x[2];
            if (k is! int ||
                k < 0 ||
                k ~/ 2 >= TripStopKind.values.length ||
                id is! String ||
                id.isEmpty ||
                id.length > 200 ||
                gu is! String ||
                gu.isEmpty) {
              continue;
            }
            final Object? en = x.length > 3 ? x[3] : null;
            final TripStopKind kind = TripStopKind.values[k ~/ 2];
            stops.add(
              TripStop(
                kind: kind,
                id: id,
                title: LocalizedText(
                  gu: gu.length > 120 ? gu.substring(0, 120) : gu,
                  en: en is String && en.isNotEmpty
                      ? (en.length > 120 ? en.substring(0, 120) : en)
                      : null,
                ),
                isPlace: k.isOdd,
              ),
            );
            count++;
          }
        }
        days.add(stops);
      }
      if (days.isEmpty) return null;
      return (title: title, start: start, days: days);
    } catch (_) {
      return null;
    }
  }
}
