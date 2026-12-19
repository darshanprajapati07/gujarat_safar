import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/heritage/application/heritage_providers.dart';
import 'package:gujarat_safar/features/heritage/domain/heritage.dart'
    show HerEntry, HeritageRepository;
import 'package:gujarat_safar/features/places/application/places_providers.dart';
import 'package:gujarat_safar/features/places/domain/places.dart';
import 'package:gujarat_safar/features/places/presentation/places_list_screen.dart';
import 'package:gujarat_safar/features/places/presentation/places_quiz_screen.dart';
import 'package:gujarat_safar/features/places/presentation/places_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/place_info.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: names and numbers below are made up for the tests.
PlEntry _place(
  String id,
  String gu, {
  required String kind,
  String district = 'જિલ્લો ક',
  String region = 'saurashtra',
  double? lat,
  double? lng,
  List<int> months = const <int>[],
  List<String> badges = const <String>[],
  List<String> facts = const <String>[],
  String? city,
  bool featured = false,
}) {
  final CultureItem item = ContentMappers.culture(id, <String, Object?>{
    'title': <String, String>{'gu': gu, 'en': gu},
    'category': 'places',
    'status': 'verified',
    'plKind': kind,
    'plBadges': badges,
    'plDistrict': <String, String>{'gu': district},
    'plRegion': region,
    'plCity': ?(city == null ? null : <String, String>{'gu': city}),
    'plLat': ?lat,
    'plLng': ?lng,
    'plMonths': months,
    'plFacts': <Map<String, String>>[
      for (final String f in facts) <String, String>{'gu': f},
    ],
  })!;
  return PlEntry(item: item, featured: featured);
}

final List<PlEntry> _all = sortPlaces(<PlEntry>[
  _place(
    'city-a',
    'નગર ક',
    kind: 'city',
    lat: 23.0,
    lng: 72.5,
    district: 'જિલ્લો ક',
  ),
  _place(
    'beach-b',
    'કાંઠો ખ',
    kind: 'beach',
    lat: 23.2,
    lng: 72.6,
    months: <int>[11, 12],
    badges: <String>['blueFlag'],
    district: 'જિલ્લો ખ',
    facts: <String>['ખાસ વાત'],
    featured: true,
  ),
  _place(
    'hill-c',
    'ડુંગર ગ',
    kind: 'hill',
    lat: 21.0,
    lng: 70.0,
    district: 'જિલ્લો ગ',
    region: 'southGujarat',
    months: <int>[6],
  ),
  _place(
    'lake-d',
    'તળાવ ઘ',
    kind: 'lake',
    district: 'જિલ્લો ઘ',
    city: 'ગામ ઘ',
    region: 'kutch',
  ),
  _place(
    'park-e',
    'વન ચ',
    kind: 'wildlife',
    lat: 22.0,
    lng: 71.0,
    badges: <String>['nationalPark', 'sanctuary'],
    district: 'જિલ્લો ચ',
  ),
]);

class _Repo implements PlacesRepository {
  const _Repo(this.all);
  final List<PlEntry> all;
  @override
  Future<List<PlEntry>> loadAll() async => all;
}

class _NoHeritage implements HeritageRepository {
  const _NoHeritage();
  @override
  Future<List<HerEntry>> loadAll() async => const <HerEntry>[];
}

void main() {
  final AppLocalizations l10n = AppLocalizationsGu();

  group('places helpers', () {
    test(
      'featured first, then by name; filters by kind, region, badge, month',
      () {
        expect(_all.first.id, 'beach-b');
        expect(ofKind(_all, PlKind.hill).single.id, 'hill-c');
        expect(inRegion(_all, Region.kutch).single.id, 'lake-d');
        expect(withBadge(_all, PlBadge.sanctuary).single.id, 'park-e');
        expect(goodIn(_all, 12).single.id, 'beach-b');
        expect(goodIn(_all, 3), isEmpty);
        expect(kindsPresent(_all), contains(PlKind.wildlife));
        expect(
          badgesPresent(_all),
          containsAll(<PlBadge>[PlBadge.blueFlag, PlBadge.nationalPark]),
        );
      },
    );

    test('search by name and town; facts come with their place', () {
      expect(
        plMatches(_all.firstWhere((PlEntry e) => e.id == 'lake-d'), 'ગામ ઘ'),
        isTrue,
      );
      expect(plMatches(_all.first, 'ડુંગર'), isFalse);
      expect(allFacts(_all).single.place.id, 'beach-b');
    });

    test('near is nearest first, inside the limit, never itself', () {
      final List<(PlEntry, double)> n = near(
        _all,
        23.0,
        72.5,
        except: 'city-a',
      );
      expect(n.first.$1.id, 'beach-b');
      expect(n.every(((PlEntry, double) x) => x.$1.id != 'city-a'), isTrue);
      expect(n.every(((PlEntry, double) x) => x.$2 <= 150), isTrue);
      expect(hubs(_all).single.id, 'city-a');
      expect(reachOf(40), Reach.dayOut);
      expect(reachOf(120), Reach.weekend);
      expect(reachOf(400), Reach.longer);
    });

    test('the district quiz offers four different districts, the right one among them', () {
      expect(canDistrictQuiz(_all), isTrue);
      for (final DistrictQuestion q in districtQuiz(_all, math.Random(1))) {
        expect(q.options.length, 4);
        expect(q.options.map((dynamic d) => d.gu).toSet().length, 4);
        expect(q.options.map((dynamic d) => d.gu), contains(q.answer.gu));
      }
      expect(canDistrictQuiz(_all.take(3).toList()), isFalse);
    });
  });

  group('the database maps to places', () {
    test('fields are read, bad values dropped', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'કાંઠો'},
        'category': 'places',
        'plKind': 'beach',
        'plBadges': <String>['blueFlag', 'moonBase'],
        'plRegion': 'saurashtra',
        'plLat': 22.2,
        'plLng': 'oops',
        'plMonths': <Object>[12, 13, 0, 'x', 1],
        'plHeight': -5,
        'plArea': 6.05,
        'plMotif': 'sea',
      })!;
      final PlaceInfo i = item.place!;
      expect(i.kind, PlKind.beach);
      expect(i.badges, <PlBadge>[PlBadge.blueFlag]);
      expect(i.region, Region.saurashtra);
      expect(i.lat, isNull, reason: 'half a point is no point');
      expect(i.months, <int>[1, 12]);
      expect(i.height, isNull);
      expect(i.area, 6.05);
      expect(i.goodIn(12), isTrue);
      expect(item.isVisitable, isTrue);
    });

    test('only places get place details', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'crafts',
        'plKind': 'beach',
      })!;
      expect(item.place, isNull);
    });

    test('every place draft maps with a kind, a district and a region', () {
      final File f = File('tools/admin/drafts/places.json');
      if (!f.existsSync()) return;
      final List<dynamic> docs =
          (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['culture']
              as List<dynamic>;
      expect(docs.length, greaterThan(100));
      for (final dynamic d in docs) {
        final Map<String, Object?> m = (d as Map<String, dynamic>)
            .cast<String, Object?>();
        final CultureItem item = ContentMappers.culture(m['id']! as String, m)!;
        expect(item.place, isNotNull, reason: m['id'] as String);
        expect(item.place!.kind, isNotNull, reason: m['id'] as String);
        expect(item.place!.district, isNotNull, reason: m['id'] as String);
        expect(item.place!.region, isNotNull, reason: m['id'] as String);
      }
    });
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    List<PlEntry>? all,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(400, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          placesRepositoryProvider.overrideWithValue(_Repo(all ?? _all)),
          heritageRepositoryProvider.overrideWithValue(const _NoHeritage()),
          todayProvider.overrideWithValue(DateTime(2026, 12, 19)),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          routerConfig: GoRouter(
            routes: <RouteBase>[
              GoRoute(path: '/', builder: (_, _) => screen),
              GoRoute(
                path: AppRoutes.placesListRoute,
                builder: (_, GoRouterState s) => PlacesListScreen(
                  kind: PlKind.values
                      .asNameMap()[s.uri.queryParameters['kind']],
                  badge: PlBadge.values
                      .asNameMap()[s.uri.queryParameters['badge']],
                  month: int.tryParse(s.uri.queryParameters['month'] ?? ''),
                ),
              ),
              GoRoute(
                path: AppRoutes.placesQuiz,
                builder: (_, _) => PlacesQuizScreen(random: math.Random(3)),
              ),
              GoRoute(
                path: AppRoutes.cultureRoute,
                builder: (_, GoRouterState s) =>
                    Text('page ${s.pathParameters['id']}'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the page shows kinds, months, wonders, a fact, badges and the map',
    (WidgetTester tester) async {
      await show(tester, const PlacesScreen());
      expect(find.text(l10n.plHeroTitle), findsOneWidget);
      expect(find.text(l10n.plKindsTitle), findsOneWidget);
      expect(find.text(l10n.plMonthTitle), findsOneWidget);
      expect(find.text(l10n.plWondersTitle), findsOneWidget);
      expect(find.text(l10n.herFactTitle), findsWidgets);
      expect(find.text(l10n.plBadgesTitle), findsOneWidget);
      expect(find.text(l10n.plMapTitle), findsOneWidget);
      expect(find.text(l10n.plBadgeBlueFlag), findsWidgets);
      await tester.tap(find.text(l10n.plKindHill).first);
      await tester.pumpAndSettle();
      expect(find.text('ડુંગર ગ'), findsWidgets);
      expect(find.text('તળાવ ઘ'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('with nothing published the page says so', (
    WidgetTester tester,
  ) async {
    await show(tester, const PlacesScreen(), all: const <PlEntry>[]);
    expect(find.text(l10n.plEmptyTitle), findsOneWidget);
    expect(find.text(l10n.plSuggestTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list filters by month and searches', (
    WidgetTester tester,
  ) async {
    await show(tester, const PlacesListScreen(month: 12));
    expect(find.text('કાંઠો ખ'), findsWidgets);
    expect(find.text('ડુંગર ગ'), findsNothing);
    await tester.tap(find.text(l10n.plFilterAnyMonth));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ગામ ઘ');
    await tester.pumpAndSettle();
    expect(find.text('તળાવ ઘ'), findsOneWidget);
    expect(find.text('કાંઠો ખ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the quiz runs to a score', (WidgetTester tester) async {
    await show(tester, PlacesQuizScreen(random: math.Random(3)));
    for (int i = 0; i < 5; i++) {
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.herQuizNext));
      await tester.pumpAndSettle();
    }
    expect(find.text(l10n.plQuizDone), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a place page shows its facts, best months and nearby places', (
    WidgetTester tester,
  ) async {
    final CultureItem item = ContentMappers.culture('city-a', <String, Object?>{
      'title': <String, String>{'gu': 'નગર ક', 'en': 'Town K'},
      'category': 'places',
      'status': 'verified',
      'about': <String, String>{'gu': 'એક નગર.'},
      'plKind': 'city',
      'plDistrict': <String, String>{'gu': 'જિલ્લો ક'},
      'plRegion': 'saurashtra',
      'plLat': 23.0,
      'plLng': 72.5,
      'plMonths': <int>[12, 1],
      'plHeight': 120,
      'plThings': <Map<String, String>>[
        <String, String>{'gu': 'બજાર'},
      ],
      'plFacts': <Map<String, String>>[
        <String, String>{'gu': 'જૂનું નગર'},
      ],
    })!;
    await show(tester, Scaffold(body: CultureDetailView(item: item)));
    expect(find.text(l10n.plFactsTitle), findsOneWidget);
    expect(find.text(l10n.plBestNowYes), findsOneWidget);
    expect(find.text(l10n.plThingsTitle), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.plNearby), 400);
    expect(find.text('કાંઠો ખ'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
