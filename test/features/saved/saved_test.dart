import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/saved/application/saved_culture_controller.dart';
import 'package:gujarat_safar/features/saved/application/saved_items_provider.dart';
import 'package:gujarat_safar/features/saved/application/saved_snapshots_controller.dart';
import 'package:gujarat_safar/features/saved/presentation/saved_backfill.dart';
import 'package:gujarat_safar/features/saved/presentation/saved_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/saved_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only; not real content.
SavedItem _snap(SavedKind kind, String id, String title, int at) => SavedItem(
  kind: kind,
  id: id,
  title: LocalizedText(gu: title),
  savedAt: DateTime.fromMillisecondsSinceEpoch(at),
);

Map<String, Object> _initial() => <String, Object>{
  'saved_culture_ids': <String>['a'],
  'saved_story_ids': <String>['b'],
  'saved_product_ids': <String>['legacy'],
  SavedSnapshotsController.storageKey: jsonEncode(<Object?>[
    _snap(SavedKind.culture, 'a', 'TEST A', 1000).toJson(),
    _snap(SavedKind.story, 'b', 'TEST B', 2000).toJson(),
  ]),
};

Future<(ProviderContainer, SharedPreferences)> _container([
  Map<String, Object> initial = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final ProviderContainer c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return (c, prefs);
}

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  Map<String, Object> initial,
) async {
  // A phone-sized screen, tall enough to show the list under the chest.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('SavedItem round-trips and drops malformed data', () {
    final SavedItem back = SavedItem.tryFromJson(
      _snap(SavedKind.video, 'v', 'TEST', 5).toJson(),
    )!;
    expect(back.kind, SavedKind.video);
    expect(back.title?.gu, 'TEST');
    expect(back.savedAt, DateTime.fromMillisecondsSinceEpoch(5));
    expect(SavedItem.tryFromJson('x'), isNull);
    expect(
      SavedItem.tryFromJson(<String, Object>{'kind': 'nope', 'id': 'a'}),
      isNull,
    );
  });

  test('saving with a title stores a snapshot; unsaving removes it', () async {
    final (ProviderContainer c, SharedPreferences prefs) = await _container();
    final n = c.read(savedCultureIdsProvider.notifier);

    await n.toggle('a', title: const LocalizedText(gu: 'TEST'));
    expect(prefs.getStringList('saved_culture_ids'), <String>['a']);
    expect(c.read(savedSnapshotsProvider)['culture:a']?.title?.gu, 'TEST');

    await n.toggle('a');
    expect(prefs.getStringList('saved_culture_ids'), isEmpty);
    expect(c.read(savedSnapshotsProvider), isEmpty);
  });

  test('list is newest first, with older ID-only saves last', () async {
    final (ProviderContainer c, _) = await _container(_initial());
    final List<SavedItem> items = c.read(savedItemsProvider);

    expect(items.map((SavedItem i) => i.id), <String>['b', 'a', 'legacy']);
    expect(items.last.title, isNull);
  });

  testWidgets('empty collection shows one honest empty state', (tester) async {
    await _pump(tester, const SavedScreen(), <String, Object>{});

    expect(find.text('હજી કંઈ સાચવ્યું નથી'), findsOneWidget);
    expect(find.text('મારો પટારો'), findsOneWidget);
    // No count, search or share on an empty chest.
    expect(find.textContaining('વસ્તુ સાચવી'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    // The shortcuts to cart, orders and trips are still there.
    expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
  });

  testWidgets('sections, fallback row, remove and undo', (tester) async {
    await _pump(tester, const SavedScreen(), _initial());

    expect(find.text('3 વસ્તુ સાચવી'), findsOneWidget);
    expect(find.text('TEST A'), findsOneWidget);
    expect(find.text('TEST B'), findsOneWidget);
    expect(find.text('વિગતો સાચવાઈ નથી, ખોલવા ટેપ કરો'), findsOneWidget);
    // Filed by kind until a tradition's category loads.
    expect(find.textContaining('સાચવેલી કળા'), findsWidgets);

    // Newest first: B, then A, then the older save.
    await tester.tap(find.byTooltip('સાચવેલું કાઢો').at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('સાચવેલામાંથી કાઢ્યું'), findsOneWidget);
    expect(find.text('TEST A'), findsNothing);
    expect(find.text('2 વસ્તુ સાચવી'), findsOneWidget);

    await tester.tap(find.text('પાછું લાવો'));
    await tester.pumpAndSettle();

    expect(find.text('TEST A'), findsOneWidget);
    expect(find.text('3 વસ્તુ સાચવી'), findsOneWidget);
  });

  testWidgets('search and the kind chips narrow the list', (tester) async {
    await _pump(tester, const SavedScreen(), _initial());

    await tester.enterText(find.byType(TextField), 'test b');
    await tester.pump();
    expect(find.text('TEST B'), findsOneWidget);
    expect(find.text('TEST A'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('આ શોધમાં કંઈ મળ્યું નહીં'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(ChoiceChip, 'સાચવેલી વાર્તાઓ અને વિડિઓ · ૧'),
    );
    await tester.pump();
    expect(find.text('TEST B'), findsOneWidget);
    expect(find.text('TEST A'), findsNothing);
  });

  testWidgets('swiping a row removes it', (tester) async {
    await _pump(tester, const SavedScreen(), _initial());
    await tester.drag(find.text('TEST B'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('TEST B'), findsNothing);
    expect(find.text('2 વસ્તુ સાચવી'), findsOneWidget);
  });

  testWidgets('opening an older save backfills its title', (tester) async {
    await _pump(
      tester,
      const SavedBackfill(
        kind: SavedKind.culture,
        id: 'a',
        title: LocalizedText(gu: 'TEST A'),
        child: SizedBox(),
      ),
      <String, Object>{
        'saved_culture_ids': <String>['a'],
      },
    );

    final ProviderContainer c = ProviderScope.containerOf(
      tester.element(find.byType(SavedBackfill)),
    );
    expect(c.read(savedSnapshotsProvider)['culture:a']?.title?.gu, 'TEST A');
  });

  testWidgets('backfill does nothing for an item that is not saved', (
    tester,
  ) async {
    await _pump(
      tester,
      const SavedBackfill(
        kind: SavedKind.culture,
        id: 'a',
        title: LocalizedText(gu: 'TEST A'),
        child: SizedBox(),
      ),
      <String, Object>{},
    );

    final ProviderContainer c = ProviderScope.containerOf(
      tester.element(find.byType(SavedBackfill)),
    );
    expect(c.read(savedSnapshotsProvider), isEmpty);
  });
}
