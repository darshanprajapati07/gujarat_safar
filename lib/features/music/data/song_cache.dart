import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Songs already played on this phone, kept for a while so playing one
/// again doesn't fetch it again. The phone may clear it at any time.
/// Downloads the user asked for are kept elsewhere (music_downloads.dart).
class SongCache {
  SongCache({Future<Directory> Function()? root, this.maxBytes = 300 << 20})
    : _root = root ?? getTemporaryDirectory;

  final Future<Directory> Function() _root;
  final int maxBytes;
  Future<Directory>? _dir;

  /// Links being saved by this run of the app: one writer per file.
  final Set<String> _writing = <String>{};

  Future<Directory> _open() => _dir ??= () async {
    final Directory d = Directory('${(await _root()).path}/gs_song_cache');
    await d.create(recursive: true);
    // Half-finished files from an earlier run are no use.
    await for (final FileSystemEntity f in d.list()) {
      if (f is File && f.path.endsWith('.part')) await f.delete();
    }
    return d;
  }();

  Future<File> _file(String url) async =>
      File('${(await _open()).path}/${sha256.convert(utf8.encode(url))}');

  /// The whole song, if it is here.
  Future<File?> saved(String url) async {
    final File f = await _file(url);
    if (!f.existsSync()) return null;
    await f.setLastModified(DateTime.now());
    return f;
  }

  /// Where to save [url] while it plays, or null if an earlier play of the
  /// same song is still being saved.
  Future<File?> reserve(String url) async {
    final File f = await _file(url);
    if (_writing.contains(url) && File('${f.path}.part').existsSync()) {
      return null;
    }
    await trim();
    _writing.add(url);
    return f;
  }

  /// Removes the songs not played for longest until the rest fit.
  Future<void> trim() async {
    final List<(File, FileStat)> files = <(File, FileStat)>[];
    await for (final FileSystemEntity f in (await _open()).list()) {
      if (f is File && !f.path.contains('.', f.path.lastIndexOf('/') + 1)) {
        files.add((f, await f.stat()));
      }
    }
    files.sort((a, b) => b.$2.modified.compareTo(a.$2.modified));
    int total = 0;
    for (final (File f, FileStat s) in files) {
      total += s.size;
      if (total <= maxBytes) continue;
      await f.delete();
      final File mime = File('${f.path}.mime');
      if (mime.existsSync()) await mime.delete();
    }
  }
}
