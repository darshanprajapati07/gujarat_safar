import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/shared_preferences_provider.dart';

/// The user's own note about a place they visited.
class DiaryNote {
  const DiaryNote({required this.id, required this.note, required this.on});

  /// The place's id.
  final String id;
  final String note;
  final DateTime on;

  static const int maxLength = 1000;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'note': note,
    'on': on.millisecondsSinceEpoch,
  };

  static DiaryNote? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final Object? id = json['id'];
    final Object? note = json['note'];
    final Object? on = json['on'];
    if (id is! String || id.isEmpty || note is! String || on is! int) {
      return null;
    }
    return DiaryNote(
      id: id,
      note: note.length > maxLength ? note.substring(0, maxLength) : note,
      on: DateTime.fromMillisecondsSinceEpoch(on),
    );
  }
}

/// The diary: place id -> the user's note and their own photo.
class YatraDiary {
  const YatraDiary({
    this.notes = const <String, DiaryNote>{},
    this.photos = const <String, String>{},
  });

  final Map<String, DiaryNote> notes;

  /// Place id -> path of the photo file on this phone.
  final Map<String, String> photos;

  String? noteOf(String id) => notes[id]?.note;
  String? photoOf(String id) => photos[id];
  bool has(String id) => notes.containsKey(id) || photos.containsKey(id);
}

final yatraDiaryProvider = NotifierProvider<YatraDiaryController, YatraDiary>(
  YatraDiaryController.new,
);

/// Picks a photo from the gallery or camera, or null when cancelled.
/// A provider so tests can replace it.
final diaryPhotoPickerProvider =
    Provider<Future<String?> Function(bool camera)>(
      (ref) => (bool camera) async {
        final XFile? f = await ImagePicker().pickImage(
          source: camera ? ImageSource.camera : ImageSource.gallery,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 82,
        );
        return f?.path;
      },
    );

/// Notes are kept in the account backup; photos stay on this phone only,
/// copied into the app's own folder so they survive the gallery changing.
class YatraDiaryController extends Notifier<YatraDiary> {
  static const String notesKey = 'yatra_diary_v1';
  static const String photosKey = 'yatra_diary_photos_v1';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  YatraDiary build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final Map<String, DiaryNote> notes = <String, DiaryNote>{};
    final Map<String, String> photos = <String, String>{};
    try {
      final Object? n = jsonDecode(prefs.getString(notesKey) ?? '[]');
      if (n is List) {
        for (final DiaryNote d
            in n.map(DiaryNote.tryFromJson).whereType<DiaryNote>()) {
          notes[d.id] = d;
        }
      }
    } catch (_) {}
    try {
      final Object? p = jsonDecode(prefs.getString(photosKey) ?? '{}');
      if (p is Map) {
        p.forEach((Object? k, Object? v) {
          if (k is String && v is String && v.isNotEmpty) photos[k] = v;
        });
      }
    } catch (_) {}
    return YatraDiary(notes: notes, photos: photos);
  }

  /// Saves [note] for place [id]; an empty note removes it.
  Future<void> setNote(String id, String note) async {
    final String text = note.trim();
    final Map<String, DiaryNote> next = Map<String, DiaryNote>.of(state.notes);
    if (text.isEmpty) {
      next.remove(id);
    } else {
      next[id] = DiaryNote(
        id: id,
        note: text.length > DiaryNote.maxLength
            ? text.substring(0, DiaryNote.maxLength)
            : text,
        on: DateTime.now(),
      );
    }
    state = YatraDiary(notes: next, photos: state.photos);
    if (next.isEmpty) {
      await _prefs.remove(notesKey);
    } else {
      await _prefs.setString(
        notesKey,
        jsonEncode(<Object?>[
          for (final DiaryNote d in next.values) d.toJson(),
        ]),
      );
    }
  }

  /// Copies the picked photo into the app's folder and keeps it for [id].
  /// Returns false when nothing was picked or the copy failed.
  Future<bool> pickPhoto(String id, {required bool camera}) async {
    try {
      final String? picked = await ref.read(diaryPhotoPickerProvider)(camera);
      if (picked == null) return false;
      final Directory docs = await getApplicationDocumentsDirectory();
      final Directory dir = Directory('${docs.path}/diary');
      if (!dir.existsSync()) dir.createSync(recursive: true);
      final String safe = id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final String dest =
          '${dir.path}/$safe-${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(picked).copy(dest);
      await _deleteFile(state.photos[id]);
      await _setPhotos(<String, String>{...state.photos, id: dest});
      return true;
    } catch (e) {
      debugPrint('Diary photo failed: $e');
      return false;
    }
  }

  Future<void> removePhoto(String id) async {
    final String? old = state.photos[id];
    if (old == null) return;
    await _deleteFile(old);
    await _setPhotos(Map<String, String>.of(state.photos)..remove(id));
  }

  /// Removes the note and photo of [id] (for example when the visit is
  /// taken off).
  Future<void> forget(String id) async {
    await removePhoto(id);
    if (state.notes.containsKey(id)) await setNote(id, '');
  }

  Future<void> _setPhotos(Map<String, String> photos) async {
    state = YatraDiary(notes: state.notes, photos: photos);
    if (photos.isEmpty) {
      await _prefs.remove(photosKey);
    } else {
      await _prefs.setString(photosKey, jsonEncode(photos));
    }
  }

  static Future<void> _deleteFile(String? path) async {
    if (path == null) return;
    try {
      final File f = File(path);
      if (f.existsSync()) await f.delete();
    } catch (_) {}
  }
}
