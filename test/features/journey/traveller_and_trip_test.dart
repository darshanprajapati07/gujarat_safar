import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/journey/domain/traveller_level.dart';
import 'package:gujarat_safar/features/passport/domain/passport.dart';
import 'package:gujarat_safar/features/trips/application/trips_controller.dart';
import 'package:gujarat_safar/features/trips/presentation/region_trip_card.dart';
import 'package:gujarat_safar/features/trips/presentation/trip_helpers.dart';
import 'package:gujarat_safar/l10n/app_localizations_en.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/trip.dart';
import 'package:gujarat_safar/models/visited_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: nothing here names a real craft, place or person.
JourneyEntry _e(JourneyKind k, String id, {String? cat}) => JourneyEntry(
  kind: k,
  id: id,
  title: k == JourneyKind.region ? null : LocalizedText(gu: 'ટ-$id'),
  category: cat,
  visitedAt: DateTime(2026, 12, 1),
);

VisitedPlace _v(String id) => VisitedPlace(
  id: id,
  title: LocalizedText(gu: 'સ્થળ $id'),
  visitedOn: DateTime(2026, 12, 2),
);

TripStop _s(String id, {String? img}) => TripStop(
  kind: TripStopKind.culture,
  id: id,
  title: LocalizedText(gu: 'ટ-$id'),
  image: img,
);

void main() {
  group('traveller level', () {
    test('a new user is level 1 with no points', () {
      final TravellerProgress p = TravellerProgress.from(
        Passport.from(const <JourneyEntry>[], const <VisitedPlace>[]),
      );
      expect(p.points, 0);
      expect(p.level, 0);
      expect(p.toNext, 5);
      expect(p.levelFraction, 0);
    });

    test('regions, categories, visits and pages add up', () {
      final TravellerProgress p = TravellerProgress.from(
        Passport.from(
          <JourneyEntry>[
            _e(JourneyKind.region, 'kutch'),
            _e(JourneyKind.region, 'saurashtra'),
            _e(JourneyKind.culture, 'c1', cat: 'crafts'),
            _e(JourneyKind.culture, 'c2', cat: 'crafts'),
            _e(JourneyKind.culture, 'c3', cat: 'food'),
            _e(JourneyKind.artisan, 'a1'),
          ],
          <VisitedPlace>[_v('p1')],
        ),
      );
      // 2 regions × 3 + 2 categories × 2 + 1 visit × 4 + 3 traditions
      // + 1 artisan + 1 tradition stamp for the visit.
      expect(p.regions, 2);
      expect(p.categories, 2);
      expect(p.visits, 1);
      expect(p.points, 6 + 4 + 4 + 3 + 1);
      expect(p.level, 2); // 15+ points
      expect(p.toNext, 30 - p.points);
    });

    test('the top level has nothing left to reach', () {
      final TravellerProgress p = TravellerProgress.from(
        Passport.from(const <JourneyEntry>[], <VisitedPlace>[
          for (int i = 0; i < 25; i++) _v('p$i'),
        ]),
      );
      expect(p.points, greaterThanOrEqualTo(80));
      expect(p.isTop, isTrue);
      expect(p.toNext, 0);
      expect(p.levelFraction, 1);
    });
  });

  group('trip countdown', () {
    final Trip trip = Trip(
      id: 't',
      title: 'T',
      startDate: DateTime(2026, 12, 20),
      days: <List<TripStop>>[<TripStop>[], <TripStop>[], <TripStop>[]],
      updatedAt: DateTime(2026),
    );
    final AppLocalizationsEn l10n = AppLocalizationsEn();

    test('before, during and after', () {
      expect(tripPhase(trip, DateTime(2026, 12, 8, 23)), (
        TripPhase.upcoming,
        12,
      ));
      expect(
        tripPhaseLabel(l10n, trip, DateTime(2026, 12, 8)),
        'Starts in 12 days',
      );
      expect(
        tripPhaseLabel(l10n, trip, DateTime(2026, 12, 19)),
        'Starts tomorrow',
      );
      expect(tripPhase(trip, DateTime(2026, 12, 20, 9)), (
        TripPhase.ongoing,
        0,
      ));
      expect(
        tripPhaseLabel(l10n, trip, DateTime(2026, 12, 21)),
        'Today is day 2 of 3',
      );
      expect(tripPhase(trip, DateTime(2026, 12, 23)), (TripPhase.finished, 0));
      expect(
        tripPhaseLabel(l10n, trip, DateTime(2026, 12, 23)),
        'Trip completed',
      );
    });

    test('no dates, no label', () {
      expect(
        tripPhaseLabel(
          l10n,
          trip.copyWith(clearStartDate: true),
          DateTime(2026),
        ),
        isNull,
      );
    });
  });

  group('trip photos', () {
    test('stop photos round-trip; only https is kept', () {
      final TripStop s = _s('a', img: 'https://example.invalid/a.jpg');
      expect(TripStop.tryFromJson(s.toJson())!.image, s.image);
      expect(
        TripStop.tryFromJson(
          _s('b', img: 'http://example.invalid/b.jpg').toJson(),
        )!.image,
        isNull,
      );
    });

    test('the cover is the first stop with a photo', () {
      final Trip t = Trip(
        id: 't',
        title: 'T',
        days: <List<TripStop>>[
          <TripStop>[_s('a')],
          <TripStop>[_s('b', img: 'https://example.invalid/b.jpg')],
        ],
        updatedAt: DateTime(2026),
      );
      expect(t.coverImage, 'https://example.invalid/b.jpg');
    });
  });

  group('trip from a region', () {
    test('places are split three a day, in order', () {
      final List<List<TripStop>> days = regionTripDays(<FeaturedItem>[
        for (int i = 0; i < 7; i++)
          FeaturedItem(
            id: 'p$i',
            title: LocalizedText(gu: 'સ્થળ $i'),
            imageUrl: 'https://example.invalid/$i.jpg',
          ),
      ]);
      expect(days.map((List<TripStop> d) => d.length), <int>[3, 3, 1]);
      expect(days.first.first.id, 'p0');
      expect(days.last.single.id, 'p6');
      expect(days.first.first.isPlace, isTrue);
      expect(days.first.first.image, 'https://example.invalid/0.jpg');
    });

    test('createWithDays saves a ready trip', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      final String? id = await c.read(tripsProvider.notifier).createWithDays(
        'Region trip',
        <List<TripStop>>[
          <TripStop>[_s('a'), _s('b')],
          <TripStop>[_s('c')],
        ],
      );
      final Trip t = c.read(tripProvider(id!))!;
      expect(t.title, 'Region trip');
      expect(t.days.length, 2);
      expect(t.stopCount, 3);
    });
  });
}
