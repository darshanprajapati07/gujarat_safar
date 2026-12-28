import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/artisans/application/artisan_providers.dart';
import 'package:gujarat_safar/features/artisans/domain/artisan_repository.dart';
import 'package:gujarat_safar/features/artisans/presentation/artisan_detail_view.dart';
import 'package:gujarat_safar/features/shop/application/shop_providers.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/artisan_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: invented makers, works and prices.
class _Repo implements ArtisanRepository {
  const _Repo(this.items);
  final List<ArtisanItem> items;
  @override
  Future<ArtisanItem?> load(String id) async =>
      items.where((ArtisanItem a) => a.id == id).firstOrNull;
  @override
  Future<List<ArtisanItem>> loadAll() async => items;
}

const ArtisanItem _me = ArtisanItem(
  id: 'me',
  name: LocalizedText(gu: 'ટેસ્ટ વણકર', en: 'Test Weaver'),
  status: VerificationStatus.verified,
  craft: LocalizedText(gu: 'વણાટ', en: 'Weaving'),
  location: LocalizedText(gu: 'ટેસ્ટ ગામ'),
  region: Region.kutch,
  generations: 3,
  products: <FeaturedItem>[
    FeaturedItem(
      id: 'w1',
      title: LocalizedText(gu: 'ટેસ્ટ શાલ'),
    ),
    FeaturedItem(
      id: 'w2',
      title: LocalizedText(gu: 'ટેસ્ટ ધાબળો'),
    ),
  ],
);

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        artisanRepositoryProvider.overrideWithValue(
          const _Repo(<ArtisanItem>[
            _me,
            ArtisanItem(
              id: 'other',
              name: LocalizedText(gu: 'બીજા વણકર'),
              craft: LocalizedText(gu: 'વણાટ', en: 'Weaving'),
            ),
            ArtisanItem(
              id: 'far',
              name: LocalizedText(gu: 'દૂરના કારીગર'),
              craft: LocalizedText(gu: 'માટીકામ', en: 'Pottery'),
              region: Region.southGujarat,
            ),
          ]),
        ),
        shopListingsProvider.overrideWith(
          (Ref ref) async => const <ProductItem>[
            ProductItem(
              id: 'w1',
              name: LocalizedText(gu: 'ટેસ્ટ શાલ'),
              artisan: FeaturedItem(
                id: 'me',
                title: LocalizedText(gu: 'x'),
              ),
              priceInr: 1200,
            ),
          ],
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: ArtisanDetailView(item: _me)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('profile: glance, works for sale, other works, more makers', (
    tester,
  ) async {
    await _pump(tester);
    // At a glance, only what is known.
    expect(find.text('એક નજરે'), findsOneWidget);
    expect(find.text('ટેસ્ટ ગામ'), findsWidgets);
    expect(find.text('બોલે છે'), findsNothing);
    // The piece in the bazaar shows with its price; the other work is
    // listed separately, not twice.
    expect(find.text('વેચાણ માટેની કૃતિઓ'), findsOneWidget);
    expect(find.textContaining('૧,૨૦૦'), findsWidgets);
    expect(find.text('તેમની બીજી કૃતિઓ'), findsOneWidget);
    expect(find.text('ટેસ્ટ ધાબળો'), findsOneWidget);
    // Others of the same craft come first; makers elsewhere are left out.
    expect(find.text('બીજા કારીગરોને મળો'), findsOneWidget);
    expect(find.text('બીજા વણકર'), findsOneWidget);
    expect(find.text('દૂરના કારીગર'), findsNothing);
  });
}
