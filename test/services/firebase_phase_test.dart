import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/application/culture_providers.dart';
import 'package:gujarat_safar/features/culture/data/empty_culture_repository.dart';
import 'package:gujarat_safar/features/home/application/home_providers.dart';
import 'package:gujarat_safar/features/home/data/empty_home_repository.dart';
import 'package:gujarat_safar/features/profile/presentation/consent_prompt_gate.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/product_availability.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/analytics/analytics_consent_controller.dart';
import 'package:gujarat_safar/services/analytics/collection_switch.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:gujarat_safar/services/firebase/doc_parsing.dart';
import 'package:gujarat_safar/services/firebase/firebase_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real content.
Future<SharedPreferences> _prefs([Map<String, Object> v = const {}]) async {
  SharedPreferences.setMockInitialValues(v);
  return SharedPreferences.getInstance();
}

void main() {
  group('DocParsing', () {
    test('only https urls are accepted', () {
      expect(DocParsing.httpsUrl('https://example.invalid/a.jpg'), isNotNull);
      expect(DocParsing.httpsUrl('http://example.invalid/a.jpg'), isNull);
      expect(DocParsing.httpsUrl('javascript:alert(1)'), isNull);
      expect(DocParsing.httpsUrl(42), isNull);
    });

    test('unknown status is unverified', () {
      expect(DocParsing.status('verified'), VerificationStatus.verified);
      expect(DocParsing.status('bogus'), VerificationStatus.unverified);
      expect(DocParsing.status(null), VerificationStatus.unverified);
    });

    test('text needs Gujarati; English is optional', () {
      expect(DocParsing.text(<String, Object>{'en': 'x'}), isNull);
      expect(DocParsing.text(<String, Object>{'gu': 'TEST'})?.en, isNull);
    });
  });

  group('ContentMappers', () {
    test('culture maps fields and drops bad data', () {
      final item = ContentMappers.culture('c1', <String, Object?>{
        'title': <String, Object>{'gu': 'TEST', 'en': 'TEST EN'},
        'status': 'verified',
        'imageUrl': 'http://insecure.invalid/a.jpg',
        'videoUrl': 'https://example.invalid/v.mp4',
        'tags': <Object>[
          <String, Object>{'gu': 'T1'},
          'junk',
        ],
        'makers': <Object>[
          <String, Object>{
            'id': 'a1',
            'title': <String, Object>{'gu': 'TEST'},
          },
        ],
        'references': <Object>['TEST SOURCE', 5],
      })!;

      expect(item.status, VerificationStatus.verified);
      expect(item.imageUrl, isNull);
      expect(item.videoUrl, isNotNull);
      expect(item.tags, hasLength(1));
      expect(item.makers.single.kind, FeaturedKind.artisan);
      expect(item.references, <String>['TEST SOURCE']);
    });

    test('a record without a title is skipped', () {
      expect(ContentMappers.culture('c', <String, Object?>{}), isNull);
      expect(ContentMappers.artisan('a', <String, Object?>{}), isNull);
    });

    test('artisan contact comes only from the protected document', () {
      final withoutContact = ContentMappers.artisan('a', <String, Object?>{
        'name': <String, Object>{'gu': 'TEST'},
        'status': 'verified',
        'contactConsent': true,
        'contact': <String, Object>{'phone': '+0'},
      })!;
      expect(withoutContact.contact, isNull);
      expect(withoutContact.contactConsent, isFalse);
    });

    test('product availability falls back to unknown', () {
      final item = ContentMappers.product('p', <String, Object?>{
        'name': <String, Object>{'gu': 'TEST'},
        'availability': 'sometimes',
      })!;
      expect(item.availability, ProductAvailability.unknown);
    });

    test('video duration and summary', () {
      final v = ContentMappers.video('v', <String, Object?>{
        'title': <String, Object>{'gu': 'TEST'},
        'durationSeconds': 30,
      })!;
      expect(v.duration, const Duration(seconds: 30));

      final s = ContentMappers.summary(
        'a',
        <String, Object?>{
          'name': <String, Object>{'gu': 'TEST'},
          'thumbUrl': 'https://example.invalid/t.jpg',
        },
        FeaturedKind.artisan,
        titleField: 'name',
      )!;
      expect(s.kind, FeaturedKind.artisan);
      expect(s.imageUrl, isNotNull);
    });
  });

  test('repositories fall back to empty ones without Firebase', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(homeRepositoryProvider), isA<EmptyHomeRepository>());
    expect(c.read(cultureRepositoryProvider), isA<EmptyCultureRepository>());
  });

  group('analytics consent', () {
    test('defaults to not asked; saving applies the switch', () async {
      final prefs = await _prefs();
      final calls = <bool>[];
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          firebaseAvailableProvider.overrideWithValue(true),
          collectionSwitchProvider.overrideWithValue((bool e) async {
            calls.add(e);
          }),
        ],
      );
      addTearDown(c.dispose);

      expect(c.read(analyticsConsentProvider), isNull);
      await c.read(analyticsConsentProvider.notifier).set(true);

      expect(c.read(analyticsConsentProvider), isTrue);
      expect(prefs.getBool(AnalyticsConsentController.storageKey), isTrue);
      expect(calls, <bool>[true]);
    });

    test(
      'without Firebase the choice is saved but nothing is applied',
      () async {
        final prefs = await _prefs();
        final calls = <bool>[];
        final c = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            collectionSwitchProvider.overrideWithValue((bool e) async {
              calls.add(e);
            }),
          ],
        );
        addTearDown(c.dispose);

        await c.read(analyticsConsentProvider.notifier).set(false);
        expect(prefs.getBool(AnalyticsConsentController.storageKey), isFalse);
        expect(calls, isEmpty);
      },
    );
  });

  Future<List<bool>> pumpGate(
    WidgetTester tester, {
    required bool firebase,
    Map<String, Object> stored = const {},
  }) async {
    final prefs = await _prefs(stored);
    final calls = <bool>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          firebaseAvailableProvider.overrideWithValue(firebase),
          collectionSwitchProvider.overrideWithValue((bool e) async {
            calls.add(e);
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ConsentPromptGate(child: Scaffold(body: SizedBox())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return calls;
  }

  testWidgets('prompt: asked once, "no" is saved and applied', (tester) async {
    final calls = await pumpGate(tester, firebase: true);

    expect(find.text('એપ સુધારવામાં મદદ કરશો?'), findsOneWidget);
    await tester.tap(find.text('ના, આભાર'));
    await tester.pumpAndSettle();

    expect(find.text('એપ સુધારવામાં મદદ કરશો?'), findsNothing);
    expect(calls, <bool>[false]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(AnalyticsConsentController.storageKey), isFalse);
  });

  testWidgets('prompt: not shown without Firebase', (tester) async {
    await pumpGate(tester, firebase: false);
    expect(find.text('એપ સુધારવામાં મદદ કરશો?'), findsNothing);
  });

  testWidgets('prompt: not shown again after a choice', (tester) async {
    await pumpGate(
      tester,
      firebase: true,
      stored: <String, Object>{AnalyticsConsentController.storageKey: true},
    );
    expect(find.text('એપ સુધારવામાં મદદ કરશો?'), findsNothing);
  });
}
