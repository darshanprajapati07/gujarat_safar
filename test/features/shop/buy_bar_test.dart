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
}
