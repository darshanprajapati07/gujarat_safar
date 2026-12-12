import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/content_policy.dart';
import 'package:gujarat_safar/features/regions/application/region_providers.dart';
import 'package:gujarat_safar/features/regions/domain/region_repository.dart';
import 'package:gujarat_safar/features/regions/presentation/region_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/region_info.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
/// Test data only; not real cultural content.
class _FakeRepository implements RegionRepository {
  const _FakeRepository(this.status);

  final VerificationStatus status;

  @override
  Future<RegionInfo> load(Region region) async => RegionInfo(
    region: region,
    status: status,
    intro: const LocalizedText(gu: 'પરીક્ષણ પરિચય'),
  );
}

Future<void> _pump(
    WidgetTester tester, {
      VerificationStatus? status,
      bool showDrafts = false,
    }) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        showDraftContentProvider.overrideWithValue(showDrafts),
        if (status != null)
          regionRepositoryProvider.overrideWithValue(_FakeRepository(status)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const RegionScreen(region: Region.kutch),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('only verified content is publishable', () {
    expect(ContentPolicy.isPublishable(VerificationStatus.verified), isTrue);
    expect(ContentPolicy.isPublishable(VerificationStatus.inReview), isFalse);
    expect(ContentPolicy.isPublishable(VerificationStatus.unverified), isFalse);
    expect(
      ContentPolicy.isVisible(VerificationStatus.inReview, showDrafts: false),
      isFalse,
    );
    expect(
      ContentPolicy.isVisible(VerificationStatus.inReview, showDrafts: true),
      isTrue,
    );
  });

  testWidgets('with no content: name, pending state, other regions',
          (tester) async {
        await _pump(tester);

        expect(find.text('કચ્છ'), findsOneWidget);
        expect(find.text('સામગ્રી ભેગી થઈ રહી છે'), findsOneWidget);
        await tester.scrollUntilVisible(find.text('સૌરાષ્ટ્ર'), 200);
        expect(find.text('સૌરાષ્ટ્ર'), findsOneWidget);
      });

  testWidgets('verified intro is shown, without a draft badge',
          (tester) async {
        await _pump(tester, status: VerificationStatus.verified);

        expect(find.text('પરીક્ષણ પરિચય'), findsOneWidget);
        expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsNothing);
      });

  testWidgets('unverified intro is hidden when drafts are off',
          (tester) async {
        await _pump(tester, status: VerificationStatus.unverified);

        expect(find.text('પરીક્ષણ પરિચય'), findsNothing);
        expect(find.text('સામગ્રી ભેગી થઈ રહી છે'), findsOneWidget);
      });

  testWidgets('unverified intro is previewed with a badge when drafts are on',
          (tester) async {
        await _pump(
          tester,
          status: VerificationStatus.unverified,
          showDrafts: true,
        );

        expect(find.text('પરીક્ષણ પરિચય'), findsOneWidget);
        expect(find.text('ડ્રાફ્ટ · ચકાસણી બાકી'), findsOneWidget);
      });
}