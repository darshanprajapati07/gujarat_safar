import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/content_policy.dart';
import 'package:gujarat_safar/core/widgets/gs_references.dart';
import 'package:gujarat_safar/features/heritage/presentation/heritage_art.dart';
import 'package:gujarat_safar/features/regions/application/region_content.dart';
import 'package:gujarat_safar/features/regions/application/region_providers.dart';
import 'package:gujarat_safar/features/regions/domain/region_repository.dart';
import 'package:gujarat_safar/features/regions/presentation/region_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/region_info.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:gujarat_safar/services/firebase/doc_parsing.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only; not real places, people or numbers.
const LocalizedText _t1 = LocalizedText(gu: 'પરીક્ષણ', en: 'Test');

RegionDistrict _d(String n, {int? area, int? people, double? lat}) =>
    RegionDistrict(
      name: LocalizedText(gu: n, en: n),
      hq: LocalizedText(gu: '$n મથક', en: '$n HQ'),
      areaKm2: area,
      people2011: people,
      lat: lat,
      lng: lat == null ? null : 71,
    );

class _Repo implements RegionRepository {
  const _Repo(this.info);
  final RegionInfo info;
  @override
  Future<RegionInfo> load(Region region) async => info;
}

Future<void> _pump(
  WidgetTester tester,
  RegionInfo info, {
  RegionContent content = const <RegionShelf, List<RegionThing>>{},
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        showDraftContentProvider.overrideWithValue(false),
        regionRepositoryProvider.overrideWithValue(_Repo(info)),
        regionContentProvider.overrideWith((_, Region r) async => content),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const RegionScreen(region: Region.kutch),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('parses steps and districts, skipping broken entries', () {
    final RegionInfo info = ContentMappers.region(
      Region.kutch,
      <String, dynamic>{
        'status': 'verified',
        'tagline': <String, dynamic>{'gu': 'એક લીટી'},
        'history': <dynamic>[
          <String, dynamic>{
            'when': <String, dynamic>{'gu': 'ક્યારે', 'en': 'When'},
            'gu': 'શું',
            'en': 'What',
          },
          <String, dynamic>{'gu': 'no when'},
        ],
        'districts': <dynamic>[
          <String, dynamic>{
            'gu': 'એક',
            'en': 'One',
            'hq': <String, dynamic>{'gu': 'મથક'},
            'formed': '2013-08-15',
            'areaKm2': 100,
            'people2011': 2000,
            'lat': 23.0,
            'lng': 70.0,
          },
          <String, dynamic>{'gu': 'બે', 'lat': 23.0},
          <String, dynamic>{'en': 'no gu'},
        ],
        'references': <dynamic>['https://example.com/a'],
      },
    );
    expect(info.tagline?.gu, 'એક લીટી');
    expect(info.history, hasLength(1));
    expect(info.history.single.when.en, 'When');
    expect(info.districts, hasLength(2));
    expect(info.districts.first.formed, DateTime(2013, 8, 15));
    expect(info.districts.first.onMap, isTrue);
    expect(info.districts.last.onMap, isFalse, reason: 'needs both');
    expect(info.references, <String>['https://example.com/a']);
    expect(info.hasProfile, isTrue);
    expect(DocParsing.steps('x'), isEmpty);
  });

  test(
    'adding places keeps every other field (the Firestore reader does this)',
    () {
      final RegionInfo info = ContentMappers.region(
        Region.kutch,
        <String, dynamic>{
          'status': 'verified',
          'tagline': <String, dynamic>{'gu': 'લીટી'},
          'intro': <String, dynamic>{'gu': 'પરિચય'},
          'grouping': <String, dynamic>{'gu': 'જૂથ'},
          'land': <dynamic>[
            <String, dynamic>{'gu': 'જમીન'},
          ],
          'rivers': <dynamic>[
            <String, dynamic>{'gu': 'નદી'},
          ],
          'nature': <dynamic>[
            <String, dynamic>{'gu': 'વન'},
          ],
          'speech': <dynamic>[
            <String, dynamic>{'gu': 'બોલી'},
          ],
          'facts': <dynamic>[
            <String, dynamic>{'gu': 'હકીકત'},
          ],
          'history': <dynamic>[
            <String, dynamic>{
              'when': <String, dynamic>{'gu': 'ક'},
              'gu': 'ખ',
            },
          ],
          'districts': <dynamic>[
            <String, dynamic>{'gu': 'એક'},
          ],
          'references': <dynamic>['https://example.com/a'],
        },
      );
      final RegionInfo out = info.withPlaces(const <FeaturedItem>[
        FeaturedItem(id: 'p', title: _t1),
      ]);
      expect(out.places.single.id, 'p');
      expect(out.status, VerificationStatus.verified);
      expect(out.tagline?.gu, 'લીટી');
      expect(out.intro?.gu, 'પરિચય');
      expect(out.grouping?.gu, 'જૂથ');
      expect(out.land, hasLength(1));
      expect(out.rivers, hasLength(1));
      expect(out.nature, hasLength(1));
      expect(out.speech, hasLength(1));
      expect(out.facts, hasLength(1));
      expect(out.history, hasLength(1));
      expect(out.districts, hasLength(1));
      expect(out.references, hasLength(1));
    },
  );

  test('a total only when every district gives the number', () {
    RegionInfo of(List<RegionDistrict> d) =>
        RegionInfo(region: Region.kutch, districts: d);
    expect(
      of(<RegionDistrict>[_d('a', area: 10), _d('b', area: 5)]).areaKm2,
      15,
    );
    expect(of(<RegionDistrict>[_d('a', area: 10), _d('b')]).areaKm2, isNull);
    expect(of(const <RegionDistrict>[]).people2011, isNull);
  });

  testWidgets(
    'a verified profile: figures, sections, map, districts, shelves',
    (tester) async {
      final RegionInfo info = RegionInfo(
        region: Region.kutch,
        status: VerificationStatus.verified,
        tagline: const LocalizedText(gu: 'લીટી', en: 'Tagline line'),
        intro: const LocalizedText(gu: 'પરિચય', en: 'Intro text'),
        grouping: const LocalizedText(gu: 'જૂથ', en: 'Grouping text'),
        land: const <LocalizedText>[LocalizedText(gu: 'જમીન', en: 'Land text')],
        rivers: const <LocalizedText>[
          LocalizedText(gu: 'નદી', en: 'River one'),
        ],
        history: const <RegionStep>[
          RegionStep(
            when: LocalizedText(gu: 'પહેલાં', en: 'Long ago'),
            text: LocalizedText(gu: 'ઘટના', en: 'Something happened'),
          ),
        ],
        facts: const <LocalizedText>[LocalizedText(gu: 'હકીકત', en: 'A fact')],
        districts: <RegionDistrict>[
          _d('Alpha', area: 1000, people: 20000, lat: 23),
          _d('Beta', area: 500, people: 10000, lat: 22),
        ],
        references: const <String>['https://example.com/source'],
      );
      await _pump(
        tester,
        info,
        content: <RegionShelf, List<RegionThing>>{
          RegionShelf.places: const <RegionThing>[
            RegionThing(id: 'p1', title: _t1, route: '/culture/p1'),
          ],
        },
      );

      expect(find.text('Tagline line'), findsOneWidget);
      expect(find.text('Intro text'), findsOneWidget);
      expect(find.text('Grouping text'), findsOneWidget);
      // Totals: 2 districts, 1,500 km², 30,000 people.
      expect(find.text('2'), findsWidgets);
      expect(find.text('1,500'), findsOneWidget);
      expect(find.text('30,000'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Something happened'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Long ago'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byType(GSHeritageMap),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Headquarters: Alpha HQ'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Beta'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Beta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();
      // The picked district shows again under the map.
      expect(find.text('Beta', skipOffstage: false), findsNWidgets(2));

      await tester.scrollUntilVisible(
        find.text('Test'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Kutch in Gujarat Safar'), findsNWidgets(2));
      await tester.scrollUntilVisible(
        find.text('A fact'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        find.byType(GSReferences),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('no profile yet, but the app has content from the region', (
    tester,
  ) async {
    await _pump(
      tester,
      const RegionInfo(region: Region.kutch),
      content: <RegionShelf, List<RegionThing>>{
        RegionShelf.food: const <RegionThing>[
          RegionThing(id: 'f1', title: _t1, route: '/culture/f1'),
        ],
      },
    );
    expect(find.text('Kutch in Gujarat Safar'), findsOneWidget);
    expect(find.text('Test'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
