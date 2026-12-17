import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Songs played more than once on this phone, kept so that playing them
/// again doesn't fetch them again. The phone may clear this at any time.
/// Downloads the user asked for are kept elsewhere (music_downloads.dart).
///
/// Saving runs beside playback, never inside it: if it fails, the song
/// still plays from the internet.
class SongCache {
  SongCache({
    Future<Directory> Function()? root,
    Stream<List<int>> Function(Uri url)? fetch,
    this.maxBytes = 300 << 20,
  }) : _root = root ?? getTemporaryDirectory,
       _fetch = fetch ?? _get;

  final Future<Directory> Function() _root;
  final Stream<List<int>> Function(Uri url) _fetch;
  final int maxBytes;
  Future<Directory>? _dir;
  final Set<String> _saving = <String>{};

  /// The file at [url]; fails unless all of it arrives.
  static Stream<List<int>> _get(Uri url) async* {
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final HttpClientResponse r = await (await client.getUrl(url)).close();
      if (r.statusCode != 200) throw HttpException('${r.statusCode}');
      int got = 0;
      await for (final List<int> part in r.timeout(
        const Duration(seconds: 30),
      )) {
        got += part.length;
        yield part;
      }
      if (r.contentLength >= 0 && got != r.contentLength) {
        throw const HttpException('cut short');
      }
    } finally {
      client.close(force: true);
    }
  }

  Future<Directory> _open() => _dir ??= () async {
    final Directory d = Directory('${(await _root()).path}/gs_song_cache');
    await d.create(recursive: true);
    // Half-finished files from an earlier run are no use.
    await for (final FileSystemEntity f in d.list()) {
      if (f is File && f.path.endsWith('.part')) await f.delete();
    }
    return d;
  }();

  Future<String> _path(String url, String ext) async =>
      '${(await _open()).path}/${sha256.convert(utf8.encode(url))}.$ext';

  /// The whole song, if it is here.
  Future<File?> saved(String url) async {
    final File f = File(await _path(url, 'song'));
    if (!f.existsSync()) return null;
    await f.setLastModified(DateTime.now());
    return f;
  }

  /// Notes that [url] was played from the internet; saves it if it was
  /// also played before.
  Future<void> played(String url) async {
    final File seen = File(await _path(url, 'seen'));
    if (!seen.existsSync()) {
      await seen.create();
      return;
    }
    final File song = File(await _path(url, 'song'));
    if (song.existsSync() || !_saving.add(url)) return;
    final File part = File(await _path(url, 'part'));
    try {
      final RandomAccessFile out = await part.open(mode: FileMode.write);
      try {
        await for (final List<int> bytes in _fetch(Uri.parse(url))) {
          await out.writeFrom(bytes);
        }
      } finally {
        await out.close();
      }
      await part.rename(song.path);
      await _trim();
    } finally {
      if (part.existsSync()) await part.delete();
      _saving.remove(url);
    }
  }

  /// Forgets a saved song that would not play.
  Future<void> drop(String url) async {
    final File f = File(await _path(url, 'song'));
    if (f.existsSync()) await f.delete();
  }

  /// Removes the songs not played for longest until the rest fit.
  Future<void> _trim() async {
    final List<(File, FileStat)> files = <(File, FileStat)>[
      await for (final FileSystemEntity f in (await _open()).list())
        if (f is File && f.path.endsWith('.song')) (f, await f.stat()),
    ]..sort((a, b) => b.$2.modified.compareTo(a.$2.modified));
    int total = 0;
    for (final (File f, FileStat s) in files) {
      total += s.size;
      if (total > maxBytes) await f.delete();
    }
  }
}
