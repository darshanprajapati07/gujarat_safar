import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/trips/application/trips_controller.dart';
import 'package:gujarat_safar/features/trips/presentation/region_trip_card.dart';
import 'package:gujarat_safar/features/trips/presentation/trip_helpers.dart';
import 'package:gujarat_safar/l10n/app_localizations_en.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/trip.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: nothing here names a real craft, place or person.
TripStop _s(String id, {String? img}) => TripStop(
  kind: TripStopKind.culture,
  id: id,
  title: LocalizedText(gu: 'ટ-$id'),
  image: img,
);

void main() {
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
