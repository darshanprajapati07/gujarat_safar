import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The user's library as stored on the device: saved items, their snapshots,
/// the journey log, visited places, trips, the music library, dance
/// practice and the food diary. Each entry is the raw value of one SharedPreferences key, so backup never needs to know the models.
class LibrarySnapshot {
  const LibrarySnapshot(this.values);

  /// Keys holding a list of ids.
  static const List<String> idListKeys = <String>[
    'saved_culture_ids',
    'saved_artisan_ids',
    'saved_product_ids',
    'saved_story_ids',
    'saved_video_ids',
  ];

  /// Keys holding a JSON list of records, and the fields that identify one.
  static const Map<String, List<String>> recordKeys = <String, List<String>>{
    'saved_snapshots_v1': <String>['kind', 'id'],
    'journey_log_v1': <String>['kind', 'id'],
    'visited_places_v1': <String>['id'],
    'trips_v1': <String>['id'],
    'music_library_v1': <String>['kind', 'id'],
    'dance_progress_v1': <String>['kind', 'id'],
    'food_progress_v1': <String>['kind', 'id'],
    'literature_shelf_v1': <String>['kind', 'id'],
    'want_to_go_v1': <String>['id'],
    'yatra_diary_v1': <String>['id'],
    'trip_kit_v1': <String>['id'],
  };

  static const int journeyMax = 500;

  static Iterable<String> get allKeys => <String>[
    ...idListKeys,
    ...recordKeys.keys,
  ];

  /// key -> `List<String>` (id lists) or `String` (JSON records).
  final Map<String, Object> values;

  bool get isEmpty => values.values.every((Object v) {
    if (v is List) return v.isEmpty;
    return _records(v as String).isEmpty;
  });

  static LibrarySnapshot read(SharedPreferences prefs) {
    final Map<String, Object> values = <String, Object>{};
    for (final String key in idListKeys) {
      final List<String>? ids = prefs.getStringList(key);
      if (ids != null) values[key] = ids;
    }
    for (final String key in recordKeys.keys) {
      final String? raw = prefs.getString(key);
      if (raw != null) values[key] = raw;
    }
    return LibrarySnapshot(values);
  }

  /// Replaces the device library with this one. Keys missing here are
  /// cleared, so a removal made on another phone is applied.
  Future<void> write(SharedPreferences prefs) async {
    for (final String key in idListKeys) {
      final Object? v = values[key];
      if (v is List<String> && v.isNotEmpty) {
        await prefs.setStringList(key, v);
      } else {
        await prefs.remove(key);
      }
    }
    for (final String key in recordKeys.keys) {
      final Object? v = values[key];
      if (v is String && _records(v).isNotEmpty) {
        await prefs.setString(key, v);
      } else {
        await prefs.remove(key);
      }
    }
  }

  /// Combines two libraries without losing anything: ids are united, and a
  /// record present in both keeps the newer copy ('at', or 'on' for visits).
  static LibrarySnapshot merge(LibrarySnapshot a, LibrarySnapshot b) {
    final Map<String, Object> out = <String, Object>{};
    for (final String key in idListKeys) {
      final List<String> ids = <String>[
        ..._ids(a.values[key]),
        ..._ids(b.values[key])
            .where((String id) => !_ids(a.values[key]).contains(id)),
      ];
      if (ids.isNotEmpty) out[key] = ids;
    }
    recordKeys.forEach((String key, List<String> idFields) {
      final Map<String, Map<String, Object?>> byId =
          <String, Map<String, Object?>>{};
      for (final Map<String, Object?> r in <Map<String, Object?>>[
        ..._records(a.values[key]),
        ..._records(b.values[key]),
      ]) {
        final String id = idFields.map((String f) => '${r[f]}').join(':');
        final Map<String, Object?>? existing = byId[id];
        if (existing == null || _time(r) > _time(existing)) byId[id] = r;
      }
      final List<Map<String, Object?>> merged = byId.values.toList()
        ..sort(
          (Map<String, Object?> x, Map<String, Object?> y) =>
              _time(y).compareTo(_time(x)),
        );
      if (key == 'journey_log_v1' && merged.length > journeyMax) {
        merged.removeRange(journeyMax, merged.length);
      }
      if (merged.isNotEmpty) out[key] = jsonEncode(merged);
    });
    return LibrarySnapshot(out);
  }

  /// For Firestore: plain lists and strings only.
  Map<String, Object> toMap() => Map<String, Object>.of(values);

  /// Reads a library written by [toMap]; unknown or malformed fields are
  /// dropped.
  static LibrarySnapshot fromMap(Map<String, Object?>? map) {
    final Map<String, Object> values = <String, Object>{};
    if (map == null) return LibrarySnapshot(values);
    for (final String key in idListKeys) {
      final Object? v = map[key];
      if (v is List) values[key] = v.whereType<String>().toList();
    }
    for (final String key in recordKeys.keys) {
      final Object? v = map[key];
      if (v is String) values[key] = v;
    }
    return LibrarySnapshot(values);
  }

  /// A stable text form, to tell whether two libraries differ.
  String get fingerprint => jsonEncode(<String, Object?>{
    for (final String key in allKeys)
      if (values[key] != null) key: values[key],
  });

  static List<String> _ids(Object? v) =>
      v is List ? v.whereType<String>().toList() : const <String>[];

  static List<Map<String, Object?>> _records(Object? raw) {
    if (raw is! String) return const <Map<String, Object?>>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <Map<String, Object?>>[];
      return decoded.whereType<Map<String, Object?>>().toList();
    } catch (_) {
      return const <Map<String, Object?>>[];
    }
  }

  static int _time(Map<String, Object?> r) {
    final Object? t = r['at'] ?? r['on'];
    return t is int ? t : 0;
  }
}
