import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/features/journey/application/reminders.dart';
import 'package:gujarat_safar/features/journey/domain/yatra_finder.dart';
import 'package:gujarat_safar/features/trips/domain/trip_checks.dart';
import 'package:gujarat_safar/features/trips/domain/trip_code.dart';
import 'package:gujarat_safar/features/trips/domain/trip_kit.dart';
import 'package:gujarat_safar/l10n/app_localizations_en.dart';
import 'package:gujarat_safar/models/heritage_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/place_info.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/trip.dart';

// Test data only: ids and points are made up, except the permit ids, which
// are the app's own entries the rules are about.
TripStop _s(String id, {bool place = true}) => TripStop(
  kind: TripStopKind.culture,
  id: id,
  title: LocalizedText(gu: 'સ્થળ $id', en: 'PLACE $id'),
  isPlace: place,
);

Trip _trip(List<List<TripStop>> days, {DateTime? start}) => Trip(
  id: 't1',
  title: 'TEST TRIP',
  days: days,
  startDate: start,
  updatedAt: DateTime(2026, 1, 1),
);

void main() {
  group('before you go', () {
    final Map<String, StopFacts> facts = <String, StopFacts>{
      'pl-gir': const StopFacts(
        lat: 21.1,
        lng: 70.8,
        region: Region.saurashtra,
        months: <int>[1, 2, 3, 4, 5, 11, 12],
        placeKind: PlKind.wildlife,
      ),
      'a': const StopFacts(lat: 23.0, lng: 72.6, region: Region.centralGujarat),
      'b': const StopFacts(
        lat: 23.25,
        lng: 69.67,
        region: Region.kutch,
        months: <int>[11, 12, 1, 2],
        placeKind: PlKind.desert,
      ),
      't': const StopFacts(lat: 23.0, lng: 72.6, heritageKind: HerKind.temple),
    };

    test('no dates: asks for them, still names the permit', () {
      final List<TripCheck> c = tripChecks(
        _trip(<List<TripStop>>[
          <TripStop>[_s('pl-gir')],
        ]),
        facts,
      );
      expect(c.map((TripCheck x) => x.kind), contains(CheckKind.noDates));
      expect(c.map((TripCheck x) => x.kind), contains(CheckKind.permit));
      expect(c.map((TripCheck x) => x.kind), isNot(contains(CheckKind.closed)));
    });

    test('Gir in July is closed; in December it is fine', () {
      final List<TripCheck> july = tripChecks(
        _trip(<List<TripStop>>[
          <TripStop>[_s('pl-gir')],
        ], start: DateTime(2027, 7, 10)),
        facts,
      );
      expect(july.first.kind, CheckKind.closed);
      expect(july.first.level, CheckLevel.warn);
      final List<TripCheck> dec = tripChecks(
        _trip(<List<TripStop>>[
          <TripStop>[_s('pl-gir')],
        ], start: DateTime(2027, 12, 10)),
        facts,
      );
      expect(
        dec.map((TripCheck x) => x.kind),
        isNot(contains(CheckKind.closed)),
      );
      expect(
        dec.map((TripCheck x) => x.kind),
        isNot(contains(CheckKind.offSeason)),
      );
    });

    test('16 Oct is open again; 15 Oct still closed', () {
      List<CheckKind> on(DateTime d) => tripChecks(
        _trip(<List<TripStop>>[
          <TripStop>[_s('pl-gir')],
        ], start: d),
        facts,
      ).map((TripCheck x) => x.kind).toList();
      expect(on(DateTime(2027, 10, 15)), contains(CheckKind.closed));
      expect(on(DateTime(2027, 10, 16)), isNot(contains(CheckKind.closed)));
    });

    test('off season, a long day, heat and temples', () {
      final List<TripCheck> c = tripChecks(
        _trip(<List<TripStop>>[
          <TripStop>[_s('a'), _s('b'), _s('t')],
        ], start: DateTime(2027, 5, 1)),
        facts,
      );
      final List<CheckKind> kinds = c.map((TripCheck x) => x.kind).toList();
      expect(kinds, contains(CheckKind.offSeason));
      expect(kinds, contains(CheckKind.longDay));
      expect(kinds, contains(CheckKind.heat));
      expect(kinds, contains(CheckKind.temples));
      // Warnings come first.
      expect(c.first.level, CheckLevel.warn);
      final TripCheck long = c.firstWhere(
        (TripCheck x) => x.kind == CheckKind.longDay,
      );
      expect(long.km! % 5, 0);
      expect(long.km, greaterThan(250));
    });

    test('an empty trip has no checks', () {
      expect(tripChecks(_trip(<List<TripStop>>[<TripStop>[]]), facts), isEmpty);
    });
  });

  group('toolkit', () {
    test('the bill is split fairly with the fewest payments', () {
      const TripKit kit = TripKit(
        people: <String>['A', 'B', 'C'],
        expenses: <Expense>[
          Expense(
            id: '1',
            what: 'bus',
            rupees: 900,
            kind: SpendKind.travel,
            paidBy: 0,
          ),
          Expense(
            id: '2',
            what: 'food',
            rupees: 300,
            kind: SpendKind.food,
            paidBy: 1,
          ),
        ],
      );
      expect(kit.total, 1200);
      expect(kit.balancesPaise().reduce((int a, int b) => a + b), 0);
      final List<Settlement> s = kit.settle();
      // Each owes 400: B pays A 100, C pays A 400.
      expect(s, hasLength(2));
      expect(s, contains((from: 2, to: 0, rupees: 400)));
      expect(s, contains((from: 1, to: 0, rupees: 100)));
    });

    test('uneven rupees still add up, and the kit survives a round trip', () {
      const TripKit kit = TripKit(
        people: <String>['A', 'B', 'C'],
        expenses: <Expense>[
          Expense(
            id: '1',
            what: 'x',
            rupees: 100,
            kind: SpendKind.other,
            paidBy: 0,
          ),
        ],
        packing: <PackLine>[
          PackLine(item: PackItem.idCard, packed: true),
          PackLine(text: 'Kite'),
        ],
        started: true,
      );
      expect(kit.balancesPaise().reduce((int a, int b) => a + b), 0);
      final TripKit back = TripKit.fromJson(kit.toJson());
      expect(back.people, kit.people);
      expect(back.expenses.single.rupees, 100);
      expect(back.packing.map((PackLine l) => l.key), <String>[
        'i:idCard',
        't:Kite',
      ]);
      expect(back.packedCount, 1);
      expect(back.started, isTrue);
    });

    test('bad stored data is dropped', () {
      final TripKit k = TripKit.fromJson(<String, Object?>{
        'people': <Object?>['A'],
        'spend': <Object?>[
          <String, Object?>{'id': 'x', 'w': 'a', 'r': -5, 'k': 'food', 'by': 0},
          <String, Object?>{'id': 'y', 'w': 'a', 'r': 5, 'k': 'food', 'by': 3},
          <String, Object?>{'id': 'z', 'w': 'a', 'r': 5, 'k': 'nope', 'by': 0},
        ],
        'pack': <Object?>[
          <String, Object?>{'i': 'nope'},
          7,
        ],
      });
      expect(k.expenses, isEmpty);
      expect(k.packing, isEmpty);
    });

    test('packing groups follow months and stops', () {
      final Map<String, StopFacts> f = <String, StopFacts>{
        'w': const StopFacts(placeKind: PlKind.wildlife),
        'd': const StopFacts(placeKind: PlKind.desert),
      };
      final List<PackGroup> winter = packGroupsFor(
        _trip(<List<TripStop>>[
          <TripStop>[_s('w'), _s('d')],
        ], start: DateTime(2027, 12, 20)),
        f,
      );
      expect(
        winter,
        containsAll(<PackGroup>[
          PackGroup.always,
          PackGroup.winter,
          PackGroup.wildlife,
          PackGroup.desert,
        ]),
      );
      expect(winter, isNot(contains(PackGroup.monsoon)));
      final List<PackGroup> undated = packGroupsFor(
        _trip(<List<TripStop>>[<TripStop>[]]),
        f,
      );
      expect(
        undated,
        containsAll(<PackGroup>[
          PackGroup.winter,
          PackGroup.summer,
          PackGroup.monsoon,
        ]),
      );
    });

    test('ID-like numbers are caught; a PNR is fine', () {
      expect(looksLikeIdNumber('4111 1111 1111 1111'), isTrue);
      expect(looksLikeIdNumber('1234-5678-9012'), isTrue);
      expect(looksLikeIdNumber('PNR 4512345678'), isFalse);
      expect(looksLikeIdNumber('Seat 23, coach B2'), isFalse);
    });
  });

  group('trip code', () {
    test('a plan goes across and comes back the same', () {
      final Trip t = _trip(<List<TripStop>>[
        <TripStop>[_s('a'), _s('b', place: false)],
        <TripStop>[_s('c')],
      ], start: DateTime(2027, 1, 5));
      final String code = TripCode.encode(t)!;
      expect(code, startsWith(TripCode.prefix));
      final plan = TripCode.decode(code)!;
      expect(plan.title, 'TEST TRIP');
      expect(plan.start, DateTime(2027, 1, 5));
      expect(
        plan.days.map(
          (List<TripStop> d) => d.map((TripStop s) => s.id).toList(),
        ),
        <List<String>>[
          <String>['a', 'b'],
          <String>['c'],
        ],
      );
      expect(plan.days.first.first.isPlace, isTrue);
      expect(plan.days.first.last.isPlace, isFalse);
      expect(plan.days.first.first.title.en, 'PLACE a');
    });

    test('other codes and broken ones are refused', () {
      expect(TripCode.decode('https://example.com'), isNull);
      expect(TripCode.decode('${TripCode.prefix}!!!'), isNull);
      expect(TripCode.decode(TripCode.prefix), isNull);
    });

    test('a trip with done ticks keeps them in its own JSON', () {
      final Trip t = _trip(<List<TripStop>>[
        <TripStop>[_s('a')],
      ]).copyWith(done: <String>{'culture:a'});
      final Trip back = Trip.tryFromJson(t.toJson())!;
      expect(back.isDone(_s('a')), isTrue);
    });
  });

  group('reminders', () {
    test(
      'three days before, the evening before, and two days before a fair',
      () {
        final List<Reminder> r = planReminders(
          trips: <Trip>[
            _trip(<List<TripStop>>[<TripStop>[]], start: DateTime(2027, 3, 10)),
            _trip(<List<TripStop>>[<TripStop>[]]),
          ],
          fairs: const <Never>[],
          now: DateTime(2027, 3, 1),
          l10n: AppLocalizationsEn(),
        );
        expect(r.map((Reminder x) => x.at), <DateTime>[
          DateTime(2027, 3, 7, 9),
          DateTime(2027, 3, 9, 18),
        ]);
        expect(r.first.title, contains('TEST TRIP'));
        expect(r.map((Reminder x) => x.id).toSet(), hasLength(2));
      },
    );

    test('nothing in the past', () {
      expect(
        planReminders(
          trips: <Trip>[
            _trip(<List<TripStop>>[<TripStop>[]], start: DateTime(2027, 3, 10)),
          ],
          fairs: const <Never>[],
          now: DateTime(2027, 3, 9, 20),
          l10n: AppLocalizationsEn(),
        ),
        isEmpty,
      );
    });
  });

  group('finder', () {
    FinderPlace p(
      String id,
      double lat,
      double lng, {
      List<int> months = const <int>[],
      PlKind? kind,
      HerKind? her,
    }) => FinderPlace(
      id: id,
      title: LocalizedText(gu: id, en: id),
      lat: lat,
      lng: lng,
      months: months,
      placeKind: kind,
      heritageKind: her,
    );
    final List<FinderPlace> all = <FinderPlace>[
      p('near', 23.05, 72.6, kind: PlKind.lake),
      p('far', 21.0, 70.0, kind: PlKind.wildlife),
      p('winter', 23.1, 72.6, months: <int>[12, 1], kind: PlKind.desert),
      p('temple', 23.02, 72.58, her: HerKind.temple),
    ];
    const ({double lat, double lng}) home = (lat: 23.0, lng: 72.6);

    test('reach, month and likes filter; nearest first', () {
      final List<(FinderPlace, double?)> one = findPlaces(
        all,
        days: 1,
        month: 6,
        from: home,
      );
      expect(one.map(((FinderPlace, double?) x) => x.$1.id), <String>[
        'temple',
        'near',
      ]);
      final List<(FinderPlace, double?)> five = findPlaces(
        all,
        days: 5,
        month: 12,
        from: home,
        interests: <Interest>{Interest.wildlife, Interest.desert},
      );
      expect(five.map(((FinderPlace, double?) x) => x.$1.id), <String>[
        'winter',
        'far',
      ]);
    });

    test('a trip is cut into days in a sensible order', () {
      final List<List<TripStop>> days = planDays(
        <FinderPlace>[all[1], all[0], all[3]],
        days: 2,
        from: home,
      );
      expect(days, hasLength(2));
      expect(days.first.map((TripStop s) => s.id), <String>['temple', 'near']);
      expect(days.last.single.id, 'far');
    });
  });
}
