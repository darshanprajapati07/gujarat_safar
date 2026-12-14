import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/journey/application/journey_controller.dart';
import 'package:gujarat_safar/features/journey/presentation/journey_navigation.dart';
import 'package:gujarat_safar/features/journey/application/journey_recorder.dart';
import 'package:gujarat_safar/features/journey/presentation/journey_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real content.
Future<(ProviderContainer, SharedPreferences)> _container([
  Map<String, Object> initial = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final ProviderContainer c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return (c, prefs);
}

String _stored(List<JourneyEntry> entries) =>
    jsonEncode(<Object?>[for (final JourneyEntry e in entries) e.toJson()]);

Future<void> _pumpScreen(
  WidgetTester tester,
  Map<String, Object> initial,
) async {
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: JourneyScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('JourneyEntry', () {
    test('round-trips through JSON', () {
      final JourneyEntry e = JourneyEntry(
        kind: JourneyKind.culture,
        id: 'a',
        title: const LocalizedText(gu: 'TEST', en: 'TEST EN'),
        visitedAt: DateTime.fromMillisecondsSinceEpoch(1000),
      );
      final JourneyEntry? back = JourneyEntry.tryFromJson(e.toJson());
      expect(back?.kind, JourneyKind.culture);
      expect(back?.id, 'a');
      expect(back?.title?.en, 'TEST EN');
      expect(back?.visitedAt, e.visitedAt);
    });

    test('malformed data becomes null', () {
      expect(JourneyEntry.tryFromJson('x'), isNull);
      expect(
        JourneyEntry.tryFromJson(<String, Object>{'kind': 'nope'}),
        isNull,
      );
      expect(
        JourneyEntry.tryFromJson(<String, Object>{
          'kind': 'culture',
          'id': '',
          'at': 1,
        }),
        isNull,
      );
    });
  });

  test('journeyRoute maps each kind', () {
    JourneyEntry e(JourneyKind k, String id) =>
        JourneyEntry(kind: k, id: id, visitedAt: DateTime.now());
    expect(journeyRoute(e(JourneyKind.culture, 'x')), '/culture/x');
    expect(journeyRoute(e(JourneyKind.artisan, 'x')), '/artisan/x');
    expect(journeyRoute(e(JourneyKind.story, 'x')), '/story/x');
    expect(journeyRoute(e(JourneyKind.video, 'x')), '/video/x');
    expect(
      journeyRoute(e(JourneyKind.region, 'kutch')),
      '/explore/region/kutch',
    );
    expect(journeyRoute(e(JourneyKind.region, 'nowhere')), isNull);
  });

  group('JourneyController', () {
    test('records newest first without duplicates, and persists', () async {
      final (ProviderContainer c, SharedPreferences prefs) = await _container();
      final JourneyController n = c.read(journeyProvider.notifier);

      await n.record(JourneyKind.culture, 'a');
      await n.record(JourneyKind.artisan, 'b');
      await n.record(JourneyKind.culture, 'a');

      expect(c.read(journeyProvider).map((JourneyEntry e) => e.id), <String>[
        'a',
        'b',
      ]);
      expect(prefs.getString(JourneyController.storageKey), isNotNull);

      final ProviderContainer again = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(again.dispose);
      expect(again.read(journeyProvider), hasLength(2));
    });

    test('is capped', () async {
      final (ProviderContainer c, _) = await _container();
      final JourneyController n = c.read(journeyProvider.notifier);
      for (int i = 0; i < JourneyController.maxEntries + 5; i++) {
        await n.record(JourneyKind.story, 'id$i');
      }
      expect(c.read(journeyProvider), hasLength(JourneyController.maxEntries));
    });

    test('corrupt stored data starts a fresh log', () async {
      final (ProviderContainer c, _) = await _container(<String, Object>{
        JourneyController.storageKey: '{not json',
      });
      expect(c.read(journeyProvider), isEmpty);
    });

    test('clear empties the log and storage', () async {
      final (ProviderContainer c, SharedPreferences prefs) = await _container();
      final JourneyController n = c.read(journeyProvider.notifier);
      await n.record(JourneyKind.region, 'kutch');
      expect(c.read(exploredRegionsProvider), <Region>{Region.kutch});

      await n.clear();
      expect(c.read(journeyProvider), isEmpty);
      expect(c.read(exploredRegionsProvider), isEmpty);
      expect(prefs.getString(JourneyController.storageKey), isNull);
    });
  });

  testWidgets('recorder logs the page after its first frame', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: JourneyRecorder(
            kind: JourneyKind.culture,
            id: 'x',
            title: LocalizedText(gu: 'TEST'),
            child: SizedBox(),
          ),
        ),
      ),
    );
    await tester.pump();

    final ProviderContainer c = ProviderScope.containerOf(
      tester.element(find.byType(JourneyRecorder)),
    );
    expect(c.read(journeyProvider).single.id, 'x');
  });

  testWidgets('empty journey: 0 of 6, honest empty lines, no clear button', (
    tester,
  ) async {
    await _pumpScreen(tester, <String, Object>{});

    // The traveller card: level 1, rings at zero.
    expect(find.text('નવો મુસાફર'), findsOneWidget);
    expect(find.bySemanticsLabel('પ્રદેશ: 0/6'), findsOneWidget);
    expect(find.bySemanticsLabel('મુલાકાતો: 0'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('તાજેતરમાં જોયેલું'), 200);
    expect(find.text('હજી કંઈ નથી.'), findsWidgets);
    expect(find.text('મારી સફર સાફ કરો'), findsNothing);
  });

  testWidgets('with entries: progress, continue card, clear flow', (
    tester,
  ) async {
    final DateTime now = DateTime.now();
    await _pumpScreen(tester, <String, Object>{
      JourneyController.storageKey: _stored(<JourneyEntry>[
        JourneyEntry(
          kind: JourneyKind.culture,
          id: 'c',
          title: const LocalizedText(gu: 'TEST ITEM'),
          visitedAt: now,
        ),
        JourneyEntry(kind: JourneyKind.region, id: 'kutch', visitedAt: now),
      ]),
    });

    expect(find.bySemanticsLabel('પ્રદેશ: 1/6'), findsOneWidget);
    // One region (3) + one page (1) = 4 points, 1 short of level 2.
    expect(find.text('4 પોઇન્ટ'), findsOneWidget);
    // Continue where you left off, below the card and tiles.
    await tester.scrollUntilVisible(find.text('સફર ચાલુ રાખો'), 200);
    expect(find.text('TEST ITEM'), findsWidgets);

    final Finder kutch = find.bySemanticsLabel(RegExp('^કચ્છ, શોધ્યું'));
    await tester.scrollUntilVisible(kutch, 200);
    expect(kutch, findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('^સૌરાષ્ટ્ર, હજી શોધવાનું બાકી')),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(find.text('મારી સફર સાફ કરો'), 300);
    await tester.tap(find.text('મારી સફર સાફ કરો'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('સાફ કરો'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('મારી સફર સાફ કરો'), findsNothing);

    await tester.scrollUntilVisible(
      find.bySemanticsLabel('પ્રદેશ: 0/6'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.bySemanticsLabel('પ્રદેશ: 0/6'), findsOneWidget);
  });

  testWidgets('a new user gets a start card and the first region to explore', (
    tester,
  ) async {
    await _pumpScreen(tester, <String, Object>{});
    await tester.scrollUntilVisible(find.text('શોધવાનું શરૂ કરો'), 200);
    expect(find.text('તમારી સફર શરૂ કરો'), findsOneWidget);
    expect(find.text('શોધવાનું શરૂ કરો'), findsOneWidget);
    expect(find.text('સફર ચાલુ રાખો'), findsNothing);
    await tester.scrollUntilVisible(find.text('હવે કચ્છ શોધો'), 200);
    expect(find.text('હવે કચ્છ શોધો'), findsOneWidget);
    // Not signed in: honest about where the journey is kept.
    await tester.scrollUntilVisible(
      find.text(
        'તમારી સફર આ ફોનમાં સંગ્રહાય છે. સાઇન ઇન કરશો તો તેનો બેકઅપ પણ લેવાશે.',
      ),
      200,
    );
  });

  testWidgets('continue is not repeated below; long lists fold', (
    tester,
  ) async {
    final DateTime now = DateTime.now();
    await _pumpScreen(tester, <String, Object>{
      JourneyController.storageKey: _stored(<JourneyEntry>[
        for (int i = 0; i < 8; i++)
          JourneyEntry(
            kind: JourneyKind.culture,
            id: 'c$i',
            title: LocalizedText(gu: 'પાનું $i'),
            visitedAt: now.subtract(Duration(days: i)),
          ),
        JourneyEntry(kind: JourneyKind.region, id: 'kutch', visitedAt: now),
      ]),
    });
    expect(find.text('તમારી સફર શરૂ કરો'), findsNothing);
    await tester.scrollUntilVisible(find.text('સફર ચાલુ રાખો'), 200);
    await tester.pumpAndSettle();
    expect(find.text('પાનું 0'), findsOneWidget); // "continue"
    // Kutch is explored, so the next suggestion is the next region.
    await tester.scrollUntilVisible(find.text('હવે ઉત્તર ગુજરાત શોધો'), 200);
    await tester.scrollUntilVisible(find.text('બધું બતાવો (7)'), 200);
    expect(find.text('પાનું 0'), findsNothing); // not repeated in the list
    expect(find.text('પાનું 1'), findsOneWidget);
    expect(find.text('પાનું 6'), findsNothing); // folded away
    expect(find.text('સંસ્કૃતિ · ગઈકાલે'), findsOneWidget);
    await tester.tap(find.text('બધું બતાવો (7)'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('પાનું 7'), 200);
    expect(find.text('ઓછું બતાવો'), findsOneWidget);
  });
}
