import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/content_policy.dart';
import 'package:gujarat_safar/dev/test_artisan_item.dart';
import 'package:gujarat_safar/features/artisans/application/artisan_providers.dart';
import 'package:gujarat_safar/features/artisans/domain/artisan_repository.dart';
import 'package:gujarat_safar/features/artisans/domain/contact_links.dart';
import 'package:gujarat_safar/features/artisans/presentation/artisan_detail_screen.dart';
import 'package:gujarat_safar/features/artisans/presentation/artisan_detail_view.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/artisan_contact.dart';
import 'package:gujarat_safar/models/artisan_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not a real person or contact.
class _FakeRepository implements ArtisanRepository {
  const _FakeRepository(this.item);

  final ArtisanItem? item;

  @override
  Future<ArtisanItem?> load(String id) async => item;

  @override
  Future<List<ArtisanItem>> loadAll() async =>
      item == null ? const <ArtisanItem>[] : <ArtisanItem>[item!];
}

const ArtisanContact _contact = ArtisanContact(
  phone: '+00 00000 00000',
  email: 'services@example.invalid',
);

ArtisanItem _artisan({
  VerificationStatus status = VerificationStatus.verified,
  bool consent = true,
}) =>
    ArtisanItem(
      id: 't',
      name: const LocalizedText(gu: 'TEST NAME'),
      status: status,
      contact: _contact,
      contactConsent: consent,
    );

Future<SharedPreferences> _pump(
    WidgetTester tester,
    Widget home, {
      ArtisanItem? repositoryItem,
      bool showDrafts = false,
    }) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        showDraftContentProvider.overrideWithValue(showDrafts),
        artisanRepositoryProvider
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
  group('ContactLinks', () {
    test('phone', () {
      final Uri? uri = ContactLinks.phone('+00 00000 00000');
      expect(uri?.scheme, 'tel');
      expect(uri?.path, '+000000000000');
      expect(ContactLinks.phone('abc'), isNull);
      expect(ContactLinks.phone('123'), isNull);
      expect(ContactLinks.phone(null), isNull);
    });

    test('whatsapp', () {
      expect(
        ContactLinks.whatsApp('+00 00000 00000').toString(),
        'https://wa.me/000000000000',
      );
      expect(ContactLinks.whatsApp('12'), isNull);
    });

    test('email', () {
      expect(ContactLinks.email('services@example.invalid')?.scheme, 'mailto');
      expect(ContactLinks.email('not-an-email'), isNull);
    });

    test('website allows only http(s) with a host', () {
      expect(ContactLinks.website('https://example.invalid'), isNotNull);
      expect(ContactLinks.website('javascript:alert(1)'), isNull);
      expect(ContactLinks.website('ftp://example.invalid'), isNull);
      expect(ContactLinks.website('example.invalid'), isNull);
    });
  });

  test('contact needs consent AND verification', () {
    expect(
      ContentPolicy.canShowContact(VerificationStatus.verified, consent: true),
      isTrue,
    );
    expect(
      ContentPolicy.canShowContact(VerificationStatus.verified, consent: false),
      isFalse,
    );
    expect(
      ContentPolicy.canShowContact(VerificationStatus.inReview, consent: true),
      isFalse,
    );
    expect(
      ContentPolicy.canShowContact(
        VerificationStatus.unverified,
        consent: true,
      ),
      isFalse,
    );
  });

  testWidgets('verified + consent: contact buttons are shown and enabled',
          (tester) async {
        await _pump(tester, ArtisanDetailView(item: _artisan()));

        expect(find.text('સંપર્ક કરો'), findsOneWidget);
        final ButtonStyleButton call = tester.widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text('ફોન કરો'),
            matching: find.bySubtype<ButtonStyleButton>(),
          ),
        );
        expect(call.onPressed, isNotNull);
      });

  testWidgets('verified without consent: contact is hidden', (tester) async {
    await _pump(tester, ArtisanDetailView(item: _artisan(consent: false)));

    expect(find.text('સંપર્ક કરો'), findsNothing);
    expect(find.text('ફોન કરો'), findsNothing);
  });

  testWidgets('unverified with consent: contact is hidden', (tester) async {
    await _pump(
      tester,
      ArtisanDetailView(item: _artisan(status: VerificationStatus.unverified)),
    );

    expect(find.text('સંપર્ક કરો'), findsNothing);
  });

  testWidgets('preview mode shows contact with disabled buttons',
          (tester) async {
        await _pump(
          tester,
          ArtisanDetailView(
            item: _artisan(status: VerificationStatus.unverified),
            previewContact: true,
          ),
        );

        expect(find.text('ફોન કરો'), findsOneWidget);
        final ButtonStyleButton call = tester.widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text('ફોન કરો'),
            matching: find.bySubtype<ButtonStyleButton>(),
          ),
        );
        expect(call.onPressed, isNull);
      });

  testWidgets('the TEST ARTISAN is clearly marked as a draft', (tester) async {
    await _pump(tester, const ArtisanDetailView(item: testArtisanItem));

    expect(find.textContaining('TEST ARTISAN'), findsWidgets);
    expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsOneWidget);
    expect(testArtisanItem.status, VerificationStatus.unverified);
    // No consent-gated contact without preview mode.
    expect(find.text('સંપર્ક કરો'), findsNothing);
  });

  testWidgets('save toggles and is remembered on the device', (tester) async {
    final SharedPreferences prefs =
    await _pump(tester, const ArtisanDetailView(item: testArtisanItem));

    await tester.tap(find.byTooltip('સાચવો'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('સાચવેલું કાઢો'), findsOneWidget);
    expect(prefs.getStringList('saved_artisan_ids'), <String>['test-artisan']);
  });

  testWidgets('screen: missing artisan shows not-found', (tester) async {
    await _pump(tester, const ArtisanDetailScreen(id: 'nope'));

    expect(find.text('આ પાનું મળ્યું નથી'), findsOneWidget);
  });

  testWidgets('screen: unverified artisan is hidden when drafts are off',
          (tester) async {
        await _pump(
          tester,
          const ArtisanDetailScreen(id: 'services-artisan'),
          repositoryItem: testArtisanItem,
        );

        expect(find.text('આ પાનું મળ્યું નથી'), findsOneWidget);
        expect(find.textContaining('TEST ARTISAN'), findsNothing);
      });
}