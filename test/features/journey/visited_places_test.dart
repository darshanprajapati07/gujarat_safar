import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/features/home/application/home_providers.dart';
import 'package:gujarat_safar/features/home/domain/home_content.dart';
import 'package:gujarat_safar/features/home/domain/home_repository.dart';
import 'package:gujarat_safar/features/home/presentation/home_screen.dart';
import 'package:gujarat_safar/features/journey/application/journey_controller.dart';
import 'package:gujarat_safar/features/journey/application/visited_places_controller.dart';
import 'package:gujarat_safar/features/journey/application/want_to_go_controller.dart';
import 'package:gujarat_safar/features/journey/presentation/yatra_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/visited_place.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real places or content.
const CultureItem _place = CultureItem(
  id: 'test-place',
  title: LocalizedText(gu: 'ટેસ્ટ સ્થળ', en: 'TEST PLACE'),
  location: LocalizedText(gu: 'ટેસ્ટ ગામ', en: 'TEST VILLAGE'),
  category: CultureCategory.places,
);

const CultureItem _craft = CultureItem(
  id: 'test-craft',
  title: LocalizedText(gu: 'ટેસ્ટ હસ્તકલા'),
  category: CultureCategory.crafts,
);

class _EmptyHome implements HomeRepository {
  const _EmptyHome();

  @override
  Future<HomeContent> load() async => const HomeContent();
}

Future<SharedPreferences> _pump(
  WidgetTester tester,
  Widget home, [
  Map<String, Object> initial = const <String, Object>{},
]) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        homeRepositoryProvider.overrideWithValue(const _EmptyHome()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        // The Yatra scene loops; tests settle with animations off.
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(body: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  group('VisitedPlace', () {
    test('round-trips through JSON', () {
      final VisitedPlace p = VisitedPlace(
        id: 'a',
        title: const LocalizedText(gu: 'ક', en: 'A'),
        location: const LocalizedText(gu: 'ખ'),
        visitedOn: DateTime.fromMillisecondsSinceEpoch(1000),
      );
      final VisitedPlace? back = VisitedPlace.tryFromJson(
        jsonDecode(jsonEncode(p.toJson())),
      );
      expect(back?.id, 'a');
      expect(back?.title.en, 'A');
      expect(back?.location?.gu, 'ખ');
      expect(back?.visitedOn.millisecondsSinceEpoch, 1000);
    });

    test('malformed data is dropped', () {
      expect(VisitedPlace.tryFromJson(<String, Object>{'id': 'a'}), isNull);
      expect(VisitedPlace.tryFromJson('nope'), isNull);
    });
  });

  test('controller toggles, persists and ignores corrupt storage', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      VisitedPlacesController.storageKey: 'not json',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);

    expect(c.read(visitedPlacesProvider), isEmpty);
    await c
        .read(visitedPlacesProvider.notifier)
        .toggle('x', title: const LocalizedText(gu: 'X'));
    expect(c.read(isPlaceVisitedProvider('x')), isTrue);
    expect(
      prefs.getString(VisitedPlacesController.storageKey),
      contains('"x"'),
    );

    await c
        .read(visitedPlacesProvider.notifier)
        .toggle('x', title: const LocalizedText(gu: 'X'));
    expect(c.read(isPlaceVisitedProvider('x')), isFalse);
  });

  test('Firestore category is mapped onto the culture item', () {
    final CultureItem? item = ContentMappers.culture('p', <String, Object?>{
      'title': <String, Object?>{'gu': 'ટ'},
      'category': 'places',
      'status': 'verified',
    });
    expect(item?.category, CultureCategory.places);
    final CultureItem? unknown = ContentMappers.culture('p', <String, Object?>{
      'title': <String, Object?>{'gu': 'ટ'},
      'category': 'nonsense',
    });
    expect(unknown?.category, isNull);
  });

  testWidgets('place pages offer "Stamp my passport"; crafts do not', (
    tester,
  ) async {
    await _pump(tester, const CultureDetailView(item: _craft));
    expect(find.text('મારા પાસપોર્ટમાં સિક્કો'), findsNothing);

    await _pump(tester, const CultureDetailView(item: _place));
    expect(find.text('મારા પાસપોર્ટમાં સિક્કો'), findsOneWidget);
  });

  testWidgets('marking a place shows the date and adds it to Yatra', (
    tester,
  ) async {
    final SharedPreferences prefs = await _pump(
      tester,
      const CultureDetailView(item: _place),
    );
    await tester.tap(find.text('મારા પાસપોર્ટમાં સિક્કો'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('હું પહેલાં ગયો/ગઈ છું'));
    await tester.pumpAndSettle();
    expect(find.textContaining('મુલાકાત ·'), findsOneWidget);

    final String stored = prefs.getString(VisitedPlacesController.storageKey)!;
    await _pump(tester, const YatraScreen(), <String, Object>{
      VisitedPlacesController.storageKey: stored,
    });
    await tester.scrollUntilVisible(find.text('ટેસ્ટ સ્થળ'), 200);
    expect(find.text('જ્યાં ગયા છો (1)'), findsOneWidget);
    expect(find.text('ટેસ્ટ સ્થળ'), findsOneWidget);
  });

  testWidgets('tapping a visited place again removes it', (tester) async {
    await _pump(tester, const CultureDetailView(item: _place));
    await tester.tap(find.text('મારા પાસપોર્ટમાં સિક્કો'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('હું પહેલાં ગયો/ગઈ છું'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('મુલાકાત ·'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('આ સિક્કો કાઢો'));
    await tester.pumpAndSettle();
    expect(find.text('મારા પાસપોર્ટમાં સિક્કો'), findsOneWidget);
    expect(find.text('મુલાકાત લીધેલાં સ્થળોમાંથી કાઢ્યું'), findsOneWidget);
  });

  testWidgets('Yatra explains how to add places when none are visited', (
    tester,
  ) async {
    await _pump(tester, const YatraScreen());
    final Finder hint = find.textContaining('અહીં તમારી ડાયરી બનશે');
    await tester.scrollUntilVisible(hint, 200);
    expect(hint, findsOneWidget);
  });

  testWidgets('"Want to go" keeps a place until it is visited', (tester) async {
    final SharedPreferences prefs = await _pump(
      tester,
      const CultureDetailView(item: _place),
    );
    await tester.tap(find.text('જવું છે'));
    await tester.pumpAndSettle();
    expect(find.text('જવું છે ✓'), findsOneWidget);
    expect(
      prefs.getString(WantToGoController.storageKey),
      contains('test-place'),
    );

    // Marking the visit takes it off the list, and the button goes away.
    await tester.tap(find.text('મારા પાસપોર્ટમાં સિક્કો'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('હું પહેલાં ગયો/ગઈ છું'));
    await tester.pumpAndSettle();
    expect(prefs.getString(WantToGoController.storageKey), isNull);
    expect(find.text('જવું છે ✓'), findsNothing);
    expect(find.text('જવું છે'), findsNothing);
  });

  testWidgets('crafts have no "Want to go"', (tester) async {
    await _pump(tester, const CultureDetailView(item: _craft));
    expect(find.text('જવું છે'), findsNothing);
  });

  testWidgets('Home lists recently discovered pages, not regions', (
    tester,
  ) async {
    await _pump(tester, const HomeScreen());
    expect(find.text('તાજેતરમાં શોધ્યું'), findsNothing);

    final String log = jsonEncode(<Object?>[
      JourneyEntry(
        kind: JourneyKind.culture,
        id: 'c',
        title: const LocalizedText(gu: 'ટેસ્ટ શોધ'),
        visitedAt: DateTime(2026),
      ).toJson(),
      JourneyEntry(
        kind: JourneyKind.region,
        id: 'kutch',
        visitedAt: DateTime(2026),
      ).toJson(),
    ]);
    await _pump(tester, const HomeScreen(), <String, Object>{
      JourneyController.storageKey: log,
    });
    await tester.scrollUntilVisible(
      find.text('તાજેતરમાં શોધ્યું'),
      300,
      scrollable: find
          .byWidgetPredicate(
            (Widget w) =>
                w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(find.text('ટેસ્ટ શોધ'), findsOneWidget);
  });
}
