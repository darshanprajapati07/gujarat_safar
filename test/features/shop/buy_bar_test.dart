import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/shop/presentation/buy_bar.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only; not real makers or prices.

ProductItem _p(String id, String maker, int price) => ProductItem(
  id: id,
  name: LocalizedText(gu: 'TEST $id', en: 'TEST $id'),
  priceInr: price,
  sellable: true,
  artisan: FeaturedItem(
    id: maker,
    title: LocalizedText(gu: maker, en: maker),
  ),
);

Future<GoRouter> _pump(WidgetTester tester, List<ProductItem> items) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: ProductBuyBar(product: items.first),
        ),
      ),
      GoRoute(
        path: '/suggest',
        builder: (_, GoRouterState s) =>
            Scaffold(body: Text('SUGGEST ${s.uri.queryParameters['text']}')),
      ),
      GoRoute(
        path: '/checkout/:seller',
        builder: (_, GoRouterState s) =>
            Text('CHECKOUT ${s.pathParameters['seller']}'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('one maker: price, add to cart, then buy now goes to checkout', (
    tester,
  ) async {
    await _pump(tester, <ProductItem>[_p('a', 'maker-one', 850)]);
    expect(find.text('₹850'), findsOneWidget);
    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();
    expect(find.text('Go to cart'), findsWidgets);
    await tester.tap(find.text('Buy now'));
    await tester.pumpAndSettle();
    expect(find.text('CHECKOUT maker-one'), findsOneWidget);
  });

  test('maker\'s shop link comes from the first source with a web address', () {
    const ProductItem p = ProductItem(
      id: 'x',
      name: LocalizedText(gu: 'TEST', en: 'TEST'),
      priceInr: 500,
      references: <String>[
        'Book, page 3',
        'Shop - https://shop.example.org/products/x',
      ],
    );
    expect(p.canBuy, isFalse);
    expect(p.shopUrl.toString(), 'https://shop.example.org/products/x');
    expect(p.buyElsewhere, isTrue);
    expect(
      const ProductItem(
        id: 'y',
        name: LocalizedText(gu: 'TEST', en: 'TEST'),
        priceInr: 500,
      ).buyElsewhere,
      isFalse,
    );
  });

  testWidgets('not sold in the app: price and a button to the maker\'s shop', (
    tester,
  ) async {
    await _pump(tester, <ProductItem>[
      const ProductItem(
        id: 'z',
        name: LocalizedText(gu: 'TEST', en: 'TEST'),
        priceInr: 1495,
        references: <String>['Shop - https://shop.example.org/products/z'],
      ),
    ]);
    expect(find.text('₹1,495'), findsOneWidget);
    expect(find.text("Buy on maker's shop"), findsOneWidget);
    expect(find.text('Add to cart'), findsNothing);
    expect(find.text('Buy now'), findsNothing);
  });
}
