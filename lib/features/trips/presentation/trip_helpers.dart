import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/external_links.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/trip.dart';
import '../application/stop_facts_provider.dart';
import '../domain/trip_checks.dart';

/// Google Maps directions from the user's location through all of a day's
/// stops in order, so Maps shows the whole route with its distance and
/// driving time. Uses the path form (`/maps/dir//A/B/C`), which the Maps app
/// on phones follows stop by stop; the `waypoints=` form is often reduced to
/// one place there. A stop with a map point goes as exact coordinates, the
/// rest by name and town. Maps takes up to 10 stops, so the first 10 are used.
Uri dayRouteUri(
  List<TripStop> stops, {
  Map<String, ({double lat, double lng})> points =
      const <String, ({double lat, double lng})>{},
}) {
  String where(TripStop s) {
    final ({double lat, double lng})? p = points[s.id];
    if (p == null || s.mapQuery?.trim().isNotEmpty == true) return s.mapsText;
    return '${p.lat.toStringAsFixed(5)},${p.lng.toStringAsFixed(5)}';
  }

  return Uri(
    scheme: 'https',
    host: 'www.google.com',
    pathSegments: <String>[
      'maps',
      'dir',
      // Empty: start from where the user is.
      '',
      for (final TripStop s in stops.take(10)) where(s),
    ],
    queryParameters: <String, String>{'travelmode': 'driving'},
  );
}

String tripStopRoute(TripStop s) => switch (s.kind) {
  TripStopKind.culture => AppRoutes.cultureItem(s.id),
  TripStopKind.artisan => AppRoutes.artisanItem(s.id),
  TripStopKind.event => AppRoutes.eventItem(s.id),
  TripStopKind.stall => AppRoutes.stallItem(s.id),
};

String tripStopKindLabel(AppLocalizations l10n, TripStop s) => switch (s.kind) {
  TripStopKind.culture when s.isPlace => l10n.journeyKindPlace,
  TripStopKind.culture => l10n.journeyKindCulture,
  TripStopKind.artisan => l10n.artisanOverline,
  TripStopKind.event => l10n.tripKindEvent,
  TripStopKind.stall => l10n.stallKind,
};

IconData tripStopIcon(TripStop s) => switch (s.kind) {
  TripStopKind.culture when s.isPlace => Icons.place_outlined,
  TripStopKind.culture => Icons.palette_outlined,
  TripStopKind.artisan => Icons.handyman_outlined,
  TripStopKind.event => Icons.celebration_outlined,
  TripStopKind.stall => Icons.storefront_outlined,
};

String _fmt(BuildContext context, String pattern, DateTime d) {
  final String l = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat(pattern, l).format(d);
  } catch (_) {
    return DateFormat(pattern).format(d);
  }
}

/// "Sat, 14 Jan".
String formatTripDay(BuildContext context, DateTime d) =>
    _fmt(context, 'EEE, d MMM', d);

/// "14 – 16 Jan 2027", or the "not set" text.
String formatTripDates(BuildContext context, Trip t) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final DateTime? a = t.startDate;
  final DateTime? b = t.lastDate;
  if (a == null || b == null) return l10n.tripNoDate;
  if (a == b) return _fmt(context, 'd MMM y', a);
  if (a.year == b.year && a.month == b.month) {
    return '${_fmt(context, 'd', a)} – ${_fmt(context, 'd MMM y', b)}';
  }
  if (a.year == b.year) {
    return '${_fmt(context, 'd MMM', a)} – ${_fmt(context, 'd MMM y', b)}';
  }
  return '${_fmt(context, 'd MMM y', a)} – ${_fmt(context, 'd MMM y', b)}';
}

/// The trip as plain text, for sharing.
String tripShareText(BuildContext context, Trip t) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final Locale locale = Localizations.localeOf(context);
  final StringBuffer b = StringBuffer()..writeln(t.title);
  if (t.startDate != null) b.writeln(formatTripDates(context, t));
  for (int i = 0; i < t.days.length; i++) {
    if (t.days[i].isEmpty) continue;
    b
      ..writeln()
      ..writeln(
        <String>[
          l10n.tripDay(i + 1),
          if (t.dateOfDay(i) != null) formatTripDay(context, t.dateOfDay(i)!),
        ].join(' · '),
      );
    for (final TripStop s in t.days[i]) {
      final String? where = s.location?.resolve(locale);
      b.writeln(
        '• ${s.title.resolve(locale)}${where == null ? '' : ' – $where'}',
      );
    }
  }
  b
    ..writeln()
    ..write(l10n.appName);
  return b.toString();
}

/// Asks for a trip name; null when cancelled. [initial] renames a trip;
/// [suggested] fills in a name for a new one.
Future<String?> askTripName(
  BuildContext context, {
  String? initial,
  String? suggested,
}) => showDialog<String>(
  context: context,
  builder: (BuildContext context) =>
      _TripNameDialog(initial: initial, suggested: suggested),
);

/// Owns its text field, so the field lives until the dialog has closed.
class _TripNameDialog extends StatefulWidget {
  const _TripNameDialog({this.initial, this.suggested});

  /// Null when making a new trip.
  final String? initial;

  /// The name offered for a new trip.
  final String? suggested;

  @override
  State<_TripNameDialog> createState() => _TripNameDialogState();
}

class _TripNameDialogState extends State<_TripNameDialog> {
  TextEditingController? _text;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _text ??= TextEditingController(
      text:
          widget.initial ??
          widget.suggested ??
          AppLocalizations.of(context).tripDefaultName,
    );
  }

  @override
  void dispose() {
    _text?.dispose();
    super.dispose();
  }

  void _submit() {
    final String v = _text!.text.trim();
    if (v.isNotEmpty) Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isNew = widget.initial == null;
    return AlertDialog(
      title: Text(isNew ? l10n.tripNew : l10n.tripRename),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.tripNameLabel),
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isNew ? l10n.tripCreate : l10n.tripRename),
        ),
      ],
    );
  }
}

/// Opens Maps with the whole day's route; shows a message if nothing can.
Future<void> openDayRoute(BuildContext context, List<TripStop> stops) {
  final Map<String, StopFacts> facts =
      ProviderScope.containerOf(
        context,
        listen: false,
      ).read(stopFactsProvider).value ??
      const <String, StopFacts>{};
  return openExternal(
    context,
    dayRouteUri(
      stops,
      points: <String, ({double lat, double lng})>{
        for (final TripStop s in stops)
          if (s.kind == TripStopKind.culture &&
              (facts[s.id]?.hasPoint ?? false))
            s.id: (lat: facts[s.id]!.lat!, lng: facts[s.id]!.lng!),
      },
    ),
    failedMessage: AppLocalizations.of(context).placeMapsFailed,
  );
}

/// Where a dated trip stands relative to [today].
enum TripPhase { undated, upcoming, ongoing, finished }

/// The phase, and the days until it starts (upcoming) or which day it is
/// (ongoing, from 0).
(TripPhase, int) tripPhase(Trip trip, DateTime today) {
  final DateTime? start = trip.startDate;
  if (start == null) return (TripPhase.undated, 0);
  // Whole calendar days, counted in UTC so clock changes don't matter.
  final int offset = DateTime.utc(
    start.year,
    start.month,
    start.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  if (offset > 0) return (TripPhase.upcoming, offset);
  final int day = -offset;
  if (day >= trip.days.length) return (TripPhase.finished, 0);
  return (TripPhase.ongoing, day);
}

/// "Starts in 12 days", "Today is day 2 of 4", "Trip completed", or null.
String? tripPhaseLabel(AppLocalizations l10n, Trip trip, DateTime today) {
  final (TripPhase phase, int n) = tripPhase(trip, today);
  return switch (phase) {
    TripPhase.undated => null,
    TripPhase.upcoming =>
      n <= 0
          ? l10n.tripStartsToday
          : (n == 1 ? l10n.tripStartsTomorrow : l10n.tripStartsIn(n)),
    TripPhase.ongoing => l10n.tripOnDay(n + 1, trip.days.length),
    TripPhase.finished => l10n.tripFinished,
  };
}
