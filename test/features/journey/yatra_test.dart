import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/journey/application/visited_places_controller.dart';
import 'package:gujarat_safar/features/journey/application/want_to_go_controller.dart';
import 'package:gujarat_safar/features/journey/application/yatra_diary_controller.dart';
import 'package:gujarat_safar/features/journey/presentation/yatra_screen.dart';
import 'package:gujarat_safar/features/trips/application/trips_controller.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/trip.dart';
import 'package:gujarat_safar/models/visited_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: nothing here names a real place.
VisitedPlace _p(String id, {Region? region, int day = 1}) => VisitedPlace(
  id: id,
  title: LocalizedText(gu: 'સ્થળ $id', en: 'PLACE $id'),
  visitedOn: DateTime(2026, 12, day),
  region: region,
);

String _list(List<VisitedPlace> l) =>
    jsonEncode(<Object?>[for (final VisitedPlace p in l) p.toJson()]);

/// Pumps the tab inside a router whose unknown pages show their address,
/// so pushes can be checked. Animations are off so the scene rests.
Future<(SharedPreferences, ProviderContainer)> _pump(
  WidgetTester tester, [
  Map<String, Object> initial = const <String, Object>{},
]) async {
  tester.view.physicalSize = const Size(420, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: YatraScreen()),
      ),
    ],
    errorBuilder: (_, GoRouterState s) =>
        Scaffold(body: Text('ROUTE ${s.uri}')),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final ProviderContainer c = ProviderScope.containerOf(
    tester.element(find.byType(YatraScreen)),
  );
  return (prefs, c);
}

void main() {
  testWidgets('a new user: start card, honest empty lists, no points', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Yatra'), findsOneWidget);
    expect(find.text('Plan your first yatra'), findsOneWidget);
    expect(find.text('Want to go'), findsOneWidget);
    expect(find.textContaining('Tap “Want to go”'), findsOneWidget);
    expect(find.text('Been there'), findsOneWidget);
    expect(find.text('Visited in 0 of 6 regions'), findsOneWidget);
    expect(find.text('A stamp for every place you visit'), findsOneWidget);
    // Nothing is scored any more.
    expect(find.textContaining('point'), findsNothing);
    expect(find.textContaining('Level'), findsNothing);
  });

  testWidgets('the soonest dated trip is shown first', (tester) async {
    final DateTime today = DateTime.now();
    final Trip soon = Trip(
      id: 'soon',
      title: 'SOON TRIP',
      startDate: DateTime(today.year, today.month, today.day + 3),
      days: const <List<TripStop>>[<TripStop>[], <TripStop>[]],
      updatedAt: DateTime(2026),
    );
    final Trip later = Trip(
      id: 'later',
      title: 'LATER TRIP',
      startDate: DateTime(today.year, today.month, today.day + 30),
      days: const <List<TripStop>>[<TripStop>[]],
      updatedAt: DateTime(2027),
    );
    await _pump(tester, <String, Object>{
      TripsController.storageKey: jsonEncode(<Object?>[
        later.toJson(),
        soon.toJson(),
      ]),
    });
    expect(find.text('NEXT TRIP'), findsOneWidget);
    expect(find.text('Starts in 3 days · No stops yet'), findsOneWidget);
    expect(find.text('My trips (2)'), findsOneWidget);
    await tester.tap(find.text('Starts in 3 days · No stops yet'));
    await tester.pumpAndSettle();
    expect(find.text('ROUTE /trips/soon'), findsOneWidget);
  });

  testWidgets('want-to-go becomes a trip, one day per region', (tester) async {
    final (SharedPreferences prefs, ProviderContainer c) = await _pump(
      tester,
      <String, Object>{
        WantToGoController.storageKey: _list(<VisitedPlace>[
          _p('a', region: Region.saurashtra),
          _p('b', region: Region.kutch),
          _p('c', region: Region.saurashtra),
          _p('d'),
        ]),
      },
    );
    expect(find.text('Want to go (4)'), findsOneWidget);
    expect(find.text('PLACE a'), findsOneWidget);

    await tester.tap(find.text('Make a trip from this list'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();

    final Trip trip = c.read(tripsProvider).single;
    expect(trip.title, 'My want-to-go list');
    // Kutch comes before Saurashtra; a place with no region goes last.
    expect(
      <List<String>>[
        for (final List<TripStop> d in trip.days)
          <String>[for (final TripStop s in d) s.id],
      ],
      <List<String>>[
        <String>['b'],
        <String>['c', 'a'],
        <String>['d'],
      ],
    );
    expect(find.text('ROUTE /trips/${trip.id}'), findsOneWidget);
    expect(prefs.getString(TripsController.storageKey), isNotNull);
  });

  testWidgets('removing from want-to-go', (tester) async {
    final (SharedPreferences prefs, _) = await _pump(tester, <String, Object>{
      WantToGoController.storageKey: _list(<VisitedPlace>[_p('a')]),
    });
    await tester.tap(find.byTooltip('Remove from the list'));
    await tester.pumpAndSettle();
    expect(find.text('PLACE a'), findsNothing);
    expect(prefs.getString(WantToGoController.storageKey), isNull);
  });

  testWidgets('been there: regions counted, and the diary keeps a note', (
    tester,
  ) async {
    final (SharedPreferences prefs, ProviderContainer c) = await _pump(
      tester,
      <String, Object>{
        VisitedPlacesController.storageKey: _list(<VisitedPlace>[
          _p('v1', region: Region.kutch, day: 3),
          _p('v2', region: Region.southGujarat, day: 2),
        ]),
      },
    );
    expect(find.text('Been there (2)'), findsOneWidget);
    expect(find.text('Visited in 2 of 6 regions'), findsOneWidget);
    expect(find.text('2 stamps'), findsOneWidget);

    await tester.tap(find.text('PLACE v1'));
    await tester.pumpAndSettle();
    expect(find.text('YATRA DIARY'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  A LOVELY MORNING  ');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Saved in your diary'), findsOneWidget);
    // The note shows under the place.
    expect(find.text('A LOVELY MORNING'), findsOneWidget);
    expect(c.read(yatraDiaryProvider).noteOf('v1'), 'A LOVELY MORNING');
    expect(
      prefs.getString(YatraDiaryController.notesKey),
      contains('A LOVELY MORNING'),
    );
  });

  testWidgets('removing a visit from the diary asks first', (tester) async {
    final (_, ProviderContainer c) = await _pump(tester, <String, Object>{
      VisitedPlacesController.storageKey: _list(<VisitedPlace>[_p('v1')]),
    });
    await tester.tap(find.text('PLACE v1'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Remove visit'));
    await tester.pumpAndSettle();
    expect(find.text('Remove this visit?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Remove visit').last);
    await tester.pumpAndSettle();
    expect(c.read(visitedPlacesProvider), isEmpty);
    expect(find.text('Been there'), findsOneWidget);
  });

  test(
    'diary notes are trimmed, capped, and an empty note is removed',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      final YatraDiaryController d = c.read(yatraDiaryProvider.notifier);
      await d.setNote('p', 'x' * (DiaryNote.maxLength + 50));
      expect(
        c.read(yatraDiaryProvider).noteOf('p')!.length,
        DiaryNote.maxLength,
      );
      await d.setNote('p', '   ');
      expect(c.read(yatraDiaryProvider).has('p'), isFalse);
      expect(prefs.getString(YatraDiaryController.notesKey), isNull);
    },
  );

  test('a cancelled photo pick changes nothing', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        diaryPhotoPickerProvider.overrideWithValue((bool _) async => null),
      ],
    );
    addTearDown(c.dispose);
    expect(
      await c.read(yatraDiaryProvider.notifier).pickPhoto('p', camera: false),
      isFalse,
    );
    expect(c.read(yatraDiaryProvider).photoOf('p'), isNull);
  });

  test('the want-to-go list has a limit', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      WantToGoController.storageKey: _list(<VisitedPlace>[
        for (int i = 0; i < WantToGoController.maxPlaces; i++) _p('p$i'),
      ]),
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    final bool ok = await c
        .read(wantToGoProvider.notifier)
        .toggle('new', title: const LocalizedText(gu: 'નવું'));
    expect(ok, isFalse);
    expect(c.read(wantToGoProvider).length, WantToGoController.maxPlaces);
  });

  testWidgets('travel day: stops of the day tick off and are marked visited', (
    tester,
  ) async {
    final DateTime today = DateTime.now();
    TripStop stop(String id) => TripStop(
      kind: TripStopKind.culture,
      id: id,
      title: LocalizedText(gu: 'સ્થળ $id', en: 'STOP $id'),
      isPlace: true,
    );
    final Trip on = Trip(
      id: 'on',
      title: 'ON TRIP',
      startDate: DateTime(today.year, today.month, today.day),
      days: <List<TripStop>>[
        <TripStop>[stop('a'), stop('b')],
      ],
      updatedAt: DateTime(2026),
    );
    final (_, ProviderContainer c) = await _pump(tester, <String, Object>{
      TripsController.storageKey: jsonEncode(<Object?>[on.toJson()]),
    });
    expect(find.text('Today · day 1'), findsOneWidget);
    expect(find.text('0 of 2 seen'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    await tester.tap(find.text('STOP a').first);
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 seen'), findsOneWidget);
    expect(c.read(tripsProvider).single.isDone(stop('a')), isTrue);
    expect(
      c.read(visitedPlacesProvider).map((VisitedPlace p) => p.id),
      contains('a'),
    );
    await tester.tap(find.text('STOP b').first);
    await tester.pumpAndSettle();
    expect(find.text('All of today seen. Well done!'), findsOneWidget);
  });
}
