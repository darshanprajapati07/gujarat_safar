import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/journey/application/journey_controller.dart';
import 'package:gujarat_safar/features/journey/application/visited_places_controller.dart';
import 'package:gujarat_safar/features/passport/domain/passport.dart';
import 'package:gujarat_safar/features/passport/presentation/passport_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_category.dart';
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
  test('stamps come from the journey and real visits', () {
    final Passport p = Passport.from(
      <JourneyEntry>[
        _e(JourneyKind.region, 'kutch'),
        _e(JourneyKind.region, 'not-a-region'),
        _e(JourneyKind.culture, 'c2', cat: 'folkMusic', day: 3),
        _e(JourneyKind.culture, 'c1', cat: 'crafts', day: 2),
        _e(JourneyKind.culture, 'old'), // recorded before categories were kept
        _e(JourneyKind.culture, 'p1', cat: 'places', place: true),
        _e(JourneyKind.culture, 'x', cat: 'localProducts'),
        _e(JourneyKind.artisan, 'a1'),
        _e(JourneyKind.story, 's1'),
      ],
      <VisitedPlace>[
        VisitedPlace(
          id: 'p1',
          title: const LocalizedText(gu: 'સ્થળ'),
          visitedOn: DateTime(2026, 12, 5),
        ),
      ],
    );
    expect(p.regions.keys, <Region>[Region.kutch]);
    expect(p.traditions.map((Stamp s) => s.id), <String>['old', 'c1', 'c2']);
    expect(p.traditionsIn(CultureCategory.crafts).single.id, 'c1');
    expect(p.otherTraditions.single.id, 'old');
    expect(p.visits.single.id, 'p1'); // opening a place isn't a visit
    expect(p.artisans.single.id, 'a1');
    expect(p.storiesAndVideos, 1);
    expect(p.stampCount, 1 + 3 + 1 + 1);
    expect(p.categoriesStamped, 2);

    final Map<MilestoneKind, Milestone> m = <MilestoneKind, Milestone>{
      for (final Milestone x in p.milestones) x.kind: x,
    };
    expect(m[MilestoneKind.firstStamp]!.earned, isTrue);
    expect(m[MilestoneKind.firstVisit]!.earned, isTrue);
    expect(m[MilestoneKind.threeRegions]!.progress, 1);
    expect(m[MilestoneKind.allRegions]!.goal, 6);
    expect(
      Passport.from(const <JourneyEntry>[], const <VisitedPlace>[]).isEmpty,
      isTrue,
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

  testWidgets('passport page shows visas, stamps, empty slots, milestones', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{
      JourneyController.storageKey: jsonEncode(<Object?>[
        _e(JourneyKind.region, 'kutch').toJson(),
        _e(JourneyKind.culture, 'c1', cat: 'crafts').toJson(),
      ]),
      VisitedPlacesController.storageKey: jsonEncode(<Object?>[
        VisitedPlace(
          id: 'p1',
          title: const LocalizedText(gu: 'ટેસ્ટ સ્થળ'),
          visitedOn: DateTime(2026, 12, 5),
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
    expect(find.text('3 સિક્કા'), findsOneWidget);
    expect(find.text('1 / 6'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^કચ્છ, પ્રવેશ, ')), findsOneWidget);
    expect(find.text('ટ-c1'), findsOneWidget);
    expect(find.text('ટેસ્ટ સ્થળ'), findsOneWidget);
    // Categories with no stamp yet offer a way to find one.
    expect(find.text('હજી શોધવાનું'), findsOneWidget);
    expect(find.bySemanticsLabel('લોકસંગીત શોધો'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('હસ્તકલા શોધો')), findsNothing);
    expect(find.text('પહેલો સિક્કો'), findsOneWidget);
    expect(find.byTooltip('શેર કરો'), findsOneWidget);
  });
}
