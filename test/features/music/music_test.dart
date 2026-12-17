import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/audio/application/audio_controller.dart';
import 'package:gujarat_safar/features/audio/domain/audio_track.dart';
import 'package:gujarat_safar/features/music/application/music_downloads.dart';
import 'package:gujarat_safar/features/music/application/music_library.dart';
import 'package:gujarat_safar/features/music/application/music_player.dart';
import 'package:gujarat_safar/features/music/application/music_providers.dart';
import 'package:gujarat_safar/features/music/data/firestore_music_repository.dart';
import 'package:gujarat_safar/features/music/domain/music.dart';
import 'package:gujarat_safar/features/music/domain/music_engine.dart';
import 'package:gujarat_safar/features/sync/domain/library_snapshot.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/music_fakes.dart';

void main() {
  late FakeMusicEngine engine;
  late FakeMusicFiles files;
  late ProviderContainer c;

  Future<void> boot([
    Map<String, Object> prefs = const <String, Object>{},
  ]) async {
    SharedPreferences.setMockInitialValues(prefs);
    final SharedPreferences p = await SharedPreferences.getInstance();
    engine = FakeMusicEngine();
    files = FakeMusicFiles();
    c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(p),
        musicEngineProvider.overrideWithValue(engine),
        musicFilesProvider.overrideWithValue(files),
        audioEngineProvider.overrideWithValue(SilentAudioEngine()),
      ],
    );
    addTearDown(c.dispose);
    c.listen(musicPlayerProvider, (_, _) {});
  }

  MusicPlayer player() => c.read(musicPlayerProvider.notifier);
  MusicState state() => c.read(musicPlayerProvider);
  List<String> order() => <String>[
    for (final QueueEntry e in state().queue) e.track.id,
  ];
  final List<Track> abc = <Track>[
    testTrack('a'),
    testTrack('b'),
    testTrack('c'),
  ];
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('player', () {
    test('plays in order, then stops on the last song', () async {
      await boot();
      await player().playAll(abc, source: 'X');
      expect(state().track!.id, 'a');
      expect(state().playing, isTrue);
      engine.send(const MusicEngineEvent(ended: true));
      await settle();
      expect(state().track!.id, 'b');
      await player().next();
      expect(state().hasNext, isFalse);
      engine.send(const MusicEngineEvent(ended: true));
      await settle();
      expect(state().track!.id, 'c');
      expect(state().playing, isFalse);
    });

    test('repeat one plays it again; repeat all wraps round', () async {
      await boot();
      await player().playAll(abc, start: 2);
      player().nextRepeat();
      expect(state().repeat, MusicRepeat.all);
      engine.send(const MusicEngineEvent(ended: true));
      await settle();
      expect(state().track!.id, 'a');
      player().nextRepeat();
      engine.send(const MusicEngineEvent(ended: true));
      await settle();
      expect(state().track!.id, 'a');
      expect(engine.log.where((String l) => l == 'start a').length, 2);
    });

    test('previous restarts the song after a few seconds', () async {
      await boot();
      await player().playAll(abc, start: 1);
      engine.send(const MusicEngineEvent(position: Duration(seconds: 9)));
      await player().previous();
      expect(state().track!.id, 'b');
      expect(engine.log.last, 'seek 0');
      await player().previous();
      expect(state().track!.id, 'a');
    });

    test('shuffle keeps the song playing and undoes itself', () async {
      await boot();
      player().random = Random(3);
      await player().playAll(abc, start: 1);
      player().toggleShuffle();
      expect(state().track!.id, 'b');
      expect(order().toSet(), <String>{'a', 'b', 'c'});
      await player().addToQueue(testTrack('d'));
      player().toggleShuffle();
      expect(order(), <String>['a', 'b', 'c', 'd']);
      expect(state().track!.id, 'b');
    });

    test('play shuffled can be put back in order', () async {
      await boot();
      player().random = Random(1);
      await player().playShuffled(abc);
      expect(state().shuffle, isTrue);
      final String now = state().track!.id;
      player().toggleShuffle();
      expect(order(), <String>['a', 'b', 'c']);
      expect(state().track!.id, now);
    });

    test('queue: play next, remove and reorder', () async {
      await boot();
      await player().playAll(abc);
      await player().playNext(testTrack('n'));
      expect(order(), <String>['a', 'n', 'b', 'c']);
      player().removeAt(0); // The song playing stays.
      expect(order().first, 'a');
      player().removeAt(2);
      player().move(2, 1);
      expect(order(), <String>['a', 'c', 'n']);
      expect(state().track!.id, 'a');
    });

    test('a failure can be retried', () async {
      await boot();
      await player().playAll(abc);
      engine.send(const MusicEngineEvent(failed: true));
      expect(state().failed, isTrue);
      expect(state().playing, isFalse);
      await player().play();
      expect(state().failed, isFalse);
      expect(engine.log.where((String l) => l == 'start a').length, 2);
    });

    test('lock-screen buttons work', () async {
      await boot();
      await player().playAll(abc);
      await engine.remote.next();
      expect(state().track!.id, 'b');
      await engine.remote.pause();
      expect(state().playing, isFalse);
      await engine.remote.close();
      expect(state().track, isNull);
    });

    test('sleep after this song', () async {
      await boot();
      await player().playAll(abc);
      player().sleepAfterSong();
      engine.send(const MusicEngineEvent(ended: true));
      await settle();
      expect(state().track!.id, 'a');
      expect(state().playing, isFalse);
      expect(state().sleepOn, isFalse);
    });

    test('music and read-aloud take turns', () async {
      await boot();
      await player().playAll(abc);
      await c
          .read(audioProvider.notifier)
          .play(
            const AudioTrack.readAloud(
              key: 'x',
              title: 'x',
              route: '/x',
              text: 'x',
              languageTag: 'gu-IN',
            ),
          );
      await settle();
      expect(state().playing, isFalse);
      await player().play();
      expect(c.read(audioProvider).isActive, isFalse);
      expect(state().playing, isTrue);
    });

    test(
      'a song counts as played after 15 seconds, not when skipped',
      () async {
        await boot();
        await player().playAll(abc);
        engine.send(const MusicEngineEvent(position: Duration(seconds: 5)));
        await player().next();
        engine.send(const MusicEngineEvent(position: Duration(seconds: 16)));
        expect(c.read(musicLibraryProvider).recentIds, <String>['b']);
      },
    );
  });

  group('library', () {
    test('likes, follows and playlists survive a restart', () async {
      await boot();
      final MusicLibraryController lib = c.read(musicLibraryProvider.notifier);
      expect(await lib.toggleLike('a'), isTrue);
      await lib.toggleFollow('s1');
      final String id = (await lib.createPlaylist(' ઘર '))!;
      expect(await lib.addToPlaylist(id, 'a'), AddToPlaylistResult.added);
      expect(
        await lib.addToPlaylist(id, 'a'),
        AddToPlaylistResult.alreadyThere,
      );
      await lib.addToPlaylist(id, 'b');
      await lib.addToPlaylist(id, 'c');
      await lib.moveInPlaylist(id, 'c', 'a');
      c.invalidate(musicLibraryProvider);
      final MusicLibrary l = c.read(musicLibraryProvider);
      expect(l.likedIds, <String>['a']);
      expect(l.followedIds, <String>['s1']);
      expect(l.playlist(id)!.title, 'ઘર');
      expect(l.playlist(id)!.trackIds, <String>['c', 'a', 'b']);
      await lib.deletePlaylist(id);
      expect(c.read(musicLibraryProvider).playlists, isEmpty);
    });

    test('recently played is newest first and limited', () async {
      await boot();
      final MusicLibraryController lib = c.read(musicLibraryProvider.notifier);
      int t = 0;
      lib.clock = () => DateTime.fromMillisecondsSinceEpoch(++t);
      for (int i = 0; i < 55; i++) {
        await lib.played('t$i');
      }
      final List<String> ids = c.read(musicLibraryProvider).recentIds;
      expect(ids.length, MusicLibraryController.maxRecent);
      expect(ids.first, 't54');
    });

    test('two phones merge without losing likes', () {
      LibrarySnapshot s(String json) =>
          LibrarySnapshot(<String, Object>{'music_library_v1': json});
      final LibrarySnapshot m = LibrarySnapshot.merge(
        s('[{"kind":"like","id":"a","at":1}]'),
        s(
          '[{"kind":"like","id":"b","at":2},{"kind":"recent","id":"a","at":3}]',
        ),
      );
      final String all = m.values['music_library_v1']! as String;
      expect('"id"'.allMatches(all).length, 3);
    });
  });

  group('downloads', () {
    test('a saved song plays from the phone', () async {
      await boot();
      final Track t = testTrack('a', downloadable: true);
      final MusicDownloads d = c.read(musicDownloadsProvider.notifier);
      expect(await d.download(testTrack('b')), isFalse); // Not allowed.
      expect(await d.download(t), isTrue);
      await settle();
      expect(c.read(musicDownloadsProvider).has('a'), isTrue);
      await player().playAll(<Track>[t]);
      expect(engine.lastPath, '/files/a.mp3');
      await d.remove(t);
      expect(files.saved, isEmpty);
    });

    test('a failed download is not kept', () async {
      await boot();
      files.fail = true;
      final MusicDownloads d = c.read(musicDownloadsProvider.notifier);
      expect(await d.download(testTrack('a', downloadable: true)), isFalse);
      await settle();
      expect(c.read(musicDownloadsProvider).has('a'), isFalse);
      expect(c.read(musicDownloadsProvider).progress, isEmpty);
    });
  });

  group('catalogue', () {
    final MusicCatalog catalog = MusicCatalog(
      tracks: <Track>[
        testTrack('a', year: 1998, region: Region.kutch, instruments: ['ઢોલ']),
        testTrack('b', year: 1972, singer: 's2', type: MusicType.garba),
        testTrack('c', type: MusicType.garba, lyrics: 'શબ્દ એક'),
      ],
    );
    List<String> ids(MusicFilter f) => <String>[
      for (final Track t in f.apply(catalog.tracks)) t.id,
    ];

    test('filters combine', () {
      expect(ids(const MusicFilter(singerId: 's1')), <String>['a', 'c']);
      expect(
        ids(const MusicFilter(singerId: 's1', type: MusicType.garba)),
        <String>['c'],
      );
      expect(ids(const MusicFilter(decade: 1990)), <String>['a']);
      expect(ids(const MusicFilter(instrument: 'ઢોલ')), <String>['a']);
      expect(ids(const MusicFilter(region: Region.saurashtra)), isEmpty);
    });

    test('search covers singers and lyrics, in both languages', () {
      expect(ids(const MusicFilter(text: 'singer S2')), <String>['b']);
      expect(ids(const MusicFilter(text: 'ગાયક s1')), <String>['a', 'c']);
      expect(ids(const MusicFilter(text: 'શબ્દ')), <String>['c']);
    });

    test('songs without a year sort last, either way', () {
      expect(ids(const MusicFilter(sort: MusicSort.oldest)), <String>[
        'b',
        'a',
        'c',
      ]);
      expect(ids(const MusicFilter(sort: MusicSort.newest)), <String>[
        'a',
        'b',
        'c',
      ]);
    });

    test('decades and similar songs', () {
      expect(catalog.decades, <int>[1970, 1990]);
      expect(
        catalog.similarTo(catalog.track('c')!).map((Track t) => t.id),
        <String>['a', 'b'],
      );
    });

    test('the hour picks its songs', () {
      final List<Track> t = <Track>[
        testTrack('p', type: MusicType.prabhatiya),
        testTrack('h', type: MusicType.halarda),
      ];
      expect(songsForHour(t, musicHourOf(6)).single.id, 'p');
      expect(songsForHour(t, musicHourOf(23)).single.id, 'h');
      expect(songsForHour(t, musicHourOf(13)), isEmpty);
    });

    test('documents without playable audio are left out', () {
      final Map<String, dynamic> d = <String, dynamic>{
        'title': <String, String>{'gu': 'ગીત'},
        'musicType': 'garba',
        'audioUrl': 'https://example.com/page.html',
        'releaseYear': 3000,
      };
      expect(MusicMappers.track('x', d), isNull);
      d['audioUrl'] = 'https://example.com/a.mp3';
      final Track t = MusicMappers.track('x', d)!;
      expect(t.type, MusicType.garba);
      expect(t.releaseYear, isNull);
    });
  });

  group('lyrics', () {
    test('timed lines follow the song', () {
      final List<LyricLine> l = parseLyrics(
        '[ti:x]\n[00:05.50]એક\n[00:10]બે\n[00:15.00][00:20.00]ત્રણ',
      );
      expect(l.map((LyricLine x) => x.text), <String>[
        'એક',
        'બે',
        'ત્રણ',
        'ત્રણ',
      ]);
      expect(l.first.at, const Duration(seconds: 5, milliseconds: 500));
      expect(lyricIndexAt(l, const Duration(seconds: 2)), -1);
      expect(lyricIndexAt(l, const Duration(seconds: 12)), 1);
    });

    test('plain lyrics stay plain', () {
      final List<LyricLine> l = parseLyrics('એક\n\nબે');
      expect(l.length, 3);
      expect(lyricIndexAt(l, const Duration(seconds: 9)), -1);
    });
  });
}
