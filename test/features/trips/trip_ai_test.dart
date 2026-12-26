import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/trips/application/trip_ai.dart';
import 'package:gujarat_safar/features/trips/domain/ai_plan.dart';
import 'package:gujarat_safar/features/trips/domain/trip_checks.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:shared_preferences/shared_preferences.dart';

AiPlace _p(
  String id,
  double lat,
  double lng, {
  List<int> months = const <int>[],
}) => AiPlace(
  id: id,
  name: id,
  facts: StopFacts(lat: lat, lng: lng, region: Region.kutch, months: months),
);

class _FakeAi implements TripAiModel {
  _FakeAi(this.answer);

  final String Function(AiTask, String) answer;
  final List<String> prompts = <String>[];

  @override
  Future<String> run(AiTask task, String prompt) async {
    prompts.add(prompt);
    return answer(task, prompt);
  }
}

Future<ProviderContainer> _container(TripAiModel? model) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final ProviderContainer c = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      tripAiModelProvider.overrideWithValue(model),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  final Set<String> ids = <String>{'a', 'b', 'c'};

  group('parsePlan', () {
    test('accepts a plan that uses every place once', () {
      final AiPlan? p = parsePlan(
        jsonEncode(<String, Object?>{
          'days': <Object?>[
            <String, Object?>{
              'stops': <String>['a', 'b'],
              'note': 'Start early',
            },
            <String, Object?>{
              'stops': <String>['c'],
              'note': '',
            },
          ],
          'summary': 'Two easy days',
        }),
        ids: ids,
        maxDays: 2,
      );
      expect(p, isNotNull);
      expect(p!.days, <List<String>>[
        <String>['a', 'b'],
        <String>['c'],
      ]);
      expect(p.notes.first, 'Start early');
      expect(p.summary, 'Two easy days');
    });

    test('accepts places the AI left out, with the reason', () {
      final AiPlan? p = parsePlan(
        '```json\n{"days":[{"stops":["a","b"]}],'
        '"skipped":[{"id":"c","reason":"Closed in July"}]}\n```',
        ids: ids,
        maxDays: 3,
      );
      expect(p!.skipped, <String, String>{'c': 'Closed in July'});
    });

    test('refuses made-up, repeated or missing places, and too many days', () {
      String plan(List<List<String>> days) => jsonEncode(<String, Object?>{
        'days': <Object?>[
          for (final List<String> d in days) <String, Object?>{'stops': d},
        ],
      });
      expect(
        parsePlan(
          plan(<List<String>>[
            <String>['a', 'b', 'x'],
          ]),
          ids: ids,
          maxDays: 2,
        ),
        isNull,
      );
      expect(
        parsePlan(
          plan(<List<String>>[
            <String>['a', 'b'],
            <String>['b', 'c'],
          ]),
          ids: ids,
          maxDays: 2,
        ),
        isNull,
      );
      expect(
        parsePlan(
          plan(<List<String>>[
            <String>['a', 'b'],
          ]),
          ids: ids,
          maxDays: 2,
        ),
        isNull,
      );
      expect(
        parsePlan(
          plan(<List<String>>[
            <String>['a'],
            <String>['b'],
            <String>['c'],
          ]),
          ids: ids,
          maxDays: 2,
        ),
        isNull,
      );
      expect(parsePlan('not json', ids: ids, maxDays: 2), isNull);
    });
  });

  test('parseFill keeps only known candidates, at most three', () {
    expect(
      parseFill('{"picks":[{"id":"a","reason":"Close by"}]}', candidates: ids),
      <String, String>{'a': 'Close by'},
    );
    expect(parseFill('{"picks":[{"id":"z"}]}', candidates: ids), isNull);
  });

  test('parseNotes wants one note per day', () {
    expect(parseNotes('{"notes":["x","y"]}', days: 2), <String>['x', 'y']);
    expect(parseNotes('{"notes":["x"]}', days: 2), isNull);
  });

  test('nearby candidates: close, good this month, not in the trip', () {
    final List<AiPlace> got = nearbyCandidates(
      day: <AiPlace>[_p('a', 23.25, 69.66)],
      all: <AiPlace>[
        _p('a', 23.25, 69.66),
        _p('near', 23.30, 69.70),
        _p('far', 22.0, 70.5),
        _p('offSeason', 23.26, 69.67, months: <int>[1, 2]),
      ],
      inTrip: <String>{'a'},
      month: 7,
    );
    expect(<String>[for (final AiPlace p in got) p.id], <String>['near']);
  });

  test('the prompt has only place data and the distances', () {
    final String prompt = planPrompt(
      places: <AiPlace>[_p('a', 23.25, 69.66), _p('b', 23.30, 69.70)],
      days: 2,
      month: 12,
      lang: AiLang.gu,
    );
    expect(prompt, contains('"distancesKm"'));
    expect(prompt, contains('a|b'));
    expect(prompt, contains('Gujarati'));
  });

  group('TripAi', () {
    final List<AiPlace> places = <AiPlace>[
      _p('a', 23.25, 69.66),
      _p('b', 23.30, 69.70),
    ];

    test('returns the checked plan from the model', () async {
      final _FakeAi fake = _FakeAi(
        (_, _) => '{"days":[{"stops":["b","a"],"note":"n"}]}',
      );
      final ProviderContainer c = await _container(fake);
      final AiResult<AiPlan> r = await c
          .read(tripAiProvider)
          .plan(places: places, days: 2, lang: AiLang.en);
      expect(r.value!.days.single, <String>['b', 'a']);
      expect(fake.prompts.single, contains('"a"'));
    });

    test('a bad answer falls back instead of being used', () async {
      final ProviderContainer c = await _container(
        _FakeAi((_, _) => '{"days":[{"stops":["a","zzz"]}]}'),
      );
      final AiResult<AiPlan> r = await c
          .read(tripAiProvider)
          .plan(places: places, days: 2, lang: AiLang.en);
      expect(r.value, isNull);
      expect(r.miss, AiMiss.failed);
    });

    test('no model means AI is off', () async {
      final ProviderContainer c = await _container(null);
      final AiResult<AiPlan> r = await c
          .read(tripAiProvider)
          .plan(places: places, days: 2, lang: AiLang.en);
      expect(r.miss, AiMiss.off);
    });

    test('each phone gets a daily limit', () async {
      final _FakeAi fake = _FakeAi((_, _) => '{"days":[{"stops":["a","b"]}]}');
      final ProviderContainer c = await _container(fake);
      final TripAi ai = c.read(tripAiProvider);
      for (int i = 0; i < aiCallsPerDay; i++) {
        await ai.plan(places: places, days: 1, lang: AiLang.en);
      }
      final AiResult<AiPlan> r = await ai.plan(
        places: places,
        days: 1,
        lang: AiLang.en,
      );
      expect(r.miss, AiMiss.limit);
      expect(fake.prompts.length, aiCallsPerDay);
    });
  });

  group('keepFarPlaces', () {
    final List<AiPlace> places = <AiPlace>[
      _p('ahmedabad', 23.02, 72.57),
      _p('pl-gir', 21.12, 70.82),
      _p('somnath', 20.89, 70.40),
      _p('veraval', 20.91, 70.37),
    ];
    const AiPlan plan = AiPlan(
      days: <List<String>>[
        <String>['ahmedabad'],
      ],
      notes: <String>['n'],
      skipped: <String, String>{
        'pl-gir': 'Closed',
        'somnath': 'Too far',
        'veraval': 'Too far',
      },
      summary: 'A 1-day trip',
    );

    test('only closures stay left out; far places get a spare day', () {
      final AiPlan p = keepFarPlaces(
        plan,
        places: places,
        month: 7,
        maxDays: 3,
      );
      expect(p.skipped.keys, <String>['pl-gir']);
      expect(p.days, <List<String>>[
        <String>['ahmedabad'],
        <String>['somnath', 'veraval'],
      ]);
      expect(p.notes.length, p.days.length);
      expect(p.summary, isEmpty);
    });

    test('with no spare day they join the nearest day', () {
      final AiPlan p = keepFarPlaces(
        plan,
        places: places,
        month: 7,
        maxDays: 1,
      );
      expect(p.days.single, <String>['ahmedabad', 'somnath', 'veraval']);
    });

    test('without a month nothing may be left out', () {
      final AiPlan p = keepFarPlaces(plan, places: places, maxDays: 3);
      expect(p.skipped, isEmpty);
    });
  });

  test('rearrange sends the current days; planKm adds the hops', () {
    final String prompt = planPrompt(
      places: <AiPlace>[_p('a', 23.0, 72.5), _p('b', 21.0, 70.5)],
      days: 2,
      lang: AiLang.en,
      rearrange: true,
      currentDays: <List<String>>[
        <String>['b'],
        <String>['a'],
      ],
    );
    expect(prompt, contains('"currentDays":[["b"],["a"]]'));
    expect(prompt, contains('already the best'));
    final Map<String, StopFacts> facts = <String, StopFacts>{
      'a': const StopFacts(lat: 23.0, lng: 72.5),
      'b': const StopFacts(lat: 23.0, lng: 72.6),
      'c': const StopFacts(lat: 23.0, lng: 72.5),
    };
    final double km = planKm(<List<String>>[
      <String>['a', 'b'],
      <String>['c'],
    ], facts)!;
    expect(km, closeTo(20.5, 1));
    expect(
      planKm(<List<String>>[
        <String>['a'],
      ], facts),
      isNull,
    );
  });

  test('fixed stops go to the AI with their day, and count per day', () {
    final String prompt = planPrompt(
      places: <AiPlace>[_p('a', 23.0, 72.5), _p('b', 23.2, 72.6)],
      days: 2,
      lang: AiLang.en,
      rearrange: true,
      currentDays: <List<String>>[
        <String>['a', 'b'],
        <String>[],
      ],
      fixedStops: const <AiFixedStop>[
        (day: 0, name: 'Pethapur printing blocks', location: 'Pethapur'),
      ],
    );
    expect(
      prompt,
      contains(
        '"fixedStops":[{"day":1,"name":"Pethapur printing blocks","location":"Pethapur"}]',
      ),
    );
    expect(prompt, contains('"currentStopsPerDay":[3,0]'));
  });

  test('balanceDays moves the place nearest the light day, and stops', () {
    // Like the user's trip: Gandhinagar places and two fixed stops on Day 1,
    // only Atal Bridge (Ahmedabad) on Day 2.
    final List<AiPlace> places = <AiPlace>[
      _p('akshardham', 23.2297, 72.6730),
      _p('mahatma', 23.2235, 72.6470),
      _p('adalaj', 23.1667, 72.5800),
      _p('atal', 23.0225, 72.5714),
    ];
    final AiPlan plan = balanceDays(
      const AiPlan(
        days: <List<String>>[
          <String>['akshardham', 'mahatma', 'adalaj'],
          <String>['atal'],
        ],
        notes: <String>['old note 1', 'old note 2'],
        summary: 'kept it',
      ),
      places: places,
      fixedPerDay: const <int>[2, 0],
    );
    expect(plan.days, <List<String>>[
      <String>['akshardham', 'mahatma'],
      <String>['adalaj', 'atal'],
    ]);
    expect(plan.notes, <String>['', '']);
    expect(plan.summary, '');
  });

  test('balanceDays leaves even days and far moves alone', () {
    const AiPlan even = AiPlan(
      days: <List<String>>[
        <String>['a', 'b'],
        <String>['c'],
      ],
    );
    final List<AiPlace> near = <AiPlace>[
      _p('a', 23.0, 72.5),
      _p('b', 23.01, 72.5),
      _p('c', 23.02, 72.5),
    ];
    expect(identical(balanceDays(even, places: near), even), isTrue);
    // Day 1 is heavy and Day 3 light, but Day 2 lies 220 km away, so
    // moving a Day 1 place to Day 3 would mean driving there and back.
    const AiPlan far = AiPlan(
      days: <List<String>>[
        <String>['a', 'b', 'c', 'd'],
        <String>['m', 'n'],
        <String>['z'],
      ],
    );
    final AiPlan out = balanceDays(
      far,
      places: <AiPlace>[
        _p('a', 23.0, 72.5),
        _p('b', 23.01, 72.5),
        _p('c', 23.02, 72.5),
        _p('d', 23.03, 72.5),
        _p('m', 21.0, 72.5),
        _p('n', 21.01, 72.5),
        _p('z', 21.0, 72.6),
      ],
    );
    expect(identical(out, far), isTrue);
  });

  test('day notes disappear once the day changes', () async {
    final ProviderContainer c = await _container(null);
    final AiDayNotes notes = c.read(aiDayNotesProvider.notifier);
    await notes.setAll(
      't1',
      <List<String>>[
        <String>['a', 'b'],
      ],
      <String>['Go early'],
    );
    expect(notes.noteFor('t1', <String>['a', 'b']), 'Go early');
    expect(notes.noteFor('t1', <String>['b', 'a']), isNull);
  });
}
