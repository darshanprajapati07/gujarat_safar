import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/shop/application/shop_providers.dart';
import 'package:gujarat_safar/features/shop/presentation/buy_bar.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only; not real makers or prices.
const CultureItem _craft = CultureItem(
  id: 'craft-one',
  title: LocalizedText(gu: 'TEST CRAFT', en: 'TEST CRAFT'),
);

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
        builder: (_, _) => const Scaffold(
          body: SizedBox.expand(),
          bottomNavigationBar: LpBuyBar(item: _craft),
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
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        shopListingsForProvider('craft-one').overrideWith((ref) async => items),
      ],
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
  testWidgets('not on sale: asks to buy, and the request is prefilled', (
    tester,
  ) async {
    await _pump(tester, const <ProductItem>[]);
    expect(
      find.textContaining('Not on sale yet', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('I make this'), findsOneWidget);
    await tester.tap(find.text('I want to buy this'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('SUGGEST I want to buy TEST CRAFT'),
      findsOneWidget,
    );
  });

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

  testWidgets('several makers: lowest price, and a sheet to choose', (
    tester,
  ) async {
    await _pump(tester, <ProductItem>[
      _p('a', 'maker-one', 1200),
      _p('b', 'maker-two', 950),
    ]);
    expect(find.text('From ₹950'), findsOneWidget);
    expect(find.text('2 makers sell it'), findsOneWidget);
    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a maker'), findsOneWidget);
    expect(find.text('TEST a'), findsOneWidget);
    expect(find.text('TEST b'), findsOneWidget);
  });
}
