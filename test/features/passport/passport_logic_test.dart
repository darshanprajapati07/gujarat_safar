import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/heritage/domain/heritage.dart';
import 'package:gujarat_safar/features/journey/application/visited_places_controller.dart';
import 'package:gujarat_safar/features/journey/presentation/visited_button.dart';
import 'package:gujarat_safar/features/passport/application/check_in.dart';
import 'package:gujarat_safar/features/passport/domain/passport.dart';
import 'package:gujarat_safar/features/passport/domain/passport_collections.dart';
import 'package:gujarat_safar/features/places/domain/places.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/heritage_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/place_info.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/visited_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: names and points are made up.
PassportPlace _pp(String id, double lat, double lng, {Region? r}) =>
    PassportPlace(
      id: id,
      title: LocalizedText(gu: 'સ્થળ $id', en: 'Place $id'),
      region: r,
      lat: lat,
      lng: lng,
    );

VisitedPlace _v(String id, int day, {bool gold = false, Region? r}) =>
    VisitedPlace(
      id: id,
      title: LocalizedText(gu: 'સ્થળ $id'),
      visitedOn: DateTime(2026, 12, day),
      region: r,
      checkedIn: gold,
    );

class _FakeReader implements LocationReader {
  _FakeReader(this.fix);
  final LocationFix fix;
  int reads = 0;

  @override
  Future<LocationFix> read() async {
    reads++;
    return fix;
  }

  @override
  Future<void> openSettings() async {}
}

void main() {
  test('check-in: near is gold, far says how far, no location says why', () {
    expect(
      judgeCheckIn(
        const LocationAt(23.2240, 72.6475),
        lat: 23.2235,
        lng: 72.6470,
        radiusKm: 1.5,
      ),
      isA<CheckedIn>(),
    );
    final CheckIn far = judgeCheckIn(
      const LocationAt(23.0225, 72.5714),
      lat: 23.2235,
      lng: 72.6470,
      radiusKm: 1.5,
    );
    expect(far, isA<TooFar>());
    expect((far as TooFar).km, greaterThan(20));
    expect(
      judgeCheckIn(
        const LocationMissing(LocationProblem.denied),
        lat: 0,
        lng: 0,
        radiusKm: 1,
      ),
      isA<NoLocation>(),
    );
    // Big places get a wider circle than one building.
    expect(checkInRadiusKm(place: PlKind.wildlife), 25);
    expect(checkInRadiusKm(heritage: HerKind.stepwell), 1.5);
    expect(checkInRadiusKm(place: PlKind.beach), 5);
  });

  test('collections, region visas and next stamps from the stamps', () {
    final List<PassportPlace> places = <PassportPlace>[
      _pp('a', 23.0, 72.5, r: Region.northGujarat),
      _pp('b', 23.05, 72.5, r: Region.northGujarat),
      _pp('c', 23.5, 72.5, r: Region.northGujarat),
      _pp('d', 21.0, 70.0, r: Region.saurashtra),
    ];
    PassportCollection set(String id, List<String> ids) => PassportCollection(
      kind: CollectionKind.stepwells,
      id: id,
      members: places.where((PassportPlace p) => ids.contains(p.id)).toList(),
    );
    final Passport p = Passport.from(
      <VisitedPlace>[
        _v('a', 3, gold: true, r: Region.northGujarat),
        _v('d', 4, r: Region.saurashtra),
      ],
      places: places,
      collections: <PassportCollection>[
        set('near', <String>['a', 'b', 'c']),
        set('done', <String>['a', 'd']),
        set('tiny', <String>['b']),
      ],
    );
    expect(p.checkedInCount, 1);
    // A one-place set is left out.
    expect(
      p.collections.map((CollectionProgress c) => c.collection.id),
      <String>['near', 'done'],
    );
    expect(p.completed.single.collection.id, 'done');
    final RegionVisa north = p.visas.firstWhere(
      (RegionVisa v) => v.region == Region.northGujarat,
    );
    expect(north.total, 3);
    expect(north.stamped, 1);
    expect(north.checkedIn, 1);
    expect(north.firstVisit, DateTime(2026, 12, 3));
    // Next: the open set's places, nearest the latest stamp with a point
    // first ('d', in Saurashtra), so 'b' (south of 'c') comes before 'c'.
    expect(p.next.map((NextStamp n) => n.place.id), <String>['b', 'c']);
  });

  test('collections come from published pages only', () {
    PlEntry pl(String id, PlKind k) => PlEntry(
      item: CultureItem(
        id: id,
        title: LocalizedText(gu: id),
        category: CultureCategory.places,
        place: PlaceInfo(kind: k, lat: 22, lng: 72),
      ),
    );
    HerEntry her(String id, HerKind k, {bool unesco = false}) => HerEntry(
      item: CultureItem(
        id: id,
        title: LocalizedText(gu: id),
        category: CultureCategory.heritage,
        heritage: HeritageInfo(
          kind: k,
          status: unesco ? HerStatus.unesco : null,
          lat: 22,
          lng: 72,
        ),
      ),
    );
    final List<PassportCollection> c = passportCollections(
      places: <PlEntry>[
        pl('beach1', PlKind.beach),
        pl('isle', PlKind.island),
        pl('park', PlKind.wildlife),
      ],
      heritage: <HerEntry>[
        her('vav1', HerKind.stepwell, unesco: true),
        her('vav2', HerKind.stepwell),
        her('fort1', HerKind.fort, unesco: true),
      ],
    );
    final Map<CollectionKind, List<String>> by = <CollectionKind, List<String>>{
      for (final PassportCollection x in c)
        x.kind: x.members.map((PassportPlace m) => m.id).toList(),
    };
    expect(by[CollectionKind.unesco], <String>['vav1', 'fort1']);
    expect(by[CollectionKind.stepwells], <String>['vav1', 'vav2']);
    expect(by[CollectionKind.beaches], <String>['beach1', 'isle']);
    // One fort and one park are not sets yet.
    expect(by.containsKey(CollectionKind.forts), isFalse);
    expect(by.containsKey(CollectionKind.wildlife), isFalse);
  });

  test('a remembered stamp turns gold and keeps its first date', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    final VisitedPlacesController v = c.read(visitedPlacesProvider.notifier);
    const LocalizedText t = LocalizedText(gu: 'સ્થળ');
    expect(await v.stamp('p', title: t, checkedIn: false), isTrue);
    final DateTime first = c.read(visitedPlacesProvider).single.visitedOn;
    expect(c.read(visitedPlacesProvider).single.checkedIn, isFalse);
    // Memory again changes nothing; a check-in upgrades it.
    expect(await v.stamp('p', title: t, checkedIn: false), isFalse);
    expect(await v.stamp('p', title: t, checkedIn: true), isFalse);
    final VisitedPlace now = c.read(visitedPlacesProvider).single;
    expect(now.checkedIn, isTrue);
    expect(now.visitedOn, first);
    final List<Object?> stored = jsonDecode(
      prefs.getString(VisitedPlacesController.storageKey)!,
    ) as List<Object?>;
    expect(VisitedPlace.tryFromJson(stored.single)!.checkedIn, isTrue);
  });

  Future<_FakeReader> pumpButton(WidgetTester tester, LocationFix fix) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final _FakeReader reader = _FakeReader(fix);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationReaderProvider.overrideWithValue(reader),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: Center(
              child: VisitedButton(
                placeId: 'p',
                title: LocalizedText(gu: 'સ્થળ', en: 'Test place'),
                lat: 23.2235,
                lng: 72.6470,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Stamp my passport'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check in here'));
    await tester.pumpAndSettle();
    return reader;
  }

  testWidgets('checking in near the place gives a gold stamp', (tester) async {
    final _FakeReader r = await pumpButton(
      tester,
      const LocationAt(23.2236, 72.6471),
    );
    expect(r.reads, 1);
    expect(find.textContaining('Checked in ·'), findsOneWidget);
    expect(find.textContaining('Gold stamp!'), findsOneWidget);
  });

  testWidgets('checking in far away says how far and offers memory', (
    tester,
  ) async {
    await pumpButton(tester, const LocationAt(23.0225, 72.5714));
    expect(find.text('Not here yet'), findsOneWidget);
    await tester.tap(find.text('I visited before'));
    await tester.pumpAndSettle();
    expect(find.textContaining('from memory'), findsWidgets);
    expect(find.textContaining('Checked in ·'), findsNothing);
  });
}
