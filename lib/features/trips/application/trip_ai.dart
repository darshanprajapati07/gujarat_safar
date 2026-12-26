import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../domain/ai_plan.dart';

/// What the AI is asked to do. Each has its own answer shape.
enum AiTask { plan, fill, notes }

/// The AI model behind the planner. Swapped for a fake in tests.
abstract class TripAiModel {
  /// Sends [prompt] and returns the model's JSON text. Throws on failure.
  Future<String> run(AiTask task, String prompt);
}

/// Gemini Flash-Lite through Firebase AI Logic (Gemini Developer API), which
/// the free Spark plan allows. No API key is in the app: Firebase holds it,
/// and App Check makes sure only this app can call it.
class FirebaseTripAi implements TripAiModel {
  /// Stable, "billing not required" model (Firebase AI Logic models page,
  /// checked 24 Dec 2026).
  static const String modelName = 'gemini-3.5-flash-lite';

  static final Schema _planSchema = Schema.object(
    properties: <String, Schema>{
      'days': Schema.array(
        items: Schema.object(
          properties: <String, Schema>{
            'stops': Schema.array(items: Schema.string()),
            'note': Schema.string(),
          },
        ),
      ),
      'skipped': Schema.array(
        items: Schema.object(
          properties: <String, Schema>{
            'id': Schema.string(),
            'reason': Schema.string(),
          },
        ),
      ),
      'summary': Schema.string(),
    },
    optionalProperties: <String>['skipped', 'summary'],
  );

  static final Schema _fillSchema = Schema.object(
    properties: <String, Schema>{
      'picks': Schema.array(
        items: Schema.object(
          properties: <String, Schema>{
            'id': Schema.string(),
            'reason': Schema.string(),
          },
        ),
      ),
    },
  );

  static final Schema _notesSchema = Schema.object(
    properties: <String, Schema>{'notes': Schema.array(items: Schema.string())},
  );

  GenerativeModel _model(Schema schema) =>
      FirebaseAI.googleAI().generativeModel(
        model: modelName,
        systemInstruction: Content.system(aiSystemRules),
        generationConfig: GenerationConfig(
          temperature: 0.2,
          maxOutputTokens: 4096,
          responseMimeType: 'application/json',
          responseSchema: schema,
        ),
      );

  /// The answer shape for [task].
  static Schema schemaFor(AiTask task) => switch (task) {
    AiTask.plan => _planSchema,
    AiTask.fill => _fillSchema,
    AiTask.notes => _notesSchema,
  };

  @override
  Future<String> run(AiTask task, String prompt) async {
    final Schema schema = schemaFor(task);
    final GenerateContentResponse r = await _model(schema)
        .generateContent(<Content>[Content.text(prompt)]);
    final String? text = r.text;
    if (text == null || text.isEmpty) throw StateError('empty answer');
    return text;
  }
}

final tripAiModelProvider = Provider<TripAiModel?>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) return null;
  return FirebaseTripAi();
});

/// Why the AI didn't answer; the app then uses its own planner.
enum AiMiss { off, limit, failed }

/// An AI answer, or why there is none.
class AiResult<T> {
  const AiResult.ok(T this.value) : miss = null;
  const AiResult.miss(AiMiss this.miss) : value = null;

  final T? value;
  final AiMiss? miss;
}

/// AI calls a phone may make a day. The free quota is shared by everyone
/// using the app, so no one phone can use it up.
const int aiCallsPerDay = bool.fromEnvironment('APP_CHECK_DEBUG') ? 100 : 15;

class TripAi {
  TripAi(this.ref);

  final Ref ref;
  static const String quotaKey = 'ai_calls_v1';

  /// For tests.
  DateTime Function() clock = DateTime.now;

  String get _today {
    final DateTime d = clock();
    return '${d.year}-${d.month}-${d.day}';
  }

  int get callsLeft {
    final String? raw = ref.read(sharedPreferencesProvider).getString(quotaKey);
    try {
      final Object? j = raw == null ? null : jsonDecode(raw);
      if (j is Map && j['d'] == _today && j['n'] is int) {
        return (aiCallsPerDay - (j['n'] as int)).clamp(0, aiCallsPerDay);
      }
    } on FormatException {
      // Start again below.
    }
    return aiCallsPerDay;
  }

  Future<void> _count() => ref
      .read(sharedPreferencesProvider)
      .setString(
        quotaKey,
        jsonEncode(<String, Object?>{
          'd': _today,
          'n': aiCallsPerDay - callsLeft + 1,
        }),
      );

  Future<AiResult<T>> _ask<T>(
    AiTask task,
    String prompt,
    T? Function(String) parse,
  ) async {
    final TripAiModel? model = ref.read(tripAiModelProvider);
    if (model == null) return const AiResult.miss(AiMiss.off);
    if (callsLeft <= 0) return const AiResult.miss(AiMiss.limit);
    await _count();
    try {
      final String raw = await model
          .run(task, prompt)
          .timeout(const Duration(seconds: 40));
      final T? value = parse(raw);
      if (value == null) {
        debugPrint('Trip AI: answer failed the checks');
        return const AiResult.miss(AiMiss.failed);
      }
      return AiResult.ok(value);
    } catch (e) {
      debugPrint('Trip AI failed: $e');
      return const AiResult.miss(AiMiss.failed);
    }
  }

  Future<AiResult<AiPlan>> plan({
    required List<AiPlace> places,
    required int days,
    int? month,
    ({double lat, double lng, String name})? from,
    required AiLang lang,
    bool rearrange = false,
    List<List<String>>? currentDays,
    List<AiFixedStop> fixedStops = const <AiFixedStop>[],
  }) {
    final Set<String> ids = <String>{for (final AiPlace p in places) p.id};
    return _ask(
      AiTask.plan,
      planPrompt(
        places: places,
        days: days,
        month: month,
        from: from,
        lang: lang,
        rearrange: rearrange,
        currentDays: currentDays,
        fixedStops: fixedStops,
      ),
      (String raw) {
        final AiPlan? p = parsePlan(raw, ids: ids, maxDays: days);
        if (p == null) return null;
        final AiPlan kept = keepFarPlaces(
          p,
          places: places,
          month: month,
          maxDays: days,
        );
        if (!rearrange) return kept;
        return balanceDays(
          kept,
          places: places,
          fixedPerDay: <int>[
            for (int d = 0; d < days; d++)
              fixedStops.where((AiFixedStop f) => f.day == d).length,
          ],
        );
      },
    );
  }

  Future<AiResult<Map<String, String>>> fill({
    required List<AiPlace> day,
    required List<AiPlace> candidates,
    int? month,
    required AiLang lang,
  }) {
    final Set<String> ids = <String>{for (final AiPlace p in candidates) p.id};
    return _ask(
      AiTask.fill,
      fillPrompt(day: day, candidates: candidates, month: month, lang: lang),
      (String raw) => parseFill(raw, candidates: ids),
    );
  }

  Future<AiResult<List<String>>> notes({
    required List<List<AiPlace>> days,
    int? month,
    required AiLang lang,
  }) => _ask(
    AiTask.notes,
    notesPrompt(days: days, month: month, lang: lang),
    (String raw) => parseNotes(raw, days: days.length),
  );
}

final tripAiProvider = Provider<TripAi>(TripAi.new);

/// AI notes for trip days, kept on the phone only. Each note is saved under
/// the day's stops, so it disappears by itself once the day is changed.
final aiDayNotesProvider =
    NotifierProvider<AiDayNotes, Map<String, Map<String, String>>>(
      AiDayNotes.new,
    );

class AiDayNotes extends Notifier<Map<String, Map<String, String>>> {
  static const String storageKey = 'ai_day_notes_v1';

  @override
  Map<String, Map<String, String>> build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const <String, Map<String, String>>{};
    try {
      final Object? j = jsonDecode(raw);
      if (j is! Map) return const <String, Map<String, String>>{};
      return <String, Map<String, String>>{
        for (final MapEntry<Object?, Object?> t in j.entries)
          if (t.key is String && t.value is Map)
            t.key! as String: <String, String>{
              for (final MapEntry<Object?, Object?> n
                  in (t.value! as Map).entries)
                if (n.key is String && n.value is String)
                  n.key! as String: n.value! as String,
            },
      };
    } on FormatException {
      return const <String, Map<String, String>>{};
    }
  }

  String? noteFor(String tripId, List<String> dayIds) =>
      state[tripId]?[dayKey(dayIds)];

  /// Replaces the trip's notes with one per day.
  Future<void> setAll(
    String tripId,
    List<List<String>> days,
    List<String> notes,
  ) async {
    final Map<String, String> kept = <String, String>{
      for (int i = 0; i < days.length && i < notes.length; i++)
        if (notes[i].isNotEmpty && days[i].isNotEmpty)
          dayKey(days[i]): notes[i],
    };
    await _save(<String, Map<String, String>>{...state, tripId: kept});
  }

  Future<void> clear(String tripId) async {
    if (!state.containsKey(tripId)) return;
    await _save(<String, Map<String, String>>{
      for (final MapEntry<String, Map<String, String>> e in state.entries)
        if (e.key != tripId) e.key: e.value,
    });
  }

  Future<void> _save(Map<String, Map<String, String>> next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode(next));
  }
}
