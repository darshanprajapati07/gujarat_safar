import 'dart:convert';

import '../../heritage/domain/heritage.dart' show kmBetween;
import 'trip_checks.dart';

/// One place handed to the AI: only the app's own checked data, never
/// anything about the user.
class AiPlace {
  const AiPlace({required this.id, required this.name, required this.facts});

  final String id;

  /// English name (the model reasons best in English).
  final String name;
  final StopFacts facts;

  Map<String, Object?> toJson() {
    final StopPermit? permit = stopPermits[id];
    return <String, Object?>{
      'id': id,
      'name': name,
      if (facts.hasPoint) 'lat': _round(facts.lat!, 3),
      if (facts.hasPoint) 'lng': _round(facts.lng!, 3),
      if (facts.region != null) 'region': facts.region!.name,
      if (facts.placeKind != null) 'kind': facts.placeKind!.name,
      if (facts.heritageKind != null) 'heritage': facts.heritageKind!.name,
      if (facts.isHoly) 'temple': true,
      if (facts.months.isNotEmpty) 'goodMonths': facts.months,
      if (permit != null) 'permitNeeded': permit.kind.name,
      if (permit?.closed != null)
        'closed':
            '${permit!.closed!.fromDay}/${permit.closed!.fromMonth}'
            ' to ${permit.closed!.toDay}/${permit.closed!.toMonth}',
    };
  }
}

double _round(double v, int places) {
  final double f = places == 3 ? 1000 : 10;
  return (v * f).roundToDouble() / f;
}

/// A stop the AI can't move (a craft, food or culture page with no map
/// point). It stays on its day, but the AI counts it.
typedef AiFixedStop = ({int day, String name, String? location});

/// Language for the AI's notes.
enum AiLang { gu, en }

/// What the AI sent back, after the app has checked it.
class AiPlan {
  const AiPlan({
    required this.days,
    this.notes = const <String>[],
    this.skipped = const <String, String>{},
    this.summary = '',
  });

  /// Place ids, day by day.
  final List<List<String>> days;

  /// A short note per day (same length as [days], may be empty strings).
  final List<String> notes;

  /// Places left out, with the AI's reason.
  final Map<String, String> skipped;
  final String summary;
}

/// Gives the AI the straight-line distances, so it does not guess them.
Map<String, Object?> _distances(List<AiPlace> places) {
  final List<AiPlace> pts = places
      .where((AiPlace p) => p.facts.hasPoint)
      .toList();
  if (pts.length > 30) return const <String, Object?>{};
  final Map<String, Object?> out = <String, Object?>{};
  for (int i = 0; i < pts.length; i++) {
    for (int j = i + 1; j < pts.length; j++) {
      final double km = kmBetween(
        pts[i].facts.lat!,
        pts[i].facts.lng!,
        pts[j].facts.lat!,
        pts[j].facts.lng!,
      );
      out['${pts[i].id}|${pts[j].id}'] = km.round();
    }
  }
  return out;
}

const String aiSystemRules = '''
You plan road trips inside Gujarat, India, for the Gujarat Safar app.
Rules:
- Use ONLY the place ids given in the input. Never invent places, timings, fees, phone numbers or facts.
- Distances given are straight-line km; real roads are about 1.3 times longer. Plan about 40-60 km/h average on roads.
- Keep a day under about 250 road km and about 4-6 places; put places that are close together on the same day, and order each day so the drive is short, starting near the start point if one is given.
- Skip a place ONLY if its goodMonths do not include the trip month, or it is closed in the trip month: put it in "skipped" with a short reason. Never skip a place because it is far; use more of the allowed days instead (a far place can be its own day, with the long drive in the note).
- Use as many of the allowed days as the places need for a relaxed pace; fewer days only if everything fits comfortably.
- Temples are best early morning or evening; wildlife parks and safaris early morning; beaches and the desert late afternoon or at sunset. Use this only for the order within a day and in notes.
- Notes: one or two short, practical sentences per day (what to see first, long drives, permits needed). Say "check timings" rather than giving times.
- Reply with JSON only, matching the schema.
''';

String _langLine(AiLang lang) => lang == AiLang.gu
    ? 'Write the notes and summary in simple Gujarati (Gujarati script).'
    : 'Write the notes and summary in simple English.';

/// Prompt for making a new trip (or rearranging one) from [places].
String planPrompt({
  required List<AiPlace> places,
  required int days,
  int? month,
  ({double lat, double lng, String name})? from,
  required AiLang lang,
  bool rearrange = false,
  List<List<String>>? currentDays,
  List<AiFixedStop> fixedStops = const <AiFixedStop>[],
}) {
  final Map<String, Object?> input = <String, Object?>{
    'task': rearrange
        ? 'This is an existing trip (currentDays). Improve it into at most '
              '$days days: less driving, a sensible order within each day '
              '(temples early or late, wildlife early, beaches and the desert '
              'at sunset), and days balanced in effort. Change it only where '
              'that really helps. In the summary say what you changed and '
              'why, or, if the current plan is already the best, say so and '
              'why.'
        : 'Make a trip of at most $days days from these places.',
    if (rearrange && currentDays != null) 'currentDays': currentDays,
    if (rearrange && currentDays != null)
      'currentStopsPerDay': <int>[
        for (int d = 0; d < currentDays.length; d++)
          currentDays[d].length +
              fixedStops.where((AiFixedStop f) => f.day == d).length,
      ],
    if (rearrange)
      'balanceRule':
          'If one day has clearly more stops than another (see '
          'currentStopsPerDay, which includes fixedStops), move movable '
          'places that lie between or near the lighter day\'s places to that '
          'day, so the days are even. The summary must describe only changes '
          'you really made compared with currentDays.',
    if (fixedStops.isNotEmpty) ...<String, Object?>{
      'fixedStops': <Object?>[
        for (final AiFixedStop f in fixedStops)
          <String, Object?>{
            'day': f.day + 1,
            'name': f.name,
            if (f.location != null && f.location!.isNotEmpty)
              'location': f.location,
          },
      ],
      'fixedStopsRule':
          'fixedStops (day numbers start at 1) are also visited and stay on '
          'their day after the planned places; you cannot move them and must '
          'not put their names in "stops". Count them when balancing the days '
          '(about an hour each), mention them in that day\'s note, and make '
          'the summary describe the whole trip including them.',
    },
    'maxDays': days,
    if (month != null) 'tripMonth': month,
    if (from != null)
      'startFrom': <String, Object?>{
        'name': from.name,
        'lat': _round(from.lat, 3),
        'lng': _round(from.lng, 3),
      },
    'places': <Object?>[for (final AiPlace p in places) p.toJson()],
    'distancesKm': _distances(places),
  };
  return '${_langLine(lang)}\n'
      'Every place id must appear exactly once, either in a day or in skipped.\n'
      '${jsonEncode(input)}';
}

/// Prompt for the 1-3 places to add to a day with free time.
String fillPrompt({
  required List<AiPlace> day,
  required List<AiPlace> candidates,
  int? month,
  required AiLang lang,
}) {
  final Map<String, Object?> input = <String, Object?>{
    'task':
        'This day of a trip has free time. Pick 1 to 3 of the candidates that '
        'fit best with the day (close by, good in the trip month, a mix of '
        'kinds) and give a short reason for each.',
    if (month != null) 'tripMonth': month,
    'dayPlaces': <Object?>[for (final AiPlace p in day) p.toJson()],
    'candidates': <Object?>[for (final AiPlace p in candidates) p.toJson()],
    'distancesKm': _distances(<AiPlace>[...day, ...candidates]),
  };
  return '${_langLine(lang)}\nUse only candidate ids.\n${jsonEncode(input)}';
}

/// Prompt for a note on each day of a trip, keeping the order.
String notesPrompt({
  required List<List<AiPlace>> days,
  int? month,
  required AiLang lang,
}) {
  final Map<String, Object?> input = <String, Object?>{
    'task':
        'Write one short practical note for each day of this trip, in the same '
        'order. Do not change the plan.',
    if (month != null) 'tripMonth': month,
    'days': <Object?>[
      for (final List<AiPlace> d in days)
        <Object?>[for (final AiPlace p in d) p.toJson()],
    ],
    'distancesKm': _distances(<AiPlace>[
      for (final List<AiPlace> d in days) ...d,
    ]),
  };
  return '${_langLine(lang)}\n'
      'Return exactly ${days.length} notes.\n${jsonEncode(input)}';
}

String _clean(Object? v, int max) {
  if (v is! String) return '';
  final String s = v.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s.length <= max ? s : '${s.substring(0, max - 1)}…';
}

Map<String, Object?>? _object(String raw) {
  String s = raw.trim();
  if (s.startsWith('```')) {
    s = s
        .replaceFirst(RegExp(r'^```[a-zA-Z]*'), '')
        .replaceFirst(RegExp(r'```$'), '');
  }
  try {
    final Object? j = jsonDecode(s);
    return j is Map<String, Object?> ? j : null;
  } on FormatException {
    return null;
  }
}

/// Checks the AI's trip. Returns null when it broke a rule: an unknown or
/// repeated id, a place missing, too many days, or nothing planned.
AiPlan? parsePlan(
  String raw, {
  required Set<String> ids,
  required int maxDays,
}) {
  final Map<String, Object?>? j = _object(raw);
  if (j == null) return null;
  final Object? rawDays = j['days'];
  if (rawDays is! List || rawDays.isEmpty || rawDays.length > maxDays) {
    return null;
  }
  final Set<String> seen = <String>{};
  final List<List<String>> days = <List<String>>[];
  final List<String> notes = <String>[];
  for (final Object? d in rawDays) {
    if (d is! Map) return null;
    final Object? stops = d['stops'];
    if (stops is! List) return null;
    final List<String> day = <String>[];
    for (final Object? s in stops) {
      if (s is! String || !ids.contains(s) || !seen.add(s)) return null;
      day.add(s);
    }
    if (day.isEmpty) continue;
    days.add(day);
    notes.add(_clean(d['note'], 300));
  }
  final Map<String, String> skipped = <String, String>{};
  final Object? rawSkip = j['skipped'];
  if (rawSkip is List) {
    for (final Object? s in rawSkip) {
      if (s is! Map) return null;
      final Object? id = s['id'];
      if (id is! String || !ids.contains(id) || !seen.add(id)) return null;
      skipped[id] = _clean(s['reason'], 200);
    }
  }
  if (days.isEmpty || seen.length != ids.length) return null;
  return AiPlan(
    days: days,
    notes: notes,
    skipped: skipped,
    summary: _clean(j['summary'], 400),
  );
}

/// Checks the AI's picks for a free day: 1-3 known candidate ids.
Map<String, String>? parseFill(String raw, {required Set<String> candidates}) {
  final Map<String, Object?>? j = _object(raw);
  final Object? picks = j?['picks'];
  if (picks is! List || picks.isEmpty) return null;
  final Map<String, String> out = <String, String>{};
  for (final Object? p in picks.take(3)) {
    if (p is! Map) return null;
    final Object? id = p['id'];
    if (id is! String || !candidates.contains(id) || out.containsKey(id)) {
      return null;
    }
    out[id] = _clean(p['reason'], 200);
  }
  return out;
}

/// Checks the AI's day notes: exactly one per day.
List<String>? parseNotes(String raw, {required int days}) {
  final Map<String, Object?>? j = _object(raw);
  final Object? notes = j?['notes'];
  if (notes is! List || notes.length != days) return null;
  final List<String> out = <String>[
    for (final Object? n in notes) _clean(n, 300),
  ];
  return out.every((String n) => n.isEmpty) ? null : out;
}

/// Free places near a day's stops, for the "fill free time" picks: not in the
/// trip, good in [month], within [maxKm] of one of the day's stops, nearest
/// first.
List<AiPlace> nearbyCandidates({
  required List<AiPlace> day,
  required List<AiPlace> all,
  required Set<String> inTrip,
  int? month,
  double maxKm = 40,
  int max = 15,
}) {
  final List<AiPlace> pts = day.where((AiPlace p) => p.facts.hasPoint).toList();
  if (pts.isEmpty) return const <AiPlace>[];
  final List<(AiPlace, double)> out = <(AiPlace, double)>[];
  for (final AiPlace c in all) {
    if (inTrip.contains(c.id) || !c.facts.hasPoint) continue;
    if (month != null &&
        c.facts.months.isNotEmpty &&
        !c.facts.months.contains(month)) {
      continue;
    }
    double best = double.infinity;
    for (final AiPlace p in pts) {
      final double km = kmBetween(
        p.facts.lat!,
        p.facts.lng!,
        c.facts.lat!,
        c.facts.lng!,
      );
      if (km < best) best = km;
    }
    if (best <= maxKm) out.add((c, best));
  }
  out.sort(((AiPlace, double) a, (AiPlace, double) b) => a.$2.compareTo(b.$2));
  return <AiPlace>[for (final (AiPlace, double) x in out.take(max)) x.$1];
}

/// A day's stops as one key, so a saved note is dropped once the day changes.
String dayKey(List<String> ids) => ids.join(',');

/// Whether the app's own data says [p] should be left out in [month]: off
/// season by its page, or closed (Gir) for the whole month.
bool skipAllowed(AiPlace p, int? month) {
  if (month == null) return false;
  if (p.facts.months.isNotEmpty && !p.facts.months.contains(month)) {
    return true;
  }
  final ({int fromMonth, int fromDay, int toMonth, int toDay})? c =
      stopPermits[p.id]?.closed;
  return c != null && month > c.fromMonth && month < c.toMonth;
}

/// The AI sometimes leaves places out "because they are far". Only closures
/// and off-season months are good reasons; any other left-out place goes
/// back in: on a spare day if the trip has one (places close together
/// share it), else on the day that ends nearest to it.
AiPlan keepFarPlaces(
  AiPlan plan, {
  required List<AiPlace> places,
  int? month,
  required int maxDays,
}) {
  final Map<String, AiPlace> byId = <String, AiPlace>{
    for (final AiPlace p in places) p.id: p,
  };
  final List<String> back = <String>[
    for (final String id in plan.skipped.keys)
      if (byId[id] != null && !skipAllowed(byId[id]!, month)) id,
  ];
  if (back.isEmpty) return plan;
  final List<List<String>> days = <List<String>>[
    for (final List<String> d in plan.days) List<String>.of(d),
  ];
  final List<String> notes = List<String>.of(plan.notes);
  double km(String a, String b) {
    final StopFacts fa = byId[a]!.facts;
    final StopFacts fb = byId[b]!.facts;
    if (!fa.hasPoint || !fb.hasPoint) return double.infinity;
    return kmBetween(fa.lat!, fa.lng!, fb.lat!, fb.lng!);
  }

  for (final String id in back) {
    // Join a day already made for far places when it is close by.
    int? best;
    double bestKm = double.infinity;
    for (int d = 0; d < days.length; d++) {
      final double k = km(days[d].last, id);
      if (k < bestKm) {
        bestKm = k;
        best = d;
      }
    }
    if ((best == null || bestKm > 80) && days.length < maxDays) {
      days.add(<String>[id]);
      notes.add('');
    } else {
      days[best ?? days.length - 1].add(id);
    }
  }
  return AiPlan(
    days: days,
    notes: notes,
    skipped: <String, String>{
      for (final MapEntry<String, String> e in plan.skipped.entries)
        if (!back.contains(e.key)) e.key: e.value,
    },
    // The AI's summary described the trip without these places.
    summary: '',
  );
}

/// Evens out the days after the AI's plan, as the AI does not always follow
/// the balancing rule. While one day has at least 3 more stops than another
/// ([fixedPerDay] counts the stops the AI can't move), the heavy day's place
/// nearest the light day moves there: to its start when the light day comes
/// later, else to its end. A move that would add more than 30 km of driving
/// is not made. Changed days lose their AI note, which described the old
/// day.
AiPlan balanceDays(
  AiPlan plan, {
  required List<AiPlace> places,
  List<int> fixedPerDay = const <int>[],
}) {
  final Map<String, StopFacts> facts = <String, StopFacts>{
    for (final AiPlace p in places) p.id: p.facts,
  };
  final List<List<String>> days = <List<String>>[
    for (final List<String> d in plan.days) List<String>.of(d),
  ];
  if (days.length < 2) return plan;
  final Set<int> changed = <int>{};
  int load(int d) =>
      days[d].length + (d < fixedPerDay.length ? fixedPerDay[d] : 0);
  double km(String a, String b) {
    final StopFacts? fa = facts[a];
    final StopFacts? fb = facts[b];
    if (fa == null || fb == null || !fa.hasPoint || !fb.hasPoint) {
      return double.infinity;
    }
    return kmBetween(fa.lat!, fa.lng!, fb.lat!, fb.lng!);
  }

  for (int round = 0; round < 20; round++) {
    int heavy = 0;
    int light = 0;
    for (int d = 1; d < days.length; d++) {
      if (load(d) > load(heavy)) heavy = d;
      if (load(d) < load(light)) light = d;
    }
    if (load(heavy) - load(light) < 3 || days[heavy].length < 2) break;
    // The heavy day's place nearest the light day (or its end nearest it,
    // when the light day has no places with map points yet).
    String? pick;
    double best = double.infinity;
    for (final String id in days[heavy]) {
      double k = double.infinity;
      for (final String other in days[light]) {
        final double x = km(id, other);
        if (x < k) k = x;
      }
      if (k < best) {
        best = k;
        pick = id;
      }
    }
    pick ??= light > heavy ? days[heavy].last : days[heavy].first;
    final List<List<String>> next = <List<String>>[
      for (final List<String> d in days) List<String>.of(d),
    ];
    next[heavy].remove(pick);
    if (light > heavy) {
      next[light].insert(0, pick);
    } else {
      next[light].add(pick);
    }
    final double? before = planKm(days, facts);
    final double? after = planKm(next, facts);
    if (before != null && after != null && after > before + 30) break;
    days
      ..clear()
      ..addAll(next);
    changed
      ..add(heavy)
      ..add(light);
  }
  if (changed.isEmpty) return plan;
  return AiPlan(
    days: days,
    notes: <String>[
      for (int d = 0; d < days.length; d++)
        changed.contains(d) || d >= plan.notes.length ? '' : plan.notes[d],
    ],
    skipped: plan.skipped,
    // The AI's summary described the days before they were evened out.
    summary: '',
  );
}

/// Straight-line km of a plan, stop to stop and day to day (null when no
/// two stops have map points).
double? planKm(List<List<String>> days, Map<String, StopFacts> facts) {
  double km = 0;
  StopFacts? last;
  bool any = false;
  for (final List<String> d in days) {
    for (final String id in d) {
      final StopFacts? f = facts[id];
      if (f == null || !f.hasPoint) continue;
      if (last != null) {
        km += kmBetween(last.lat!, last.lng!, f.lat!, f.lng!);
        any = true;
      }
      last = f;
    }
  }
  return any ? km : null;
}
