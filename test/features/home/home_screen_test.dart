import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/home/application/home_providers.dart';
import 'package:gujarat_safar/features/home/domain/home_content.dart';
import 'package:gujarat_safar/features/home/domain/home_repository.dart';
import 'package:gujarat_safar/features/home/presentation/home_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
/// Test data only; not real cultural content.
class _FakeRepository implements HomeRepository {
  const _FakeRepository(this.content);

  final HomeContent content;

  @override
  Future<HomeContent> load() async => content;
}

Future<void> _pumpHome(WidgetTester tester, {HomeContent? content}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (content != null)
          homeRepositoryProvider.overrideWithValue(_FakeRepository(content)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: HomeScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with no content: honest empty state, categories, journey',
          (tester) async {
        await _pumpHome(tester);

        expect(find.text('વાર્તાઓ ભેગી થઈ રહી છે'), findsOneWidget);
        expect(find.text('હસ્તકલા'), findsOneWidget);
        expect(find.text('સ્થાનિક વસ્તુઓ'), findsOneWidget);
        expect(find.text('તમારી ગુજરાત સફર'), findsOneWidget);
      });

  testWidgets('with content: shows the section and hides the empty state',
          (tester) async {
        await _pumpHome(
          tester,
          content: const HomeContent(
            crafts: <FeaturedItem>[
              FeaturedItem(
                id: 'services-1',
                title: LocalizedText(gu: 'પરીક્ષણ આઇટમ'),
              ),
            ],
          ),
        );

        expect(find.text('ખાસ કળા'), findsOneWidget);
        expect(find.text('પરીક્ષણ આઇટમ'), findsOneWidget);
        expect(find.text('વાર્તાઓ ભેગી થઈ રહી છે'), findsNothing);
      });
}