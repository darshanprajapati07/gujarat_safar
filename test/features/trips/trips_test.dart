import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/events/domain/events_repository.dart';
import 'package:gujarat_safar/features/explore/application/explore_providers.dart';
import 'package:gujarat_safar/features/explore/domain/search_index.dart';
import 'package:gujarat_safar/features/sync/domain/library_snapshot.dart';
import 'package:gujarat_safar/features/trips/application/trips_controller.dart';
import 'package:gujarat_safar/features/trips/presentation/add_to_trip.dart';
import 'package:gujarat_safar/features/trips/presentation/trip_helpers.dart';
import 'package:gujarat_safar/features/trips/presentation/trip_screen.dart';
import 'package:gujarat_safar/features/trips/presentation/trips_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/festival_event.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/trip.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: invented names, not real places or events.
TripStop _stop(String id, {String? map}) => TripStop(
  kind: TripStopKind.culture,
  id: id,
  title: LocalizedText(gu: 'ટેસ્ટ $id', en: 'Test $id'),
  location: const LocalizedText(gu: 'ગામ', en: 'Village'),
  mapQuery: map,
  isPlace: true,
);

class _Events implements EventsRepository {
  const _Events(this.events);
  final List<FestivalEvent> events;
  @override
  Future<List<FestivalEvent>> loadAll() async => events;
  @override
  Future<FestivalEvent?> load(String id) async => null;
}

Future<ProviderContainer> _container([Map<String, Object>? prefs]) async {
  SharedPreferences.setMockInitialValues(prefs ?? <String, Object>{});
  final SharedPreferences p = await SharedPreferences.getInstance();
  final ProviderContainer c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(p)],
  );
  addTearDown(c.dispose);
  return c;
}

Future<SharedPreferences> _pump(
  WidgetTester tester,
  Widget child, {
  Map<String, Object>? prefs,
  List<FestivalEvent> events = const <FestivalEvent>[],
  SearchIndex? index,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs ?? <String, Object>{});
  final SharedPreferences p = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(p),
        todayProvider.overrideWithValue(DateTime(2027, 1, 1)),
        eventsRepositoryProvider.overrideWithValue(_Events(events)),
        if (index != null)
          searchIndexProvider.overrideWith((ref) async => index),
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
  return p;
}

String _stored(List<Trip> trips) =>
    jsonEncode(<Object?>[for (final Trip t in trips) t.toJson()]);

void main() {
  group('TripsController', () {
    test('create, add, no duplicates, move across days, remove day', () async {
      final ProviderContainer c = await _container();
      final TripsController trips = c.read(tripsProvider.notifier);
      final String id = (await trips.create('  Kutch  '))!;
      expect(c.read(tripProvider(id))!.title, 'Kutch');

      expect(await trips.addStop(id, _stop('a')), AddStopResult.added);
      expect(await trips.addStop(id, _stop('b')), AddStopResult.added);
      expect(await trips.addStop(id, _stop('a')), AddStopResult.alreadyThere);
      await trips.addDay(id);
      await trips.moveStop(id, fromDay: 0, fromIndex: 0, toDay: 1, toIndex: 0);
      Trip t = c.read(tripProvider(id))!;
      expect(
        t.days.map((d) => d.map((s) => s.id).toList()).toList(),
        <List<String>>[
          <String>['b'],
          <String>['a'],
        ],
      );

      await trips.removeDay(id, 0);
      t = c.read(tripProvider(id))!;
      expect(t.days.single.single.id, 'a');
      await trips.removeDay(id, 0); // keeps the last day
      expect(c.read(tripProvider(id))!.days.length, 1);
    });

    test('dates: last day follows the number of days', () async {
      final ProviderContainer c = await _container();
      final TripsController trips = c.read(tripsProvider.notifier);
      final String id = (await trips.create('T'))!;
      await trips.addDay(id);
      await trips.addDay(id);
      await trips.setStartDate(id, DateTime(2026, 12, 30, 15));
      final Trip t = c.read(tripProvider(id))!;
      expect(t.startDate, DateTime(2026, 12, 30));
      expect(t.lastDate, DateTime(2027, 1, 1));
    });

    test('stored trips survive a restart; bad records are dropped', () async {
      final Trip trip = Trip(
        id: 't1',
        title: 'Saved',
        startDate: DateTime(2027, 1, 14),
        days: <List<TripStop>>[
          <TripStop>[_stop('a', map: 'Test A, Gujarat')],
          <TripStop>[],
        ],
        notes: 'note',
        updatedAt: DateTime(2026, 12, 1),
      );
      final ProviderContainer c = await _container(<String, Object>{
        TripsController.storageKey: jsonEncode(<Object?>[
          trip.toJson(),
          <String, Object?>{'id': 'bad'},
          'junk',
        ]),
      });
      final Trip t = c.read(tripsProvider).single;
      expect(t.title, 'Saved');
      expect(t.startDate, DateTime(2027, 1, 14));
      expect(t.days.length, 2);
      expect(t.days.first.single.mapQuery, 'Test A, Gujarat');
      expect(t.notes, 'note');
    });
  });

  test('Maps: the whole day as a route, first stop to last', () {
    expect(dayRouteUri(<TripStop>[_stop('a')]).path, '/maps/search/');
    final Uri two = dayRouteUri(<TripStop>[_stop('a'), _stop('b')]);
    expect(two.queryParameters['origin'], 'Test a, Village');
    expect(two.queryParameters['destination'], 'Test b, Village');
    expect(two.queryParameters.containsKey('waypoints'), isFalse);
    final Uri route = dayRouteUri(<TripStop>[
      _stop('a'),
      _stop('b', map: 'B Place'),
      _stop('c'),
      _stop('d'),
    ]);
    expect(route.path, '/maps/dir/');
    expect(route.queryParameters['origin'], 'Test a, Village');
    expect(route.queryParameters['waypoints'], 'B Place|Test c, Village');
    expect(route.queryParameters['destination'], 'Test d, Village');
    expect(route.queryParameters['travelmode'], 'driving');
  });

  test('backup merge keeps the newer copy of a trip', () {
    String lib(String title, int at) => jsonEncode(<Object?>[
      <String, Object?>{'id': 't1', 'at': at, 'title': title, 'days': []},
    ]);
    final LibrarySnapshot merged = LibrarySnapshot.merge(
      LibrarySnapshot(<String, Object>{'trips_v1': lib('old', 1)}),
      LibrarySnapshot(<String, Object>{'trips_v1': lib('new', 2)}),
    );
    expect(merged.values['trips_v1'], contains('"new"'));
    expect(merged.values['trips_v1'], isNot(contains('"old"')));
  });

  testWidgets('trips list: empty state, then a card per trip', (tester) async {
    await _pump(tester, const TripsScreen());
    expect(find.text('હજી કોઈ યાત્રા નથી'), findsOneWidget);

    await _pump(
      tester,
      const TripsScreen(),
      prefs: <String, Object>{
        TripsController.storageKey: _stored(<Trip>[
          Trip(
            id: 't1',
            title: 'Kutch',
            days: <List<TripStop>>[
              <TripStop>[_stop('a'), _stop('b')],
            ],
            updatedAt: DateTime(2026),
          ),
        ]),
      },
    );
    expect(find.text('Kutch'), findsOneWidget);
    expect(find.textContaining('2 સ્થળ'), findsOneWidget);
    expect(find.text('ટેસ્ટ a → ટેસ્ટ b'), findsOneWidget);
  });

  testWidgets('trip page: days, dates, festivals in range, remove a stop', (
    tester,
  ) async {
    final SharedPreferences prefs = await _pump(
      tester,
      const TripScreen(tripId: 't1'),
      prefs: <String, Object>{
        TripsController.storageKey: _stored(<Trip>[
          Trip(
            id: 't1',
            title: 'Kutch',
            startDate: DateTime(2027, 1, 14),
            days: <List<TripStop>>[
              <TripStop>[_stop('a'), _stop('b')],
              <TripStop>[],
            ],
            updatedAt: DateTime(2026),
          ),
        ]),
      },
      events: <FestivalEvent>[
        FestivalEvent(
          id: 'in',
          title: const LocalizedText(gu: 'ટેસ્ટ ઉત્સવ'),
          startDate: DateTime(2027, 1, 15),
        ),
        FestivalEvent(
          id: 'out',
          title: const LocalizedText(gu: 'બહારનો ઉત્સવ'),
          startDate: DateTime(2027, 2, 20),
        ),
      ],
    );
    expect(find.text('દિવસ 1'), findsOneWidget);
    expect(find.text('દિવસ 2'), findsOneWidget);
    expect(find.text('આ દિવસ માટે હજી કંઈ નક્કી નથી.'), findsOneWidget);
    expect(find.text('નકશામાં માર્ગ'), findsOneWidget); // only day 1
    expect(find.text('તમારી યાત્રા દરમિયાનના ઉત્સવો'), findsOneWidget);
    expect(find.text('ટેસ્ટ ઉત્સવ'), findsOneWidget);
    expect(find.text('બહારનો ઉત્સવ'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'ટેસ્ટ a'),
        matching: find.byTooltip('વધુ વિકલ્પો'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('દૂર કરો'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ a'), findsNothing);
    expect(prefs.getString(TripsController.storageKey), isNot(contains('"a"')));
  });

  testWidgets('trip page: add places to a day from inside the trip', (
    tester,
  ) async {
    FeaturedItem item(String id, FeaturedKind k) => FeaturedItem(
      id: id,
      title: LocalizedText(gu: 'ટેસ્ટ $id'),
      subtitle: const LocalizedText(gu: 'ગામ'),
      kind: k,
    );
    final SharedPreferences prefs = await _pump(
      tester,
      const TripScreen(tripId: 't1'),
      prefs: <String, Object>{
        TripsController.storageKey: _stored(<Trip>[
          Trip(
            id: 't1',
            title: 'Kutch',
            days: <List<TripStop>>[
              <TripStop>[_stop('a')],
              <TripStop>[],
            ],
            updatedAt: DateTime(2026),
          ),
        ]),
      },
      index: SearchIndex(<SearchEntry>[
        SearchEntry(
          item: item('a', FeaturedKind.culture),
          texts: const <String>[],
          isPlace: true,
        ),
        SearchEntry(
          item: item('p2', FeaturedKind.culture),
          texts: const <String>[],
          isPlace: true,
        ),
        SearchEntry(
          item: item('craft', FeaturedKind.culture),
          texts: const <String>[],
        ),
        SearchEntry(
          item: item('story', FeaturedKind.story),
          texts: const <String>[],
        ),
      ]),
    );

    // The empty day offers "Add places", which opens the picker for Day 2.
    await tester.tap(find.text('સ્થળો ઉમેરો'));
    await tester.pumpAndSettle();
    expect(find.text('દિવસ 2માં ઉમેરો'), findsOneWidget);
    // Places tab: both places; 'a' is already on Day 1.
    expect(find.text('આ યાત્રાના બીજા દિવસમાં છે'), findsOneWidget);
    expect(find.text('ટેસ્ટ craft'), findsNothing);
    expect(find.text('ટેસ્ટ story'), findsNothing);

    await tester.tap(find.text('ટેસ્ટ p2'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    // Traditions are a tap away.
    await tester.tap(find.text('સંસ્કૃતિ'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ craft'), findsOneWidget);

    await tester.tap(find.text('થઈ ગયું'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ p2'), findsOneWidget);
    expect(find.text('દિવસ 2માં વધુ ઉમેરો'), findsOneWidget);
    final Trip saved = Trip.tryFromJson(
      (jsonDecode(prefs.getString(TripsController.storageKey)!) as List).first
          as Map<String, Object?>,
    )!;
    expect(saved.days[1].single.id, 'p2');
    expect(saved.days[1].single.isPlace, isTrue);
  });

  testWidgets('trip page: a deleted trip says so', (tester) async {
    await _pump(tester, const TripScreen(tripId: 'gone'));
    expect(find.text('આ યાત્રા કાઢી નાખવામાં આવી છે.'), findsOneWidget);
  });

  testWidgets('Add to trip: new trip from the sheet, then confirmation', (
    tester,
  ) async {
    final SharedPreferences prefs = await _pump(
      tester,
      Scaffold(
        body: Consumer(
          builder: (BuildContext context, WidgetRef ref, _) => TextButton(
            onPressed: () => showAddToTrip(context, ref, _stop('a')),
            child: const Text('add'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();
    expect(find.text('કઈ યાત્રામાં ઉમેરવું?'), findsOneWidget);
    await tester.tap(find.text('નવી યાત્રા'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('બનાવો'));
    await tester.pumpAndSettle();
    expect(find.text('મારી ગુજરાત યાત્રામાં ઉમેર્યું'), findsOneWidget);
    expect(prefs.getString(TripsController.storageKey), contains('"a"'));

    // Again: the trip is listed with a tick, and adding says it's there.
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await tester.tap(find.text('મારી ગુજરાત યાત્રા'));
    await tester.pumpAndSettle();
    expect(find.text('મારી ગુજરાત યાત્રામાં પહેલેથી છે'), findsOneWidget);
  });
}
