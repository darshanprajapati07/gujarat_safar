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
import 'package:gujarat_safar/features/heritage/domain/heritage.dart';
import 'package:gujarat_safar/features/heritage/presentation/heritage_list_screen.dart';
import 'package:gujarat_safar/features/heritage/presentation/heritage_quiz_screen.dart';
import 'package:gujarat_safar/features/heritage/presentation/heritage_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/heritage_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

HerEntry _site(
  String id,
  String gu, {
  HerKind kind = HerKind.temple,
  HerEra era = HerEra.solanki,
  HerStatus? status,
  int? statusYear,
  int? year,
  String? city,
  Region? region,
  double? lat,
  double? lng,
  List<String> facts = const <String>[],
}) => HerEntry(
  item: CultureItem(
    id: id,
    title: LocalizedText(gu: gu, en: gu),
    category: CultureCategory.heritage,
    status: VerificationStatus.verified,
    heritage: HeritageInfo(
      kind: kind,
      era: era,
      status: status,
      statusYear: statusYear,
      builtYear: year,
      city: city == null ? null : LocalizedText(gu: city, en: city),
      region: region,
      lat: lat,
      lng: lng,
      facts: <LocalizedText>[
        for (final String f in facts) LocalizedText(gu: f),
      ],
    ),
  ),
);

final List<HerEntry> _all = <HerEntry>[
  _site(
    'rani-ki-vav',
    'રાણકી વાવ',
    kind: HerKind.stepwell,
    status: HerStatus.unesco,
    statusYear: 2014,
    city: 'પાટણ',
    region: Region.northGujarat,
    lat: 23.8589,
    lng: 72.1016,
    facts: <String>['સાત માળ'],
  ),
  _site(
    'modhera',
    'સૂર્યમંદિર',
    year: 1026,
    city: 'મોઢેરા',
    region: Region.northGujarat,
    lat: 23.5835,
    lng: 72.1330,
    status: HerStatus.unescoTentative,
  ),
  _site(
    'lothal',
    'લોથલ',
    kind: HerKind.archaeological,
    era: HerEra.harappan,
    city: 'લોથલ',
    region: Region.centralGujarat,
    lat: 22.5219,
    lng: 72.2493,
  ),
  _site(
    'champaner',
    'ચાંપાનેર',
    kind: HerKind.oldCity,
    era: HerEra.sultanate,
    status: HerStatus.unesco,
    statusYear: 2004,
    city: 'ચાંપાનેર',
    region: Region.eastGujarat,
    lat: 22.4855,
    lng: 73.5352,
  ),
  _site(
    'sabarmati',
    'સાબરમતી આશ્રમ',
    kind: HerKind.memorial,
    era: HerEra.princely,
    year: 1917,
    city: 'અમદાવાદ',
    region: Region.centralGujarat,
    facts: <String>['દાંડીકૂચ અહીંથી'],
  ),
  _site(
    'uparkot',
    'ઉપરકોટ',
    kind: HerKind.fort,
    era: HerEra.ancient,
    city: 'જૂનાગઢ',
    region: Region.saurashtra,
  ),
];

class _Repo implements HeritageRepository {
  const _Repo(this.all);
  final List<HerEntry> all;
  @override
  Future<List<HerEntry>> loadAll() async => all;
}

void main() {
  final AppLocalizations l10n = AppLocalizationsGu();

  group('heritage', () {
    test('oldest age first, then by year', () {
      final List<String> ids = sortByAge(_all)
          .map((HerEntry e) => e.id)
          .toList();
      expect(ids.first, 'lothal');
      expect(ids.indexOf('uparkot'), 1);
      expect(
        ids.indexOf('modhera'),
        lessThan(ids.indexOf('rani-ki-vav')),
        reason: 'a known year first',
      );
      expect(ids.last, 'sabarmati');
    });

    test('World Heritage by year listed; tentative is not World Heritage', () {
      expect(worldHeritage(_all).map((HerEntry e) => e.id), <String>[
        'champaner',
        'rani-ki-vav',
      ]);
    });

    test('search finds by town; facts rotate by day', () {
      expect(herMatches(_all[4], 'અમદાવાદ'), isTrue);
      expect(herMatches(_all[4], 'પાટણ'), isFalse);
      final List<HerFact> f = allFacts(_all);
      expect(f, hasLength(2));
      expect(
        factOfDay(2, DateTime(2026, 12, 19)),
        isNot(factOfDay(2, DateTime(2026, 12, 20))),
      );
    });

    test(
      'nearby: Modhera is about 30 km from Rani ki Vav, Champaner is far',
      () {
        final List<(HerEntry, double)> n = nearby(_all, _all.first);
        expect(n.first.$1.id, 'modhera');
        expect(n.first.$2, inInclusiveRange(25, 40));
        expect(
          n.map(((HerEntry, double) x) => x.$1.id),
          isNot(contains('champaner')),
        );
        expect(
          nearby(_all, _all[4]),
          isEmpty,
          reason: 'no point, no neighbours',
        );
      },
    );

    test('the quiz offers four different towns, the right one among them', () {
      expect(canCityQuiz(_all), isTrue);
      final List<CityQuestion> qs = cityQuiz(_all, math.Random(2));
      expect(qs, hasLength(6));
      for (final CityQuestion q in qs) {
        expect(q.options.map((LocalizedText t) => t.gu).toSet(), hasLength(4));
        expect(q.options.map((LocalizedText t) => t.gu), contains(q.answer.gu));
      }
    });

    test('age in years from the build year', () {
      expect(_all[1].ageIn(2026), 1000);
      expect(_all[0].ageIn(2026), isNull);
    });
  });

  group('the database maps to heritage', () {
    test('fields are read, bad values dropped', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'વાવ'},
        'category': 'heritage',
        'herKind': 'stepwell',
        'herEra': 'solanki',
        'herStatus': 'unesco',
        'herStatusYear': 2014,
        'herBuiltYear': 3000,
        'herRegion': 'northGujarat',
        'herLat': 23.85,
        'herLng': 'oops',
        'herFeatures': <Map<String, String>>[
          <String, String>{'gu': 'શિલ્પો'},
        ],
        'herMotif': 'stepwell',
      })!;
      final HeritageInfo i = item.heritage!;
      expect(i.kind, HerKind.stepwell);
      expect(i.era, HerEra.solanki);
      expect(i.status, HerStatus.unesco);
      expect(i.statusYear, 2014);
      expect(i.builtYear, isNull, reason: 'a year in the future');
      expect(i.region, Region.northGujarat);
      expect(i.lat, isNull, reason: 'half a point is no point');
      expect(i.features.single.gu, 'શિલ્પો');
      expect(item.isVisitable, isTrue);
    });

    test('only heritage gets heritage details', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'crafts',
        'herKind': 'fort',
      })!;
      expect(item.heritage, isNull);
      expect(item.isVisitable, isFalse);
    });
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    List<HerEntry>? all,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(400, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          heritageRepositoryProvider.overrideWithValue(_Repo(all ?? _all)),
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
                path: AppRoutes.heritageListRoute,
                builder: (_, GoRouterState s) => HeritageListScreen(
                  kind: HerKind.values
                      .asNameMap()[s.uri.queryParameters['kind']],
                ),
              ),
              GoRoute(
                path: AppRoutes.heritageQuiz,
                builder: (_, _) => HeritageQuizScreen(random: math.Random(3)),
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
    'the page shows World Heritage, a fact, kinds, ages and the map',
    (WidgetTester tester) async {
      await show(tester, const HeritageScreen());
      expect(find.text(l10n.herHeroTitle), findsOneWidget);
      expect(find.text(l10n.herUnescoTitle), findsOneWidget);
      expect(find.text(l10n.herFactTitle), findsOneWidget);
      expect(find.text(l10n.herKindsTitle), findsOneWidget);
      expect(find.text(l10n.herTimeTitle), findsOneWidget);
      expect(find.text(l10n.herMapTitle), findsOneWidget);
      expect(find.text(l10n.herStatusUnescoTentative), findsOneWidget);
      // The oldest age is open first; another opens on a tap.
      expect(find.textContaining(l10n.herEraYearsHarappan), findsOneWidget);
      await tester.tap(find.text(l10n.herEraSultanate).first);
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.herEraYearsSultanate), findsOneWidget);
      // A kind tile opens its list.
      await tester.tap(find.text(l10n.herKindStepwell).first);
      await tester.pumpAndSettle();
      expect(find.text('રાણકી વાવ'), findsOneWidget);
      expect(find.text('લોથલ'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('with nothing published the page says so', (
    WidgetTester tester,
  ) async {
    await show(tester, const HeritageScreen(), all: const <HerEntry>[]);
    expect(find.text(l10n.herEmptyTitle), findsOneWidget);
    expect(find.text(l10n.herSuggestTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list groups, filters and searches', (
    WidgetTester tester,
  ) async {
    await show(tester, const HeritageListScreen());
    expect(find.textContaining(l10n.herEraHarappan), findsWidgets);
    await tester.tap(find.text(l10n.herOnlyUnesco));
    await tester.pumpAndSettle();
    expect(find.text('લોથલ'), findsNothing);
    expect(find.text('ચાંપાનેર'), findsWidgets);
    await tester.tap(find.text(l10n.herOnlyUnesco));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'જૂનાગઢ');
    await tester.pumpAndSettle();
    expect(find.text('ઉપરકોટ'), findsOneWidget);
    expect(find.text('લોથલ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the quiz runs to a score', (WidgetTester tester) async {
    await show(tester, HeritageQuizScreen(random: math.Random(3)));
    for (int i = 0; i < 6; i++) {
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.herQuizNext));
      await tester.pumpAndSettle();
    }
    expect(find.text(l10n.herQuizDone), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a site page shows its facts, visit card and nearby sites', (
    WidgetTester tester,
  ) async {
    final CultureItem item = ContentMappers.culture(
      'rani-ki-vav',
      <String, Object?>{
        'title': <String, String>{'gu': 'રાણકી વાવ', 'en': 'Rani ki Vav'},
        'category': 'heritage',
        'status': 'verified',
        'about': <String, String>{'gu': 'પાટણની વાવ.'},
        'herKind': 'stepwell',
        'herEra': 'solanki',
        'herStatus': 'unesco',
        'herStatusYear': 2014,
        'herCity': <String, String>{'gu': 'પાટણ'},
        'herLat': 23.8589,
        'herLng': 72.1016,
        'herFeatures': <Map<String, String>>[
          <String, String>{'gu': 'શિલ્પો'},
        ],
        'herStories': <Map<String, String>>[
          <String, String>{'gu': 'રાણીની વાત'},
        ],
        'timings': <String, String>{'gu': 'સવારે ૮'},
      },
    )!;
    await show(tester, Scaffold(body: CultureDetailView(item: item)));
    expect(find.text(l10n.herFactsTitle), findsOneWidget);
    expect(find.text(l10n.herFeatures), findsOneWidget);
    expect(find.text(l10n.herStories), findsOneWidget);
    expect(find.text(l10n.placeTimings), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.herNearby), 400);
    expect(find.text('સૂર્યમંદિર'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
