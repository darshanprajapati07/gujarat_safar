import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/widgets/gs_textile_background.dart';
import 'package:gujarat_safar/features/local_products/application/local_products_providers.dart';
import 'package:gujarat_safar/features/local_products/domain/local_products.dart';
import 'package:gujarat_safar/features/shop/application/shop_providers.dart';
import 'package:gujarat_safar/features/shop/domain/bazaar.dart';
import 'package:gujarat_safar/features/shop/presentation/shop_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/local_product_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only; not real makers, crafts or prices.
LpEntry _craft(String id, LpKind kind, Region region, {int? gi}) => LpEntry(
  item: CultureItem(
    id: id,
    category: CultureCategory.localProducts,
    status: VerificationStatus.verified,
    title: LocalizedText(gu: 'CRAFT $id', en: 'CRAFT $id'),
    localProduct: LocalProductInfo(kind: kind, region: region, giNo: gi),
  ),
);

ProductItem _p(String id, String craft, int price, {int? stock}) => ProductItem(
  id: id,
  name: LocalizedText(gu: 'ITEM $id', en: 'ITEM $id'),
  priceInr: price,
  stock: stock,
  sellable: true,
  artisan: const FeaturedItem(
    id: 'maker-x',
    title: LocalizedText(gu: 'MAKER', en: 'MAKER'),
  ),
  craft: FeaturedItem(
    id: craft,
    title: LocalizedText(gu: 'CRAFT $craft', en: 'CRAFT $craft'),
  ),
);

final List<LpEntry> _crafts = <LpEntry>[
  _craft('weave', LpKind.weave, Region.kutch, gi: 1),
  _craft('wood', LpKind.wood, Region.saurashtra),
];
final Map<String, LpEntry> _byId = <String, LpEntry>{
  for (final LpEntry e in _crafts) e.id: e,
};
final List<ProductItem> _items = <ProductItem>[
  _p('chair', 'wood', 4200),
  _p('stool', 'wood', 1800, stock: 0),
  _p('sari', 'weave', 9000),
];

class _Lp implements LocalProductsRepository {
  @override
  Future<List<LpEntry>> loadAll() async => _crafts;
}

Future<void> _pump(
  WidgetTester tester,
  List<ProductItem> items, {
  String? craftId,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        shopListingsProvider.overrideWith((ref) async => items),
        localProductsRepositoryProvider.overrideWithValue(_Lp()),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: GoRouter(
          routes: <RouteBase>[
            GoRoute(
              path: '/',
              builder: (_, _) => ShopScreen(craftId: craftId),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  await _settle(tester);
}

/// The haat scene loops, so pumpAndSettle would never end.
Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('applyBazaar', () {
    test('sort by price both ways; in-stock first by default', () {
      List<String> ids(BazaarFilter f) => <String>[
        for (final ProductItem p in applyBazaar(_items, f, _byId)) p.id,
      ];
      expect(ids(const BazaarFilter(sort: BazaarSort.priceLow)), <String>[
        'stool',
        'chair',
        'sari',
      ]);
      expect(ids(const BazaarFilter(sort: BazaarSort.priceHigh)), <String>[
        'sari',
        'chair',
        'stool',
      ]);
      expect(ids(const BazaarFilter()).last, 'stool');
    });

    test('filters: kind, craft, price, region, stock, GI, search', () {
      int n(BazaarFilter f) => applyBazaar(_items, f, _byId).length;
      expect(n(const BazaarFilter(kind: LpKind.wood)), 2);
      expect(n(const BazaarFilter(craftId: 'weave')), 1);
      expect(n(const BazaarFilter(minPrice: 2000, maxPrice: 5000)), 1);
      expect(n(const BazaarFilter(regions: <Region>{Region.kutch})), 1);
      expect(n(const BazaarFilter(inStockOnly: true)), 2);
      expect(n(const BazaarFilter(giOnly: true)), 1);
      expect(n(const BazaarFilter(query: 'chair')), 1);
      expect(n(const BazaarFilter(query: 'craft wood')), 2);
      expect(const BazaarFilter(giOnly: true, inStockOnly: true).sheetCount, 2);
    });

    test('items without a price never reach the bazaar', () {
      const ProductItem free = ProductItem(
        id: 'x',
        name: LocalizedText(gu: 'X', en: 'X'),
      );
      expect(
        applyBazaar(<ProductItem>[free], const BazaarFilter(), _byId),
        isEmpty,
      );
    });
  });

  testWidgets('no items yet: a light page that says so, not a black one', (
    tester,
  ) async {
    await _pump(tester, const <ProductItem>[]);
    expect(find.byType(GSTextileBackground), findsOneWidget);
    expect(find.text('The stalls are being set up'), findsOneWidget);
    expect(find.text('Shop by craft'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a grid of items; tapping a craft narrows it; sort works', (
    tester,
  ) async {
    await _pump(tester, _items);
    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('ITEM chair'), findsOneWidget);
    await tester.tap(find.text('Woodwork').first);
    await _settle(tester);
    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('ITEM sari'), findsNothing);
    await tester.tap(find.text('Sort'));
    await _settle(tester);
    await tester.tap(find.text('Price: high to low'));
    await _settle(tester);
    // High to low: the chair (4,200) before the stool (1,800).
    expect(
      tester.getTopLeft(find.text('ITEM chair')).dx <
          tester.getTopLeft(find.text('ITEM stool')).dx,
      isTrue,
    );
    await tester.tap(find.text('Sort'));
    await _settle(tester);
    await tester.tap(find.text('Price: low to high'));
    await _settle(tester);
    expect(
      tester.getTopLeft(find.text('ITEM stool')).dx <
          tester.getTopLeft(find.text('ITEM chair')).dx,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('opened from a craft page: only that craft, removable', (
    tester,
  ) async {
    await _pump(tester, _items, craftId: 'weave');
    expect(find.text('1 item'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete').first);
    await _settle(tester);
    expect(find.text('3 items'), findsOneWidget);
  });

  testWidgets('filter sheet: in stock only', (tester) async {
    await _pump(tester, _items);
    await tester.tap(find.text('Filter'));
    await _settle(tester);
    await tester.ensureVisible(find.text('In stock only'));
    await tester.pump();
    await tester.tap(find.text('In stock only'));
    await _settle(tester);
    expect(find.text('Show results · 2 items'), findsOneWidget);
    await tester.ensureVisible(find.textContaining('Show results'));
    await tester.tap(find.textContaining('Show results'));
    await _settle(tester);
    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('ITEM stool'), findsNothing);
  });
}
