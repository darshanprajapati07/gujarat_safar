import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/explore/application/explore_providers.dart';
import 'package:gujarat_safar/features/explore/domain/explore_repository.dart';
import 'package:gujarat_safar/features/explore/domain/search_index.dart';
import 'package:gujarat_safar/features/explore/presentation/explore_screen.dart';
import 'package:gujarat_safar/features/explore/presentation/search_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real cultural content.
class _FakeRepository implements ExploreRepository {
  const _FakeRepository(this.results);

  final List<FeaturedItem> results;

  @override
  Future<SearchIndex> loadSearchIndex() async => SearchIndex(<SearchEntry>[
        for (final FeaturedItem item in results)
          SearchEntry(item: item, texts: const <String>[]),
      ]);
}

Future<void> _pump(
    WidgetTester tester,
    Widget screen, {
      List<FeaturedItem>? searchResults,
    }) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (searchResults != null)
          exploreRepositoryProvider
              .overrideWithValue(_FakeRepository(searchResults)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Explore shows all categories and all six regions',
          (tester) async {
        await _pump(tester, const Scaffold(body: ExploreScreen()));

        expect(find.text('હસ્તકલા'), findsOneWidget);
        expect(find.text('સ્થાનિક વસ્તુઓ'), findsOneWidget);

        await tester.scrollUntilVisible(find.text('દક્ષિણ ગુજરાત'), 200);
        expect(find.text('કચ્છ'), findsOneWidget);
        expect(find.text('સૌરાષ્ટ્ર'), findsOneWidget);
        expect(find.text('દક્ષિણ ગુજરાત'), findsOneWidget);
      });

  testWidgets('Search: prompt first, then no-results for an empty repository',
          (tester) async {
        await _pump(tester, const SearchScreen());

        expect(find.text('શું શોધવું છે?'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'abc');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.text('કંઈ મળ્યું નહીં'), findsOneWidget);
      });

  testWidgets('Search: shows results, and clear returns to the prompt',
          (tester) async {
        await _pump(
          tester,
          const SearchScreen(),
          searchResults: const <FeaturedItem>[
            FeaturedItem(id: 'services-1', title: LocalizedText(gu: 'પરીક્ષણ પરિણામ')),
          ],
        );

        await tester.enterText(find.byType(TextField), 'પરીક્ષ');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.text('પરીક્ષણ પરિણામ'), findsOneWidget);
        expect(find.text('1 પરિણામ'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('શું શોધવું છે?'), findsOneWidget);
      });

  testWidgets('Search: filters by kind and remembers recent searches',
          (tester) async {
        await _pump(
          tester,
          const SearchScreen(),
          searchResults: const <FeaturedItem>[
            FeaturedItem(
              id: 'a1',
              kind: FeaturedKind.artisan,
              title: LocalizedText(gu: 'ટેસ્ટ કારીગર', en: 'Test Maker'),
            ),
            FeaturedItem(
              id: 'p1',
              kind: FeaturedKind.product,
              title: LocalizedText(gu: 'ટેસ્ટ વસ્તુ', en: 'Test Thing'),
            ),
          ],
        );
        await tester.enterText(find.byType(TextField), 'test');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(find.text('2 પરિણામ'), findsOneWidget);

        await tester.tap(find.widgetWithText(ChoiceChip, 'કારીગરો'));
        await tester.pumpAndSettle();
        expect(find.text('ટેસ્ટ કારીગર'), findsOneWidget);
        expect(find.text('ટેસ્ટ વસ્તુ'), findsNothing);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('તાજેતરની શોધ'), findsOneWidget);
        expect(find.widgetWithText(ActionChip, 'test'), findsOneWidget);
      });
}
