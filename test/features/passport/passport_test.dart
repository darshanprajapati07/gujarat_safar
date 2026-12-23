import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/widgets/gs_textile_background.dart';
import 'package:gujarat_safar/features/journey/application/journey_controller.dart';
import 'package:gujarat_safar/features/journey/application/visited_places_controller.dart';
import 'package:gujarat_safar/features/passport/domain/passport.dart';
import 'package:gujarat_safar/features/passport/presentation/passport_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/visited_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: nothing here names a real craft, place or person.
JourneyEntry _e(
  JourneyKind k,
  String id, {
  String? cat,
  bool place = false,
  int day = 1,
}) => JourneyEntry(
  kind: k,
  id: id,
  title: k == JourneyKind.region
      ? null
      : LocalizedText(gu: 'ટ-$id', en: 'T-$id'),
  category: cat,
  isPlace: place,
  visitedAt: DateTime(2026, 12, day),
);

void main() {
  test('stamps come only from real visits, with their regions', () {
    final Passport p = Passport.from(
      <VisitedPlace>[
        VisitedPlace(
          id: 'p2',
          title: const LocalizedText(gu: 'સ્થળ 2'),
          visitedOn: DateTime(2026, 12, 9),
          region: Region.kutch,
        ),
        VisitedPlace(
          id: 'p1',
          title: const LocalizedText(gu: 'સ્થળ 1'),
          visitedOn: DateTime(2026, 12, 5),
          region: Region.kutch,
        ),
        // Marked before visits kept their region: found from the region's
        // list of places.
        VisitedPlace(
          id: 'old',
          title: const LocalizedText(gu: 'જૂનું'),
          visitedOn: DateTime(2026, 12, 7),
        ),
        VisitedPlace(
          id: 'lost',
          title: const LocalizedText(gu: 'ખોવાયેલું'),
          visitedOn: DateTime(2026, 12, 8),
        ),
      ],
      regionOf: const <String, Region>{'old': Region.saurashtra},
    );
    expect(p.visits.map((Stamp s) => s.id), <String>[
      'p1',
      'old',
      'lost',
      'p2',
    ]);
    expect(p.stampCount, 4);
    // A region's visa carries the day of the first visit there.
    expect(p.regions[Region.kutch], DateTime(2026, 12, 5));
    expect(p.regions[Region.saurashtra], DateTime(2026, 12, 7));
    expect(p.regions.length, 2);
    expect(p.visitsIn(Region.kutch).map((Stamp s) => s.id), <String>[
      'p1',
      'p2',
    ]);
    expect(p.visitsWithoutRegion.single.id, 'lost');

    final Map<MilestoneKind, Milestone> m = <MilestoneKind, Milestone>{
      for (final Milestone x in p.milestones) x.kind: x,
    };
    expect(m[MilestoneKind.firstVisit]!.earned, isTrue);
    expect(m[MilestoneKind.fiveVisits]!.progress, 4);
    expect(m[MilestoneKind.threeRegions]!.progress, 2);
    expect(m[MilestoneKind.allRegions]!.goal, 6);
    expect(Passport.from(const <VisitedPlace>[]).isEmpty, isTrue);
  });

  test('a visit keeps its region through storage', () {
    final VisitedPlace v = VisitedPlace(
      id: 'p',
      title: const LocalizedText(gu: 'સ્થળ'),
      visitedOn: DateTime(2026, 12, 5),
      region: Region.southGujarat,
    );
    expect(VisitedPlace.tryFromJson(v.toJson())!.region, Region.southGujarat);
    expect(
      VisitedPlace.tryFromJson(<String, Object?>{
        'id': 'p',
        'gu': 'સ્થળ',
        'on': 1,
        'r': 'nowhere',
      })!.region,
      isNull,
    );
  });

  test('reopening keeps the first date and the category', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    final JourneyController j = c.read(journeyProvider.notifier);
    await j.record(JourneyKind.culture, 'c', category: 'crafts');
    final DateTime first = c.read(journeyProvider).single.firstAt;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await j.record(JourneyKind.culture, 'c');
    final JourneyEntry e = c.read(journeyProvider).single;
    expect(e.firstAt, first);
    expect(e.visitedAt.isAfter(first), isTrue);
    expect(e.category, 'crafts');

    // And both survive storage.
    final List<Object?> stored = jsonDecode(
      prefs.getString(JourneyController.storageKey)!,
    ) as List<Object?>;
    final JourneyEntry back = JourneyEntry.tryFromJson(stored.single)!;
    expect(back.firstAt.millisecondsSinceEpoch, first.millisecondsSinceEpoch);
    expect(back.category, 'crafts');
  });

  testWidgets('passport page: visas and postmarks from visits only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{
      // Opening pages earns nothing.
      JourneyController.storageKey: jsonEncode(<Object?>[
        _e(JourneyKind.region, 'saurashtra').toJson(),
        _e(JourneyKind.culture, 'c1', cat: 'crafts').toJson(),
      ]),
      VisitedPlacesController.storageKey: jsonEncode(<Object?>[
        VisitedPlace(
          id: 'p1',
          title: const LocalizedText(gu: 'ટેસ્ટ સ્થળ'),
          visitedOn: DateTime(2026, 12, 5),
          region: Region.kutch,
        ).toJson(),
      ]),
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const PassportScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('મારો ગુજરાત પાસપોર્ટ'), findsOneWidget);
    expect(find.text('1 સિક્કો'), findsOneWidget);
    expect(find.text('1 / 6'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^કચ્છ, પ્રવેશ, ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^સૌરાષ્ટ્ર, પ્રવેશ')), findsNothing);
    expect(find.text('ટ-c1'), findsNothing);
    expect(find.text('ટેસ્ટ સ્થળ'), findsOneWidget);
    expect(find.text('પહેલી સાચી મુલાકાત'), findsOneWidget);
    expect(find.byTooltip('શેર કરો'), findsOneWidget);
    // Not black: the cloth background is drawn behind the page.
    expect(find.byType(GSTextileBackground), findsOneWidget);
  });

  testWidgets('an empty passport invites a yatra', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const PassportScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plan a yatra'), findsOneWidget);
    expect(find.byTooltip('Share'), findsNothing);
  });
}
