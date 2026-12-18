import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/food/application/food_providers.dart';
import 'package:gujarat_safar/features/food/application/stall_providers.dart';
import 'package:gujarat_safar/features/food/domain/food.dart';
import 'package:gujarat_safar/features/food/domain/measure.dart';
import 'package:gujarat_safar/features/food/domain/stall.dart';
import 'package:gujarat_safar/features/food/presentation/stall_screen.dart';
import 'package:gujarat_safar/features/food/presentation/stalls_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/food_info.dart';
import 'package:gujarat_safar/models/food_stall.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Made-up test data only: these are not real shops.
const LocalizedText _cityA = LocalizedText(gu: 'નગર એ', en: 'Town A');
const LocalizedText _cityB = LocalizedText(gu: 'નગર બી', en: 'Town B');

const List<FoodStall> _stalls = <FoodStall>[
  FoodStall(
    id: 'one',
    name: LocalizedText(gu: 'પહેલી દુકાન', en: 'First Shop'),
    status: VerificationStatus.verified,
    city: _cityA,
    famousFor: LocalizedText(gu: 'ખમણ', en: 'Khaman'),
    dishes: <FeaturedItem>[
      FeaturedItem(
        id: 'khaman',
        title: LocalizedText(gu: 'ખમણ'),
      ),
    ],
    address: LocalizedText(gu: 'મુખ્ય બજાર', en: 'Main bazaar'),
    mapQuery: 'First Shop Town A',
    founder: LocalizedText(gu: 'સ્થાપક', en: 'Founder'),
    since: 1950,
  ),
  FoodStall(
    id: 'two',
    name: LocalizedText(gu: 'બીજી દુકાન', en: 'Second Shop'),
    status: VerificationStatus.verified,
    featured: true,
    city: _cityA,
    famousFor: LocalizedText(gu: 'ફાફડા', en: 'Fafda'),
    since: 1990,
  ),
  FoodStall(
    id: 'three',
    name: LocalizedText(gu: 'ત્રીજી લારી', en: 'Third Stall'),
    status: VerificationStatus.verified,
    city: _cityB,
    famousFor: LocalizedText(gu: 'લોચો', en: 'Locho'),
  ),
];

class _Stalls implements StallsRepository {
  const _Stalls(this.list);
  final List<FoodStall> list;
  @override
  Future<List<FoodStall>> loadAll() async => list;
  @override
  Future<FoodStall?> load(String id) async =>
      list.where((FoodStall s) => s.id == id).firstOrNull;
}

class _NoFoods implements FoodsRepository {
  const _NoFoods();
  @override
  Future<List<Food>> loadAll() async => const <Food>[];
}

void main() {
  final AppLocalizationsGu l10n = AppLocalizationsGu();

  group('amounts read the way a cook says them', () {
    test('fractions', () {
      expect(formatQuantity(1.5), '1½');
      expect(formatQuantity(0.33), '⅓');
      expect(formatQuantity(2), '2');
      expect(formatQuantity(0.95), '1');
      expect(formatQuantity(1.125), '1⅛');
      // A pinch never rounds away to nothing.
      expect(formatQuantity(0.01), '⅛');
    });

    test('units move to the one a cook would use', () {
      expect(amountOf(1500, FoodUnit.g), ('1½', FoodUnit.kg));
      expect(amountOf(0.5, FoodUnit.kg), ('500', FoodUnit.g));
      expect(amountOf(133, FoodUnit.g), ('135', FoodUnit.g));
      expect(amountOf(12, FoodUnit.g), ('12', FoodUnit.g));
      expect(amountOf(6, FoodUnit.tsp), ('2', FoodUnit.tbsp));
      expect(amountOf(2000, FoodUnit.ml), ('2', FoodUnit.l));
      expect(amountOf(0.75, FoodUnit.cup), ('¾', FoodUnit.cup));
    });
  });

  group('stall lists', () {
    test('featured first, then the oldest', () {
      expect(sortStalls(_stalls).map((FoodStall s) => s.id), <String>[
        'two',
        'one',
        'three',
      ]);
    });

    test('grouped by city, the busiest city first', () {
      final Map<String?, List<FoodStall>> by = stallsByCity(_stalls);
      expect(by.keys, <String?>[_cityA.gu, _cityB.gu]);
      expect(by[_cityA.gu], hasLength(2));
    });

    test('a filter narrows by city, dish and words', () {
      expect(_stalls.where(StallFilter(city: _cityB.gu).matches), hasLength(1));
      expect(
        _stalls.where(const StallFilter(dishId: 'khaman').matches).single.id,
        'one',
      );
      expect(
        _stalls.where(const StallFilter(words: 'locho').matches).single.id,
        'three',
      );
      expect(const StallFilter().isEmpty, isTrue);
    });
  });

  Future<void> show(WidgetTester tester, Widget screen) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          stallsRepositoryProvider.overrideWithValue(const _Stalls(_stalls)),
          foodsRepositoryProvider.overrideWithValue(const _NoFoods()),
          todayProvider.overrideWithValue(DateTime(2026, 12, 18)),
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
                path: AppRoutes.stallRoute,
                builder: (_, GoRouterState s) =>
                    StallScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the list shows every stall and can be searched', (
    WidgetTester tester,
  ) async {
    await show(tester, const StallsScreen());
    expect(find.text('પહેલી દુકાન'), findsWidgets);
    expect(find.text('ત્રીજી લારી'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'કંઈ નહીં');
    await tester.pumpAndSettle();
    expect(find.text(l10n.stallsNoMatch), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a stall page shows its facts and opens from the list', (
    WidgetTester tester,
  ) async {
    await show(tester, const StallsScreen());
    await tester.tap(find.text('પહેલી દુકાન').first);
    await tester.pumpAndSettle();
    expect(find.text('મુખ્ય બજાર'), findsWidgets);
    expect(find.text('સ્થાપક'), findsWidgets);
    expect(find.textContaining('1950'), findsWidgets);
    expect(find.textContaining(l10n.stallYears(76)), findsWidgets);
    expect(find.text(l10n.stallDirections), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
