import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/explore/application/explore_providers.dart';
import 'package:gujarat_safar/features/explore/domain/category_repository.dart';
import 'package:gujarat_safar/features/explore/presentation/category_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/paged_result.dart';

/// Test data only; not real content. The cursor is simply the page number.
class _Fake implements CategoryRepository {
  _Fake(this.pages);

  final List<List<FeaturedItem>> pages;
  int calls = 0;

  @override
  Future<PagedResult<FeaturedItem>> load(
      CultureCategory category, {
        Object? after,
      }) async {
    calls++;
    final int i = after is int ? after + 1 : 0;
    return PagedResult<FeaturedItem>(
      items: pages[i],
      cursor: i,
      hasMore: i + 1 < pages.length,
    );
  }
}

List<FeaturedItem> _items(int from, int count) => <FeaturedItem>[
  for (int i = from; i < from + count; i++)
    FeaturedItem(id: 'i$i', title: LocalizedText(gu: 'TEST $i')),
];

Future<void> _pump(WidgetTester tester, _Fake? fake) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (fake != null) categoryRepositoryProvider.overrideWithValue(fake),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const CategoryScreen(category: CultureCategory.crafts),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a single page lists its items and loads no more',
          (tester) async {
        final _Fake fake = _Fake(<List<FeaturedItem>>[_items(0, 3)]);
        await _pump(tester, fake);

        expect(find.text('TEST 0'), findsOneWidget);
        expect(find.text('TEST 2'), findsOneWidget);
        expect(fake.calls, 1);
      });

  testWidgets('scrolling to the end loads the next page', (tester) async {
    final _Fake fake = _Fake(<List<FeaturedItem>>[
      _items(0, 20),
      _items(20, 2),
    ]);
    await _pump(tester, fake);
    expect(fake.calls, 1);

    await tester.scrollUntilVisible(find.text('TEST 21'), 300);
    await tester.pumpAndSettle();

    expect(fake.calls, 2);
    expect(find.text('TEST 21'), findsOneWidget);
  });

  testWidgets('no items keeps the honest empty state', (tester) async {
    await _pump(tester, null);
    expect(find.text('સામગ્રી ભેગી થઈ રહી છે'), findsOneWidget);
  });
}