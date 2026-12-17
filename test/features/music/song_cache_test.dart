import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/features/music/data/song_cache.dart';

void main() {
  late Directory tmp;
  late int fetched;
  setUp(() {
    tmp = Directory.systemTemp.createTempSync('gs_cache_');
    fetched = 0;
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  SongCache cache({int max = 1000, bool broken = false}) => SongCache(
    root: () async => tmp,
    maxBytes: max,
    fetch: (Uri url) async* {
      fetched++;
      yield List<int>.filled(60, 1);
      if (broken) throw const SocketException('lost');
    },
  );

  List<String> names() => <String>[
    for (final FileSystemEntity f in tmp.listSync(recursive: true))
      if (f is File) f.path.split('.').last,
  ];

  test('saved on the second play, then never fetched again', () async {
    final SongCache c = cache();
    await c.played('https://x/a.mp3');
    expect(fetched, 0);
    expect(await c.saved('https://x/a.mp3'), isNull);
    await c.played('https://x/a.mp3');
    expect((await c.saved('https://x/a.mp3'))!.lengthSync(), 60);
    await c.played('https://x/a.mp3');
    expect(fetched, 1);
    expect(await c.saved('https://x/b.mp3'), isNull);
  });

  test('a song is saved once even if played again while saving', () async {
    final SongCache c = cache();
    await c.played('u');
    await Future.wait(<Future<void>>[c.played('u'), c.played('u')]);
    expect(fetched, 1);
  });

  test('a save that breaks off leaves nothing behind', () async {
    final SongCache c = cache(broken: true);
    await c.played('u');
    await expectLater(c.played('u'), throwsA(isA<SocketException>()));
    expect(await c.saved('u'), isNull);
    expect(names(), <String>['seen']);
  });

  test('half-finished files from an earlier run are removed', () async {
    Directory('${tmp.path}/gs_song_cache').createSync();
    File('${tmp.path}/gs_song_cache/old.part').writeAsStringSync('half');
    await cache().saved('u');
    expect(names(), isEmpty);
  });

  test('a saved song that will not play can be dropped', () async {
    final SongCache c = cache();
    await c.played('u');
    await c.played('u');
    await c.drop('u');
    expect(await c.saved('u'), isNull);
  });

  test('songs not played for longest go first when space runs out', () async {
    final SongCache c = cache(max: 100);
    await c.played('old');
    await c.played('old');
    (await c.saved('old'))!.setLastModifiedSync(DateTime(2026));
    await c.played('new');
    await c.played('new');
    expect(await c.saved('old'), isNull);
    expect(await c.saved('new'), isNotNull);
  });
}
