import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/artisans/application/artisan_providers.dart';
import 'package:gujarat_safar/features/artisans/domain/artisan_repository.dart';
import 'package:gujarat_safar/features/crafts/application/crafts_providers.dart';
import 'package:gujarat_safar/features/crafts/domain/craft.dart';
import 'package:gujarat_safar/features/crafts/presentation/crafts_screen.dart';
import 'package:gujarat_safar/features/explore/application/explore_providers.dart';
import 'package:gujarat_safar/features/explore/domain/category_repository.dart';
import 'package:gujarat_safar/features/journey/application/journey_controller.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/artisan_item.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/paged_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Made-up test data only.
LocalizedText _t(String gu) => LocalizedText(gu: gu);
Craft _craft(
  String id,
  List<String> tags, {
  bool featured = false,
  int makers = 0,
}) => Craft(
  featured: featured,
  item: CultureItem(
    id: id,
    title: _t('હસ્તકલા $id'),
    category: CultureCategory.crafts,
    tags: <LocalizedText>[for (final String g in tags) _t(g)],
    makers: <FeaturedItem>[
      for (int i = 0; i < makers; i++)
        FeaturedItem(
          id: 'm$i',
          title: _t('કારીગર $i'),
          kind: FeaturedKind.artisan,
        ),
    ],
  ),
);

class _Crafts implements CraftsRepository {
  const _Crafts(this.list);
  final List<Craft> list;
  @override
  Future<List<Craft>> loadAll() async => list;
}

class _Artisans implements ArtisanRepository {
  const _Artisans(this.list);
  final List<ArtisanItem> list;
  @override
  Future<ArtisanItem?> load(String id) async => null;
  @override
  Future<List<ArtisanItem>> loadAll() async => list;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Products implements CategoryRepository {
  const _Products(this.list);
  final List<FeaturedItem> list;
  @override
  Future<PagedResult<FeaturedItem>> load(
    CultureCategory c, {
    Object? after,
  }) async => PagedResult<FeaturedItem>(items: list);
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  List<Craft> crafts, {
  List<ArtisanItem> artisans = const <ArtisanItem>[],
  List<FeaturedItem> products = const <FeaturedItem>[],
}) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences p = await SharedPreferences.getInstance();
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, _) => const CraftsScreen()),
      GoRoute(
        path: '/culture/:id',
        builder: (_, GoRouterState s) =>
            Text('CULTURE ${s.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/artisan/:id',
        builder: (_, GoRouterState s) =>
            Text('ARTISAN ${s.pathParameters['id']}'),
      ),
      GoRoute(
        path: AppRoutes.suggest,
        builder: (_, GoRouterState s) =>
            Text('SUGGEST ${s.uri.queryParameters['kind']}'),
      ),
      GoRoute(
        path: AppRoutes.passport,
        builder: (_, _) => const Text('PASSPORT'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(p),
        craftsRepositoryProvider.overrideWithValue(_Crafts(crafts)),
        artisanRepositoryProvider.overrideWithValue(_Artisans(artisans)),
        categoryRepositoryProvider.overrideWithValue(_Products(products)),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(CraftsScreen)));
}

void main() {
  test('tags: most used first, then by name; featured crafts first', () {
    final List<Craft> c = <Craft>[
      _craft('b', <String>['ભરતકામ', 'કચ્છ']),
      _craft('a', <String>['ભરતકામ']),
      _craft('z', <String>['છાપકામ'], featured: true),
    ];
    expect(craftTags(c).map((LocalizedText t) => t.gu).first, 'ભરતકામ');
    expect(sortCrafts(c).map((Craft x) => x.id), <String>['z', 'a', 'b']);
  });

  testWidgets('no crafts yet: explains, and offers to suggest one', (
    tester,
  ) async {
    await _pump(tester, const <Craft>[]);
    expect(find.text('હસ્તકલાની માહિતી ઉમેરાઈ રહી છે'), findsOneWidget);
    await tester.tap(find.text('હસ્તકલા સૂચવો'));
    await tester.pumpAndSettle();
    expect(find.text('SUGGEST tradition'), findsOneWidget);
  });

  testWidgets('counts, progress, filters, makers and products', (tester) async {
    final ProviderContainer c = await _pump(
      tester,
      <Craft>[
        _craft('a', <String>['ભરતકામ'], featured: true, makers: 1),
        _craft('b', <String>['છાપકામ']),
      ],
      artisans: <ArtisanItem>[
        ArtisanItem(id: 'm0', name: _t('ટેસ્ટ કારીગર'), craft: _t('ભરતકામ')),
        ArtisanItem(id: 'other', name: _t('બીજા કારીગર')),
      ],
      products: <FeaturedItem>[
        FeaturedItem(
          id: 'p1',
          title: _t('ટેસ્ટ ઉત્પાદન'),
          kind: FeaturedKind.product,
        ),
        FeaturedItem(
          id: 'c1',
          title: _t('સંસ્કૃતિ'),
          kind: FeaturedKind.culture,
        ),
      ],
    );
    expect(find.text('2 હસ્તકલા'), findsOneWidget);
    expect(find.text('1 કારીગર'), findsWidgets); // hero + card
    expect(find.text('1 ઉત્પાદન'), findsOneWidget);
    expect(
      find.text('હસ્તકલા ખોલો અને તમારા પાસપોર્ટમાં સિક્કો મેળવો'),
      findsOneWidget,
    );

    // Only the linked artisan is a "maker"; only products are for sale.
    expect(find.text('ટેસ્ટ કારીગર'), findsOneWidget);
    expect(find.text('બીજા કારીગર'), findsNothing);
    expect(find.text('ટેસ્ટ ઉત્પાદન'), findsOneWidget);
    expect(find.text('સંસ્કૃતિ'), findsNothing);

    // Filter by tag.
    expect(find.text('હસ્તકલા b'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'ભરતકામ'));
    await tester.pumpAndSettle();
    expect(find.text('હસ્તકલા b'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'બધું'));
    await tester.pumpAndSettle();
    expect(find.text('હસ્તકલા b'), findsOneWidget);

    // Opening one counts as discovered.
    await c.read(journeyProvider.notifier).record(JourneyKind.culture, 'b');
    await tester.pumpAndSettle();
    expect(find.text('તમે 2માંથી 1 હસ્તકલા શોધી'), findsOneWidget);

    await tester.tap(find.text('હસ્તકલા b'));
    await tester.pumpAndSettle();
    expect(find.text('CULTURE b'), findsOneWidget);
  });

  testWidgets('one craft: shown once, as the spotlight', (tester) async {
    await _pump(tester, <Craft>[
      _craft('a', <String>['ભરતકામ', 'કચ્છ']),
    ]);
    expect(find.text('હસ્તકલા a'), findsOneWidget);
    expect(find.text('બધી હસ્તકલા'), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
  });
}
