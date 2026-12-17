import 'dart:async';
import 'dart:convert';

import 'package:file/file.dart' as f;
import 'package:file/local.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/music.dart';

/// Where downloaded songs are kept; tests replace it.
abstract interface class MusicFiles {
  Future<String?> pathOf(String url);

  /// Progress 0-1; reaches 1 once the file is complete.
  Stream<double> download(String url);
  Future<void> remove(String url);
}

/// The app's own files, not its cache folder: the phone empties that when
/// space runs low, and downloads must stay until the user removes them.
class _KeptFiles implements FileSystem {
  Future<f.Directory>? _dir;

  @override
  Future<f.File> createFile(String name) async {
    final f.Directory d = await (_dir ??= () async {
      final String base = (await getApplicationSupportDirectory()).path;
      return const LocalFileSystem()
          .directory('$base/gs_music')
          .create(recursive: true);
    }());
    return d.childFile(name);
  }
}

/// The app's private storage, with no expiry: songs stay until removed.
class DeviceMusicFiles implements MusicFiles {
  static final CacheManager _files = CacheManager(
    Config(
      'gs_music_v2',
      fileSystem: _KeptFiles(),
      stalePeriod: const Duration(days: 3650),
      maxNrOfCacheObjects: 2000,
    ),
  );

  @override
  Future<String?> pathOf(String url) async {
    final FileInfo? f = await _files.getFileFromCache(url);
    return f != null && f.file.existsSync() ? f.file.path : null;
  }

  @override
  Stream<double> download(String url) => _files
      .getFileStream(url, withProgress: true)
      .map(
        (FileResponse r) =>
            r is DownloadProgress ? (r.progress ?? 0).clamp(0.0, 0.99) : 1.0,
      );

  @override
  Future<void> remove(String url) => _files.removeFile(url);
}

final musicFilesProvider = Provider<MusicFiles>((ref) => DeviceMusicFiles());

final musicDownloadsProvider =
    NotifierProvider<MusicDownloads, MusicDownloadState>(MusicDownloads.new);

class MusicDownloadState {
  const MusicDownloadState({
    this.done = const <String, String>{},
    this.progress = const <String, double>{},
  });

  /// Song id -> the link it was saved from, newest last.
  final Map<String, String> done;

  /// Song id -> 0-1, while downloading.
  final Map<String, double> progress;

  bool has(String id) => done.containsKey(id);
}

/// Songs kept on this phone, for listening without internet. Only songs
/// whose rights allow it offer a download.
class MusicDownloads extends Notifier<MusicDownloadState> {
  static const String storageKey = 'music_downloads_v1';
  final Map<String, StreamSubscription<double>> _running =
      <String, StreamSubscription<double>>{};

  @override
  MusicDownloadState build() {
    ref.onDispose(() {
      for (final StreamSubscription<double> s in _running.values) {
        s.cancel();
      }
    });
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    try {
      final Object? m = raw == null ? null : jsonDecode(raw);
      if (m is Map) {
        return MusicDownloadState(
          done: <String, String>{
            for (final MapEntry<Object?, Object?> e in m.entries)
              if (e.key case final String id)
                if (e.value case final String url) id: url,
          },
        );
      }
    } on FormatException {
      // Unreadable: start again.
    }
    return const MusicDownloadState();
  }

  Future<String?> pathOf(Track t) async {
    // A replaced recording has a new link, so it streams until it is
    // downloaded again.
    if (state.done[t.id] != t.audioUrl) return null;
    try {
      return await ref.read(musicFilesProvider).pathOf(t.audioUrl);
    } catch (_) {
      return null;
    }
  }

  Future<void> _keep(Map<String, String> done) async {
    state = MusicDownloadState(done: done, progress: state.progress);
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode(done));
  }

  void _setProgress(String id, double? value) {
    final Map<String, double> p = Map<String, double>.of(state.progress);
    value == null ? p.remove(id) : p[id] = value;
    state = MusicDownloadState(done: state.done, progress: p);
  }

  /// Completes with whether the song was saved.
  Future<bool> download(Track t) {
    if (!t.downloadable || _running.containsKey(t.id)) {
      return Future<bool>.value(false);
    }
    final Completer<bool> result = Completer<bool>();
    Future<void> finish(bool ok) async {
      if (result.isCompleted) return;
      result.complete(ok);
      unawaited(_running.remove(t.id)?.cancel());
      _setProgress(t.id, null);
      if (ok) await _keep(<String, String>{...state.done, t.id: t.audioUrl});
    }

    _setProgress(t.id, 0);
    _running[t.id] = ref
        .read(musicFilesProvider)
        .download(t.audioUrl)
        .listen(
          (double p) => p >= 1 ? finish(true) : _setProgress(t.id, p),
          onError: (Object _) => finish(false),
          onDone: () => finish(false),
        );
    return result.future;
  }

  Future<void> remove(Track t) async {
    final String? url = state.done[t.id];
    await _keep(Map<String, String>.of(state.done)..remove(t.id));
    if (url != null) await ref.read(musicFilesProvider).remove(url);
  }
}
