import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/content_policy.dart';
import 'package:gujarat_safar/dev/test_product_item.dart';
import 'package:gujarat_safar/features/products/application/product_providers.dart';
import 'package:gujarat_safar/features/products/domain/product_repository.dart';
import 'package:gujarat_safar/features/products/presentation/product_detail_screen.dart';
import 'package:gujarat_safar/features/products/presentation/product_detail_view.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/artisan_contact.dart';
import 'package:gujarat_safar/models/artisan_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_availability.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not a real product, price or person.
class _FakeRepository implements ProductRepository {
  const _FakeRepository(this.item);

  final ProductItem? item;

  @override
  Future<ProductItem?> load(String id) async => item;
}

ProductItem _product({
  VerificationStatus status = VerificationStatus.verified,
  ProductAvailability availability = ProductAvailability.available,
}) =>
    ProductItem(
      id: 'p',
      name: const LocalizedText(gu: 'TEST NAME'),
      status: status,
      price: const LocalizedText(gu: 'TEST PRICE 000'),
      availability: availability,
    );

ArtisanItem _maker({bool consent = true}) => ArtisanItem(
  id: 'm',
  name: const LocalizedText(gu: 'TEST MAKER'),
  status: VerificationStatus.verified,
  contactConsent: consent,
  contact: const ArtisanContact(phone: '+00 00000 00000'),
);

Future<SharedPreferences> _pump(
    WidgetTester tester,
    Widget home, {
      ProductItem? repositoryItem,
      bool showDrafts = false,
    }) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        showDraftContentProvider.overrideWithValue(showDrafts),
        productRepositoryProvider
            .overrideWithValue(_FakeRepository(repositoryItem)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  test('price needs a verified product', () {
    expect(ContentPolicy.canShowPrice(VerificationStatus.verified), isTrue);
    expect(ContentPolicy.canShowPrice(VerificationStatus.inReview), isFalse);
    expect(ContentPolicy.canShowPrice(VerificationStatus.unverified), isFalse);
  });

  testWidgets('verified: price and availability are shown', (tester) async {
    await _pump(tester, ProductDetailView(item: _product()));

    expect(find.text('TEST PRICE 000'), findsOneWidget);
    expect(find.text('ઉપલબ્ધ'), findsOneWidget);
  });

  testWidgets('unverified: price and availability are hidden', (tester) async {
    await _pump(
      tester,
      ProductDetailView(item: _product(status: VerificationStatus.unverified)),
    );

    expect(find.text('TEST PRICE 000'), findsNothing);
    expect(find.text('ઉપલબ્ધ'), findsNothing);
  });

  testWidgets('unknown availability is never shown', (tester) async {
    await _pump(
      tester,
      ProductDetailView(
        item: _product(availability: ProductAvailability.unknown),
      ),
    );

    expect(find.text('TEST PRICE 000'), findsOneWidget);
    expect(find.text('ઉપલબ્ધ'), findsNothing);
    expect(find.text('હાલ ઉપલબ્ધ નથી'), findsNothing);
  });

  testWidgets('maker with consent: contact is shown and enabled',
          (tester) async {
        await _pump(
          tester,
          ProductDetailView(item: _product(), contactArtisan: _maker()),
        );

        expect(find.text('સંપર્ક કરો'), findsOneWidget);
        final ButtonStyleButton call = tester.widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text('ફોન કરો'),
            matching: find.bySubtype<ButtonStyleButton>(),
          ),
        );
        expect(call.onPressed, isNotNull);
      });

  testWidgets('maker without consent: no buy path at all', (tester) async {
    await _pump(
      tester,
      ProductDetailView(
        item: _product(),
        contactArtisan: _maker(consent: false),
      ),
    );

    expect(find.text('સંપર્ક કરો'), findsNothing);
    expect(find.text('ફોન કરો'), findsNothing);
  });

  testWidgets('no maker record: no contact section', (tester) async {
    await _pump(tester, ProductDetailView(item: _product()));

    expect(find.text('સંપર્ક કરો'), findsNothing);
  });

  testWidgets('the TEST PRODUCT is marked as a draft, with no commerce',
          (tester) async {
        await _pump(tester, const ProductDetailView(item: testProductItem));

        expect(find.textContaining('TEST PRODUCT'), findsWidgets);
        expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsOneWidget);
        expect(testProductItem.status, VerificationStatus.unverified);
        expect(find.text('TEST PRICE 000'), findsNothing);
      });

  testWidgets('save toggles and is remembered on the device', (tester) async {
    final SharedPreferences prefs =
    await _pump(tester, const ProductDetailView(item: testProductItem));

    await tester.tap(find.byTooltip('સાચવો'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('સાચવેલું કાઢો'), findsOneWidget);
    expect(prefs.getStringList('saved_product_ids'), <String>['test-product']);
  });

  testWidgets('screen: missing product shows not-found', (tester) async {
    await _pump(tester, const ProductDetailScreen(id: 'nope'));

    expect(find.text('આ પાનું મળ્યું નથી'), findsOneWidget);
  });

  testWidgets('screen: unverified product is hidden when drafts are off',
          (tester) async {
        await _pump(
          tester,
          const ProductDetailScreen(id: 'services-product'),
          repositoryItem: testProductItem,
        );

        expect(find.text('આ પાનું મળ્યું નથી'), findsOneWidget);
        expect(find.textContaining('TEST PRODUCT'), findsNothing);
      });
}