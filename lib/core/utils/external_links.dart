import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// A Maps search: opens the Maps app when installed, else the browser.
Uri mapsSearchUri(String query) =>
    Uri.https('www.google.com', '/maps/search/', <String, String>{
      'api': '1',
      'query': query,
    });

/// A pre-filled all-day event in Google Calendar. [lastDay] is inclusive.
Uri calendarEventUri({
  required String title,
  required DateTime firstDay,
  required DateTime lastDay,
  String? location,
  String? details,
}) {
  String d(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}'
      '${t.month.toString().padLeft(2, '0')}'
      '${t.day.toString().padLeft(2, '0')}';
  final DateTime endExclusive =
      DateTime(lastDay.year, lastDay.month, lastDay.day + 1);
  return Uri.https('calendar.google.com', '/calendar/render', <String, String>{
    'action': 'TEMPLATE',
    'text': title,
    'dates': '${d(firstDay)}/${d(endExclusive)}',
    if (location != null && location.isNotEmpty) 'location': location,
    if (details != null && details.isNotEmpty) 'details': details,
  });
}

/// Opens [uri] outside the app; shows [failedMessage] if nothing can.
Future<void> openExternal(
  BuildContext context,
  Uri uri, {
  required String failedMessage,
}) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  bool ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
}
