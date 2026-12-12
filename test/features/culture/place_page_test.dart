import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/features/culture/presentation/place_visit_card.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real places or visit details.
const CultureItem _place = CultureItem(
  id: 'p',
  title: LocalizedText(gu: 'ટેસ્ટ સ્થળ', en: 'Test Place'),
  location: LocalizedText(gu: 'ટેસ્ટ ગામ', en: 'Test Village'),
  category: CultureCategory.places,
  howItsMade: LocalizedText(gu: 'ટેસ્ટ લખાણ'),
  timings: LocalizedText(gu: 'ટેસ્ટ સમય'),
);

const CultureItem _craft = CultureItem(
  id: 'c',
  title: LocalizedText(gu: 'ટેસ્ટ કલા'),
  category: CultureCategory.crafts,
  howItsMade: LocalizedText(gu: 'ટેસ્ટ લખાણ'),
);

Future<void> _pump(WidgetTester tester, CultureItem item) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: CultureDetailView(item: item),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a place shows the visit card with only known details',
      (tester) async {
    await _pump(tester, _place);
    expect(find.text('મુલાકાતનું આયોજન'), findsOneWidget);
    expect(find.text('સમય'), findsOneWidget);
    expect(find.text('ટેસ્ટ સમય'), findsOneWidget);
    expect(find.text('મુલાકાતનો શ્રેષ્ઠ સમય'), findsNothing); // not filled in
    expect(find.text('નકશામાં ખોલો'), findsOneWidget);
    expect(find.text('વિશેષતા'), findsOneWidget);
    expect(find.text('કેવી રીતે બને છે'), findsNothing);
  });

  testWidgets('a craft keeps craft headings and no visit card',
      (tester) async {
    await _pump(tester, _craft);
    expect(find.text('મુલાકાતનું આયોજન'), findsNothing);
    expect(find.text('કેવી રીતે બને છે'), findsOneWidget);
  });

  test('Maps link uses mapQuery, else English title and location', () {
    expect(
      placeMapsUri(_place).queryParameters['query'],
      'Test Place, Test Village',
    );
    final CultureItem withQuery = ContentMappers.culture('p', <String, Object?>{
      'title': <String, Object?>{'gu': 'ટ'},
      'category': 'places',
      'mapQuery': 'Somewhere, Gujarat',
    })!;
    expect(withQuery.isPlace, isTrue);
    final Uri uri = placeMapsUri(withQuery);
    expect(uri.host, 'www.google.com');
    expect(uri.queryParameters['query'], 'Somewhere, Gujarat');
  });
}
