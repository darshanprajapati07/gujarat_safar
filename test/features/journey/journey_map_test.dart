import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/journey/application/journey_controller.dart';
import 'package:gujarat_safar/features/journey/application/visited_places_controller.dart';
import 'package:gujarat_safar/features/journey/presentation/journey_map.dart';
import 'package:gujarat_safar/features/journey/presentation/journey_map_layout.dart';
import 'package:gujarat_safar/features/regions/application/region_providers.dart';
import 'package:gujarat_safar/features/regions/domain/region_repository.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/region_info.dart';
import 'package:gujarat_safar/models/visited_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only.
class _Regions implements RegionRepository {
  const _Regions();
  @override
  Future<RegionInfo> load(Region region) async => RegionInfo(
    region: region,
    places: region == Region.kutch
        ? const <FeaturedItem>[
            FeaturedItem(
              id: 'p1',
              kind: FeaturedKind.place,
              title: LocalizedText(gu: 'ટ'),
            ),
            FeaturedItem(
              id: 'p2',
              kind: FeaturedKind.place,
              title: LocalizedText(gu: 'ટ'),
            ),
          ]
        : const <FeaturedItem>[],
  );
}

void main() {
  test('each region owns its pieces, name, knots and thread point', () {
    for (final double w in <double>[280, 340, 600]) {
      final Size size = Size(w, w * GujaratMapGeometry.aspect);
      final GujaratMapShapes shapes = GujaratMapShapes.of(size);
      expect(shapes.regions.keys.toSet(), Region.values.toSet());
      for (final Region r in Region.values) {
        final RegionMarks m = GujaratMapGeometry.marks[r]!;
        for (final Offset p in <Offset>[m.label, m.knots, m.thread]) {
          expect(shapes.regionAt(shapes.at(p)), r, reason: '$r at $p, w=$w');
        }
      }
      // The sea is outside every region.
      for (final Offset p in GujaratMapGeometry.waves) {
        expect(shapes.regionAt(shapes.at(p)), isNull, reason: 'wave $p');
      }
    }
  });

  testWidgets('map: explored state, tap opens the region, thread finishes', (
    tester,
  ) async {
    Region? opened;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: JourneyMap(
              exploredInOrder: const <Region>[Region.kutch, Region.saurashtra],
              visitedCounts: const <Region, int>{Region.kutch: 2},
              onOpen: (Region r) => opened = r,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(); // thread animation completes
    expect(
      find.bySemanticsLabel('કચ્છ, શોધ્યું, 2 સ્થળોની મુલાકાત'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('^દક્ષિણ ગુજરાત, હજી શોધવાનું બાકી')),
      findsOneWidget,
    );
    await tester.tap(find.text('સૌરાષ્ટ્ર'));
    expect(opened, Region.saurashtra);
  });

  test('order: first explored first; visited counted per region', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      JourneyController.storageKey: jsonEncode(<Object?>[
        JourneyEntry(
          kind: JourneyKind.region,
          id: 'saurashtra',
          visitedAt: DateTime(2026, 3),
        ).toJson(),
        JourneyEntry(
          kind: JourneyKind.culture,
          id: 'x',
          visitedAt: DateTime(2026, 2),
        ).toJson(),
        JourneyEntry(
          kind: JourneyKind.region,
          id: 'kutch',
          visitedAt: DateTime(2026),
        ).toJson(),
      ]),
      VisitedPlacesController.storageKey: jsonEncode(<Object?>[
        VisitedPlace(
          id: 'p1',
          title: const LocalizedText(gu: 'ટ'),
          visitedOn: DateTime(2026),
        ).toJson(),
        VisitedPlace(
          id: 'elsewhere',
          title: const LocalizedText(gu: 'ટ'),
          visitedOn: DateTime(2026),
        ).toJson(),
      ]),
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        regionRepositoryProvider.overrideWithValue(const _Regions()),
      ],
    );
    addTearDown(c.dispose);
    expect(c.read(exploredRegionOrderProvider), <Region>[
      Region.kutch,
      Region.saurashtra,
    ]);

    final ProviderSubscription<Map<Region, int>> sub = c.listen(
      visitedByRegionProvider,
      (_, _) {},
    );
    for (final Region r in Region.values) {
      await c.read(regionInfoProvider(r).future);
    }
    expect(sub.read(), <Region, int>{Region.kutch: 1});
  });
}
