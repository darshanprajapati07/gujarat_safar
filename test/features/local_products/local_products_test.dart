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
import 'package:gujarat_safar/features/local_products/application/local_products_providers.dart';
import 'package:gujarat_safar/features/local_products/domain/local_products.dart';
import 'package:gujarat_safar/features/local_products/presentation/local_products_list_screen.dart';
import 'package:gujarat_safar/features/local_products/presentation/local_products_quiz_screen.dart';
import 'package:gujarat_safar/features/local_products/presentation/local_products_screen.dart';
import 'package:gujarat_safar/features/local_products/presentation/lp_presentation.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/local_product_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

LocalizedText _t(String s) => LocalizedText(gu: s, en: s);

LpEntry _p(
  String id,
  String gu, {
  LpKind kind = LpKind.weave,
  int? giNo,
  int? giYear,
  String? town,
  Region? region,
  List<int> months = const <int>[],
  List<String> facts = const <String>[],
  List<String> spot = const <String>[],
}) => LpEntry(
  item: CultureItem(
    id: id,
    title: _t(gu),
    category: CultureCategory.localProducts,
    status: VerificationStatus.verified,
    about: _t('$gu વિશે.'),
    localProduct: LocalProductInfo(
      kind: kind,
      giNo: giNo,
      giYear: giYear,
      town: town == null ? null : _t(town),
      region: region,
      months: months,
      facts: <LocalizedText>[for (final String f in facts) _t(f)],
      spot: <LocalizedText>[for (final String s in spot) _t(s)],
    ),
  ),
);

final List<LpEntry> _all = <LpEntry>[
  _p(
    'lp-patan-patola',
    'પાટણનાં પટોળાં',
    giNo: 232,
    giYear: 2013,
    town: 'પાટણ',
    region: Region.northGujarat,
    facts: <String>['બેવડું ઇકત'],
    spot: <String>['બંને બાજુ સરખી ભાત'],
  ),
  _p(
    'lp-gir-kesar',
    'ગીર કેસર કેરી',
    kind: LpKind.farm,
    giNo: 185,
    giYear: 2011,
    town: 'તાલાલા',
    region: Region.saurashtra,
    months: <int>[4, 5],
  ),
  _p(
    'lp-ajrakh',
    'અજરખ',
    kind: LpKind.print,
    giNo: 1050,
    giYear: 2024,
    town: 'અજરખપુર',
    region: Region.kutch,
  ),
  _p(
    'lp-khavda',
    'ખાવડાનાં વાસણ',
    kind: LpKind.clay,
    town: 'ખાવડા',
    region: Region.kutch,
  ),
  _p(
    'lp-kites',
    'પતંગ',
    kind: LpKind.paper,
    town: 'ખંભાત',
    region: Region.centralGujarat,
  ),
];

class _Repo implements LocalProductsRepository {
  const _Repo(this.all);

  final List<LpEntry> all;

  @override
  Future<List<LpEntry>> loadAll() async => all;
}

final AppLocalizations l10n = AppLocalizationsGu();

void main() {
  group('local products', () {
    test('GI first by year, then the rest by name', () {
      final List<LpEntry> s = sortProducts(_all);
      expect(s.take(3).map((LpEntry e) => e.id), <String>[
        'lp-gir-kesar',
        'lp-patan-patola',
        'lp-ajrakh',
      ]);
      expect(giProducts(_all), hasLength(3));
    });

    test('kinds, regions, season and search', () {
      expect(kindsPresent(_all), contains(LpKind.clay));
      expect(inRegion(_all, Region.kutch), hasLength(2));
      expect(inSeason(_all, 4).single.id, 'lp-gir-kesar');
      expect(inSeason(_all, 9), isEmpty);
      expect(lpMatches(_all.first, 'પાટણ'), isTrue);
      expect(lpMatches(_all.first, 'કચ્છ'), isFalse);
      expect(
        ofTheDay(5, DateTime(2026, 12, 19)),
        isNot(ofTheDay(5, DateTime(2026, 12, 20))),
      );
    });

    test('the quiz offers four different towns, the right one among them', () {
      expect(canTownQuiz(_all), isTrue);
      final List<TownQuestion> qs = townQuiz(_all, math.Random(2));
      expect(qs, hasLength(5));
      for (final TownQuestion q in qs) {
        expect(q.options.map((LocalizedText t) => t.gu).toSet(), hasLength(4));
        expect(q.options.map((LocalizedText t) => t.gu), contains(q.answer.gu));
      }
      expect(canTownQuiz(_all.take(3).toList()), isFalse);
    });

    test('the database maps to product details, bad values dropped', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'પટોળું'},
        'category': 'localProducts',
        'lpKind': 'weave',
        'lpGiNo': 232,
        'lpGiYear': 3000,
        'lpRegion': 'northGujarat',
        'lpMonths': <Object>[4, 13, 'x', 4],
        'lpSteps': <Map<String, String>>[
          <String, String>{'gu': 'બાંધવું'},
        ],
        'lpMotif': 'ikat',
      })!;
      final LocalProductInfo i = item.localProduct!;
      expect(i.kind, LpKind.weave);
      expect(i.giNo, 232);
      expect(i.giYear, isNull, reason: 'a year in the future');
      expect(i.months, <int>[4]);
      expect(i.steps.single.gu, 'બાંધવું');
      expect(i.motif, LpMotif.ikat);
      final CultureItem craft = ContentMappers.culture('y', <String, Object?>{
        'title': <String, String>{'gu': 'ભરત'},
        'category': 'crafts',
        'lpKind': 'weave',
      })!;
      expect(craft.localProduct, isNull);
    });

    test('every kind has a label, colour and picture', () {
      for (final LpKind k in LpKind.values) {
        expect(k.label(l10n), isNotEmpty);
        expect(k.motif, isA<LpMotif>());
      }
    });
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    List<LpEntry>? all,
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
          localProductsRepositoryProvider.overrideWithValue(_Repo(all ?? _all)),
          todayProvider.overrideWithValue(DateTime(2026, 4, 19)),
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
                path: AppRoutes.localProductsListRoute,
                builder: (_, GoRouterState s) => LocalProductsListScreen(
                  kind: LpKind.values
                      .asNameMap()[s.uri.queryParameters['kind']],
                  giOnly: s.uri.queryParameters['gi'] == '1',
                ),
              ),
              GoRoute(
                path: AppRoutes.localProductsQuiz,
                builder: (_, _) =>
                    LocalProductsQuizScreen(random: math.Random(3)),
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

  testWidgets('the page shows GI pride, the day\'s product, kinds and season', (
    WidgetTester tester,
  ) async {
    await show(tester, const LocalProductsScreen());
    expect(find.text(l10n.lpHeroTitle), findsOneWidget);
    expect(find.text(l10n.lpGiTitle), findsOneWidget);
    expect(find.text(l10n.lpDayTitle), findsOneWidget);
    expect(find.text(l10n.lpKindsTitle), findsOneWidget);
    expect(find.text(l10n.lpRegionsTitle), findsOneWidget);
    expect(find.text(l10n.lpSeasonTitle(monthShort(l10n, 4))), findsOneWidget);
    expect(find.text(l10n.lpSpotTitle), findsOneWidget);
    expect(find.text(l10n.lpQuizTitle), findsWidgets);
    // A kind tile opens its list.
    await tester.tap(find.text(l10n.lpKindClay).first);
    await tester.pumpAndSettle();
    expect(find.text('ખાવડાનાં વાસણ'), findsOneWidget);
    expect(find.text('અજરખ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with nothing published the page says so', (
    WidgetTester tester,
  ) async {
    await show(tester, const LocalProductsScreen(), all: const <LpEntry>[]);
    expect(find.text(l10n.lpEmptyTitle), findsOneWidget);
    expect(find.text(l10n.lpSuggestTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list filters to GI and searches', (
    WidgetTester tester,
  ) async {
    await show(tester, const LocalProductsListScreen());
    await tester.tap(find.text(l10n.lpOnlyGi));
    await tester.pumpAndSettle();
    expect(find.text('પતંગ'), findsNothing);
    expect(find.text('અજરખ'), findsOneWidget);
    await tester.tap(find.text(l10n.lpOnlyGi));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ખંભાત');
    await tester.pumpAndSettle();
    expect(find.text('પતંગ'), findsOneWidget);
    expect(find.text('અજરખ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the quiz runs to a score', (WidgetTester tester) async {
    await show(tester, LocalProductsQuizScreen(random: math.Random(3)));
    for (int i = 0; i < 5; i++) {
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.herQuizNext));
      await tester.pumpAndSettle();
    }
    expect(find.text(l10n.lpQuizDone), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a product page shows its facts, steps, checks and season', (
    WidgetTester tester,
  ) async {
    final CultureItem item = ContentMappers.culture(
      'lp-gir-kesar',
      <String, Object?>{
        'title': <String, String>{'gu': 'ગીર કેસર કેરી', 'en': 'Gir Kesar'},
        'category': 'localProducts',
        'status': 'verified',
        'about': <String, String>{'gu': 'કેસરી ગર.'},
        'lpKind': 'farm',
        'lpGiNo': 185,
        'lpGiYear': 2011,
        'lpGiHolder': <String, String>{'gu': 'ગુજરાત એગ્રો'},
        'lpRegion': 'kutch',
        'lpMonths': <int>[4, 5],
        'lpSteps': <Map<String, String>>[
          <String, String>{'gu': 'ચૂંટવું'},
        ],
        'lpSpot': <Map<String, String>>[
          <String, String>{'gu': 'કેસરી ગર'},
        ],
        'lpFacts': <Map<String, String>>[
          <String, String>{'gu': 'બે લાખ ટન'},
        ],
      },
    )!;
    await show(tester, Scaffold(body: CultureDetailView(item: item)));
    expect(find.text(l10n.herFactsTitle), findsOneWidget);
    expect(find.text(l10n.lpSteps), findsOneWidget);
    expect(find.text(l10n.lpSpotTitle), findsOneWidget);
    expect(find.text(l10n.lpFactSeason), findsWidgets);
    expect(find.text('ગુજરાત એગ્રો'), findsOneWidget);
    expect(find.text('બે લાખ ટન'), findsOneWidget);
    // More from Kutch, from the published list.
    await tester.dragUntilVisible(
      find.textContaining(l10n.lpSameRegion),
      find.byType(Scrollable).first,
      const Offset(0, -400),
    );
    expect(find.text('અજરખ'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
