import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/content_policy.dart';
import 'package:gujarat_safar/dev/test_culture_item.dart';
import 'package:gujarat_safar/features/culture/application/culture_providers.dart';
import 'package:gujarat_safar/features/culture/domain/culture_repository.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_screen.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real cultural content.
class _FakeRepository implements CultureRepository {
  const _FakeRepository(this.item);

  final CultureItem? item;

  @override
  Future<CultureItem?> load(String id) async => item;
}

Future<SharedPreferences> _pump(
    WidgetTester tester,
    Widget home, {
      CultureItem? repositoryItem,
      bool showDrafts = false,
    }) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        showDraftContentProvider.overrideWithValue(showDrafts),
        cultureRepositoryProvider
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
  testWidgets('the TEST CRAFT item is clearly marked as a draft',
          (tester) async {
        await _pump(tester, const CultureDetailView(item: testCultureItem));

        expect(find.textContaining('TEST CRAFT'), findsWidgets);
        expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsOneWidget);
        expect(testCultureItem.status, VerificationStatus.unverified);
      });

  testWidgets('sections without data are hidden', (tester) async {
    await _pump(
      tester,
      const CultureDetailView(
        item: CultureItem(
          id: 'x',
          title: LocalizedText(gu: 'TEST ONLY TITLE'),
          about: LocalizedText(gu: 'TEST ABOUT'),
        ),
      ),
    );

    expect(find.text('પરિચય'), findsOneWidget);
    expect(find.text('ઇતિહાસ'), findsNothing);
    expect(find.text('સ્ત્રોતો'), findsNothing);
    expect(find.text('કારીગરને મળો'), findsNothing);
  });

  testWidgets('save toggles and is remembered on the device', (tester) async {
    final SharedPreferences prefs =
    await _pump(tester, const CultureDetailView(item: testCultureItem));

    await tester.tap(find.byTooltip('સાચવો'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('સાચવેલું કાઢો'), findsOneWidget);
    expect(prefs.getStringList('saved_culture_ids'), <String>['test-artisan']);

    await tester.tap(find.byTooltip('સાચવેલું કાઢો'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('saved_culture_ids'), isEmpty);
  });

  testWidgets('screen: missing item shows not-found', (tester) async {
    await _pump(tester, const CultureDetailScreen(id: 'nope'));

    expect(find.text('આ પાનું મળ્યું નથી'), findsOneWidget);
  });

  testWidgets('screen: unverified item is hidden when drafts are off',
          (tester) async {
        await _pump(
          tester,
          const CultureDetailScreen(id: 'services-craft'),
          repositoryItem: testCultureItem,
        );

        expect(find.text('આ પાનું મળ્યું નથી'), findsOneWidget);
        expect(find.textContaining('TEST CRAFT'), findsNothing);
      });

  testWidgets('screen: unverified item is previewed when drafts are on',
          (tester) async {
        await _pump(
          tester,
          const CultureDetailScreen(id: 'services-craft'),
          repositoryItem: testCultureItem,
          showDrafts: true,
        );

        expect(find.textContaining('TEST CRAFT'), findsWidgets);
        expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsOneWidget);
      });
}