import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/external_links.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/events/domain/events_repository.dart';
import 'package:gujarat_safar/features/events/presentation/event_detail_screen.dart';
import 'package:gujarat_safar/features/events/presentation/events_screen.dart';
import 'package:gujarat_safar/features/events/presentation/home_events_section.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/festival_event.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: invented names and dates, not real events.
final DateTime _today = DateTime(2026, 12, 10);

FestivalEvent _ev(String id, DateTime start, [DateTime? end]) => FestivalEvent(
  id: id,
  title: LocalizedText(gu: 'ટેસ્ટ $id', en: 'Test $id'),
  startDate: start,
  endDate: end,
  type: EventType.fair,
);

final List<FestivalEvent> _events = <FestivalEvent>[
  _ev('past', DateTime(2026, 11, 1), DateTime(2026, 11, 3)),
  _ev('now', DateTime(2026, 12, 8), DateTime(2026, 12, 12)),
  _ev('soon', DateTime(2026, 12, 20)),
  _ev('jan', DateTime(2027, 1, 14)),
  _ev('far', DateTime(2027, 6, 1)),
];

class _Repo implements EventsRepository {
  const _Repo(this.events);
  final List<FestivalEvent> events;
  @override
  Future<List<FestivalEvent>> loadAll() async => events;
  @override
  Future<FestivalEvent?> load(String id) async =>
      events.where((FestivalEvent e) => e.id == id).firstOrNull;
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  List<FestivalEvent>? events,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        todayProvider.overrideWithValue(_today),
        eventsRepositoryProvider.overrideWithValue(_Repo(events ?? _events)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('FestivalEvent', () {
    test('parses only real YYYY-MM-DD dates', () {
      expect(FestivalEvent.parseDate('2026-12-01'), DateTime(2026, 12));
      expect(FestivalEvent.parseDate('2026-02-30'), isNull);
      expect(FestivalEvent.parseDate('01-12-2026'), isNull);
      expect(FestivalEvent.parseDate(20261201), isNull);
    });

    test('knows whether it is on, past or coming', () {
      final FestivalEvent now = _events[1];
      expect(now.isOngoing(_today), isTrue);
      expect(now.dayCount, 5);
      expect(now.daysUntilEnd(_today), 2);
      expect(_events[0].isPast(_today), isTrue);
      expect(_events[2].daysUntilStart(_today), 10);
      // Time of day doesn't matter.
      expect(now.isOngoing(DateTime(2026, 12, 12, 23, 59)), isTrue);
    });

    test('mapper rejects missing dates and drops an end before the start', () {
      expect(
        ContentMappers.event('e', <String, Object?>{
          'title': <String, Object?>{'gu': 'ટ'},
        }),
        isNull,
      );
      final FestivalEvent? e = ContentMappers.event('e', <String, Object?>{
        'title': <String, Object?>{'gu': 'ટ'},
        'startDate': '2026-12-05',
        'endDate': '2026-12-01',
        'eventType': 'fair',
        'region': 'kutch',
      });
      expect(e!.endDate, isNull);
      expect(e.type, EventType.fair);
    });
  });

  test('calendar link: all-day, end date exclusive, across months', () {
    final Uri uri = calendarEventUri(
      title: 'Test',
      firstDay: DateTime(2026, 12, 30),
      lastDay: DateTime(2026, 12, 31),
    );
    expect(uri.host, 'calendar.google.com');
    expect(uri.queryParameters['dates'], '20261230/20270101');
  });

  testWidgets('calendar: on now first, then by month; past hidden', (
    tester,
  ) async {
    await _pump(tester, const EventsScreen());
    // The summary card leads with what's on now; the list repeats it.
    expect(find.text('હાલ ચાલુ છે'), findsNWidgets(2));
    expect(find.text('ટેસ્ટ now'), findsNWidgets(2));
    expect(find.text('ટેસ્ટ soon'), findsOneWidget);
    expect(find.text('ટેસ્ટ jan'), findsOneWidget);
    expect(find.text('ટેસ્ટ past'), findsNothing);
    expect(find.text('2 દિવસમાં પૂરો'), findsNWidgets(2));
    expect(find.text('10 દિવસ પછી'), findsOneWidget);
    final double now = tester.getTopLeft(find.text('ટેસ્ટ now').last).dy;
    final double soon = tester.getTopLeft(find.text('ટેસ્ટ soon')).dy;
    final double jan = tester.getTopLeft(find.text('ટેસ્ટ jan')).dy;
    expect(now < soon && soon < jan, isTrue);
  });

  testWidgets('calendar: empty state says dates are being added', (
    tester,
  ) async {
    await _pump(tester, const EventsScreen(), events: <FestivalEvent>[]);
    expect(find.text('ઉત્સવોની તારીખો ઉમેરાઈ રહી છે'), findsOneWidget);
    expect(find.text('ઉત્સવ કે મેળો સૂચવો'), findsOneWidget);
  });

  testWidgets('Home shows only the next 60 days, and hides when none', (
    tester,
  ) async {
    await _pump(tester, const Scaffold(body: HomeEventsSection()));
    expect(find.text('આ મોસમમાં ગુજરાત'), findsOneWidget);
    expect(find.text('ટેસ્ટ jan'), findsOneWidget);
    expect(find.text('ટેસ્ટ far'), findsNothing);

    await _pump(
      tester,
      const Scaffold(body: HomeEventsSection()),
      events: <FestivalEvent>[_events.first],
    );
    expect(find.text('આ મોસમમાં ગુજરાત'), findsNothing);
  });

  testWidgets('event page: dates, countdown, calendar and Maps buttons', (
    tester,
  ) async {
    await _pump(tester, EventDetailView(event: _events[1]));
    expect(find.text('ટેસ્ટ now'), findsOneWidget);
    expect(find.text('મેળો'.toUpperCase()), findsWidgets);
    // Other events still to come this month.
    await tester.scrollUntilVisible(find.text('આ મહિનાના બીજા ઉત્સવો'), 200);
    expect(find.text('ટેસ્ટ soon'), findsOneWidget);
    expect(find.textContaining('5 દિવસ'), findsOneWidget);
    expect(find.text('કેલેન્ડરમાં ઉમેરો'), findsOneWidget);
    expect(find.text('નકશામાં ખોલો'), findsOneWidget);
  });

  testWidgets('month view: dots on event days, tap a day, change month', (
    tester,
  ) async {
    await _pump(tester, const EventsScreen());
    await tester.tap(find.text('મહિનો'));
    await tester.pumpAndSettle();
    // December: "now" (8-12) and "soon" (20) are listed for the month.
    expect(find.text('ટેસ્ટ now'), findsWidgets);
    expect(find.text('ટેસ્ટ soon'), findsOneWidget);
    expect(find.text('ટેસ્ટ jan'), findsNothing);

    // Tap the 20th: only that day's event.
    await tester.tap(find.bySemanticsLabel(RegExp('^20 ')));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ soon'), findsOneWidget);
    expect(find.text('આ દિવસે કોઈ ઉત્સવ નથી.'), findsNothing);
    // A day with nothing on.
    await tester.tap(find.bySemanticsLabel(RegExp('^2 ')));
    await tester.pumpAndSettle();
    expect(find.text('આ દિવસે કોઈ ઉત્સવ નથી.'), findsOneWidget);

    await tester.tap(find.byTooltip('આગલો મહિનો'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ jan'), findsOneWidget);
    expect(find.text('આ મહિને પાછા જાઓ'), findsOneWidget);
  });

  testWidgets('filters: by type and region, with a way back', (tester) async {
    await _pump(
      tester,
      const EventsScreen(),
      events: <FestivalEvent>[
        FestivalEvent(
          id: 'a',
          title: const LocalizedText(gu: 'ટેસ્ટ મેળો'),
          startDate: DateTime(2026, 12, 20),
          type: EventType.fair,
          region: Region.kutch,
        ),
        FestivalEvent(
          id: 'b',
          title: const LocalizedText(gu: 'ટેસ્ટ તહેવાર'),
          startDate: DateTime(2026, 12, 22),
          type: EventType.festival,
          region: Region.saurashtra,
        ),
      ],
    );
    await tester.tap(find.widgetWithText(FilterChip, 'તહેવાર'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ તહેવાર'), findsWidgets);
    // Left only in the summary card's "coming up next".
    expect(find.text('ટેસ્ટ મેળો'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'કચ્છ'));
    await tester.pumpAndSettle();
    expect(find.text('આ પસંદગી માટે કોઈ ઉત્સવ નથી.'), findsOneWidget);
    await tester.tap(find.text('પસંદગી દૂર કરો'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ મેળો'), findsNWidgets(2));
  });
}
