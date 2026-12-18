import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/application/culture_providers.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/food/application/food_diary.dart';
import 'package:gujarat_safar/features/food/application/food_providers.dart';
import 'package:gujarat_safar/features/food/domain/food.dart';
import 'package:gujarat_safar/features/food/presentation/cook_screen.dart';
import 'package:gujarat_safar/features/food/presentation/food_screen.dart';
import 'package:gujarat_safar/features/food/presentation/thali_builder.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/festival_event.dart';
import 'package:gujarat_safar/models/food_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Made-up test data only: one dish for every shape, so each is drawn.
final List<Food> _foods = <Food>[
  for (final FoodLook look in FoodLook.values)
    Food(
      featured: look.index < 3,
      item: CultureItem(
        id: look.name,
        title: LocalizedText(gu: 'વાનગી ${look.index}'),
        status: VerificationStatus.verified,
        category: CultureCategory.food,
        about: const LocalizedText(gu: 'પરિચય'),
        food: FoodInfo(
          type: FoodType.values[look.index % FoodType.values.length],
          look: look,
          colour: FoodColour.values[look.index % FoodColour.values.length],
          tastes: FoodTaste.values,
          method: FoodMethod.steamed,
          region: look.index.isEven ? Region.kutch : null,
          season: look.index == 0 ? FoodSeason.winter : null,
          diet: look.index == 1 ? FoodDiet.nonVeg : FoodDiet.veg,
          serves: look.index.isEven ? 4 : null,
          ingredients: <Ingredient>[
            Ingredient(
              const LocalizedText(gu: 'લોટ'),
              qty: look.index.isEven ? 1.5 : null,
              unit: FoodUnit.cup,
            ),
            const Ingredient(LocalizedText(gu: 'ગોળ')),
          ],
          cookSteps: const <LocalizedText>[
            LocalizedText(gu: 'પહેલું પગલું'),
            LocalizedText(gu: 'બીજું પગલું'),
          ],
          servedWith: const <LocalizedText>[LocalizedText(gu: 'છાશ')],
        ),
      ),
    ),
];

class _Foods implements FoodsRepository {
  const _Foods(this.list, {this.fail = false});
  final List<Food> list;
  final bool fail;
  @override
  Future<List<Food>> loadAll() async =>
      fail ? throw StateError('offline') : list;
}

void main() {
  final AppLocalizationsGu l10n = AppLocalizationsGu();

  Future<ProviderContainer> show(
    WidgetTester tester,
    Widget screen, {
    FoodsRepository? foods,
    bool still = true,
    double scale = 1,
    Size size = const Size(400, 2400),
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final Widget scope = ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        foodsRepositoryProvider.overrideWithValue(foods ?? _Foods(_foods)),
        todayProvider.overrideWithValue(DateTime(2026, 12, 17)),
        upcomingEventsProvider.overrideWith((_) async => <FestivalEvent>[]),
        cultureItemProvider.overrideWith(
          (_, String id) async => <CultureItem>[
            for (final Food f in _foods)
              if (f.id == id) f.item,
          ].firstOrNull,
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: still,
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        ),
        routerConfig: GoRouter(
          routes: <RouteBase>[
            GoRoute(path: '/', builder: (_, _) => screen),
            GoRoute(
              path: AppRoutes.foodCookRoute,
              builder: (_, GoRouterState s) =>
                  CookScreen(foodId: s.pathParameters['id']!),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(scope);
    if (still) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  }

  testWidgets('lays, changes and clears a thali', (WidgetTester tester) async {
    final ProviderContainer c = await show(tester, const FoodScreen());
    await tester.tap(
      find.bySemanticsLabel(l10n.foodThaliPlace(l10n.foodSlotBread)),
    );
    await tester.pumpAndSettle();
    final Finder first = find.byType(ListTile).first;
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(c.read(thaliProvider).dishes, hasLength(1));
    expect(find.text(l10n.foodThaliCount(6, 1)), findsOneWidget);

    await tester.tap(find.text(l10n.foodThaliSurprise));
    await tester.pumpAndSettle();
    expect(c.read(thaliProvider).isFull, isTrue);
    expect(find.text(l10n.foodTipComplete), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.foodThaliClear));
    await tester.pumpAndSettle();
    expect(c.read(thaliProvider).isEmpty, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('searching and choosing a region narrow the list', (
    WidgetTester tester,
  ) async {
    await show(tester, const FoodScreen(), size: const Size(400, 6000));
    await tester.enterText(find.byType(TextField), 'કંઈ નહીં');
    await tester.pumpAndSettle();
    expect(find.text(l10n.foodNoMatch), findsOneWidget);
    await tester.tap(find.text(l10n.danceClearFilters));
    await tester.pumpAndSettle();
    expect(find.text(l10n.foodNoMatch), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(find.text(l10n.foodTypeShaak), findsWidgets);
  });

  testWidgets('animations run and stop cleanly', (WidgetTester tester) async {
    await show(tester, const FoodScreen(), still: false);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(ThaliBuilder), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screen with large text has no overflow', (
    WidgetTester tester,
  ) async {
    await show(
      tester,
      const FoodScreen(),
      scale: 2,
      size: const Size(320, 9000),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('says so when there are no dishes, or no network', (
    WidgetTester tester,
  ) async {
    await show(tester, const FoodScreen(), foods: const _Foods(<Food>[]));
    expect(find.text(l10n.foodEmptyTitle), findsOneWidget);
    expect(find.byType(ThaliBuilder), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await show(
      tester,
      const FoodScreen(),
      foods: const _Foods(<Food>[], fail: true),
    );
    expect(find.text(l10n.homeLoadError), findsOneWidget);
  });

  testWidgets('a dish page marks, ticks and opens the cook-along', (
    WidgetTester tester,
  ) async {
    final ProviderContainer c = await show(
      tester,
      CultureDetailView(item: _foods.first.item),
      size: const Size(400, 3600),
    );
    await tester.tap(find.text(l10n.foodTastedMark));
    await tester.pumpAndSettle();
    expect(find.text(l10n.foodTasted), findsOneWidget);
    await tester.tap(find.text('લોટ'));
    await tester.pumpAndSettle();
    expect(c.read(gatheredProvider(_foods.first.id)), <int>{0});
    // Measured for 4; cooking for 3 takes three quarters.
    expect(find.text('1½ ${l10n.foodUnitCup}'), findsOneWidget);
    expect(find.text(l10n.foodToTaste), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.foodFewer));
    await tester.pumpAndSettle();
    expect(find.text(l10n.foodPeople(3)), findsOneWidget);
    expect(find.text('1⅛ ${l10n.foodUnitCup}'), findsOneWidget);

    await tester.tap(find.text(l10n.foodCookAlong));
    await tester.pumpAndSettle();
    expect(find.text(l10n.foodCookGather), findsOneWidget);
    // What was ticked and chosen on the page holds here too.
    expect(find.text('1⅛ ${l10n.foodUnitCup}'), findsOneWidget);
    expect(c.read(gatheredProvider(_foods.first.id)), <int>{0});
  });

  testWidgets('cooks step by step to the end', (WidgetTester tester) async {
    final String id = _foods.first.id;
    final ProviderContainer c = await show(
      tester,
      CookScreen(foodId: id),
      size: const Size(400, 800),
    );
    await tester.tap(find.byTooltip(l10n.foodTimerStart));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byTooltip(l10n.foodTimerStop), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.foodTimerStop));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.foodCookStart));
    await tester.pumpAndSettle();
    expect(find.text('પહેલું પગલું'), findsOneWidget);
    await tester.tap(find.text(l10n.foodCookNext));
    await tester.pumpAndSettle();
    expect(find.text(l10n.foodCookStep(2, 2)), findsOneWidget);
    await tester.tap(find.text(l10n.foodCookDone));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.foodCookMark));
    await tester.pumpAndSettle();
    expect(c.read(foodDiaryProvider).has(FoodMark.cooked, id), isTrue);
    expect(c.read(foodDiaryProvider).has(FoodMark.tasted, id), isTrue);
  });

  testWidgets('a dish without a method says so', (WidgetTester tester) async {
    await show(tester, const CookScreen(foodId: 'missing'));
    expect(find.text(l10n.foodCookNone), findsOneWidget);
  });
}
