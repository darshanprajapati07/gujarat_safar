import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/features/music/data/song_cache.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('gs_cache_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  SongCache cache([int max = 100]) =>
      SongCache(root: () async => tmp, maxBytes: max);

  test('a saved song is found again, others are not', () async {
    final SongCache c = cache();
    expect(await c.saved('https://x/a.mp3'), isNull);
    (await c.reserve('https://x/a.mp3'))!.writeAsStringSync('song');
    expect((await c.saved('https://x/a.mp3'))!.readAsStringSync(), 'song');
    expect(await c.saved('https://x/b.mp3'), isNull);
  });

  test('a song still being saved is not saved twice at once', () async {
    final SongCache c = cache();
    final File f = (await c.reserve('u'))!;
    File('${f.path}.part').writeAsStringSync('half');
    expect(await c.reserve('u'), isNull);
    // The first try failed and cleaned up: it may be tried again.
    File('${f.path}.part').deleteSync();
    expect(await c.reserve('u'), isNotNull);
  });

  test('half-finished files from an earlier run are removed', () async {
    final File f = (await cache().reserve('u'))!;
    final File part = File('${f.path}.part')..writeAsStringSync('half');
    expect(await cache().reserve('u'), isNotNull);
    expect(part.existsSync(), isFalse);
  });

  test('songs not played for longest go first when space runs out', () async {
    final SongCache c = cache();
    Future<File> put(String url, int day) async {
      final File f = (await c.reserve(url))!..writeAsStringSync('x' * 60);
      f.setLastModifiedSync(DateTime(2026, 1, day));
      return f;
    }

    final File old = await put('old', 1);
    final File fresh = File((await c.reserve('new'))!.path)
      ..writeAsStringSync('x' * 60);
    await c.trim();
    expect(old.existsSync(), isFalse);
    expect(fresh.existsSync(), isTrue);
  });
}
