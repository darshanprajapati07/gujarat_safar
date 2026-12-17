import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/dance/application/dance_progress.dart';
import 'package:gujarat_safar/features/dance/domain/dance.dart';
import 'package:gujarat_safar/features/dance/domain/taal.dart';
import 'package:gujarat_safar/features/sync/domain/library_snapshot.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/dance_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/watch_video.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Made-up test data only.
Dance _dance(
  String id, {
  DanceType? type,
  Region? region,
  DancedBy? by,
  bool featured = false,
  bool video = false,
}) => Dance(
  featured: featured,
  item: CultureItem(
    id: id,
    title: LocalizedText(gu: 'નૃત્ય $id'),
    dance: DanceInfo(type: type, region: region, dancedBy: by),
    watchVideos: <WatchVideo>[
      if (video) const WatchVideo(youtubeId: 'AAAAAAAAAAA', by: 'ચેનલ'),
    ],
  ),
);

void main() {
  group('YouTube videos', () {
    test('the id is read from the usual links, and from nothing else', () {
      for (final String ok in <String>[
        'https://www.youtube.com/watch?v=AAAAAAAAAAA',
        'https://m.youtube.com/watch?t=5&v=AAAAAAAAAAA',
        'https://youtu.be/AAAAAAAAAAA?si=x',
        'https://www.youtube.com/shorts/AAAAAAAAAAA',
        ' https://www.youtube-nocookie.com/embed/AAAAAAAAAAA ',
      ]) {
        expect(WatchVideo.idFrom(ok), 'AAAAAAAAAAA', reason: ok);
      }
      for (final String? bad in <String?>[
        null,
        '',
        'AAAAAAAAAAA',
        'http://www.youtube.com/watch?v=AAAAAAAAAAA',
        'https://example.com/watch?v=AAAAAAAAAAA',
        'https://www.youtube.com/@channel',
        "https://www.youtube.com/watch?v=AAAAAAAAAA'",
        'https://www.youtube.com.example.com/watch?v=AAAAAAAAAAA',
      ]) {
        expect(WatchVideo.idFrom(bad), isNull, reason: '$bad');
      }
    });

    test('one without a channel name or a usable link is left out', () {
      final CultureItem item = ContentMappers.culture('a', <String, Object?>{
        'title': <String, Object?>{'gu': 'નૃત્ય'},
        'category': 'folkDance',
        'watchVideos': <Object?>[
          <String, Object?>{
            'url': 'https://youtu.be/AAAAAAAAAAA',
            'by': 'ચેનલ',
          },
          <String, Object?>{'url': 'https://youtu.be/BBBBBBBBBBB'},
          <String, Object?>{'url': 'https://example.com', 'by': 'ચેનલ'},
          7,
        ],
      })!;
      expect(item.watchVideos.single.youtubeId, 'AAAAAAAAAAA');
      expect(item.watchVideos.single.by, 'ચેનલ');
    });
  });

  test('dances are grouped by kind, those without one under other', () {
    final Map<DanceType, List<Dance>> g = groupDances(<Dance>[
      _dance('a', type: DanceType.work),
      _dance('b'),
      _dance('c', type: DanceType.garba),
      _dance('d', type: DanceType.work),
    ]);
    expect(g.keys, <DanceType>[
      DanceType.garba,
      DanceType.work,
      DanceType.other,
    ]);
    expect(g[DanceType.work]!.map((Dance d) => d.id), <String>['a', 'd']);
  });

  test('can be narrowed to dances with a video', () {
    const DanceFilter f = DanceFilter(withVideo: true);
    expect(f.isEmpty, isFalse);
    expect(f.matches(_dance('a', video: true)), isTrue);
    expect(f.matches(_dance('b')), isFalse);
  });

  group('reading a dance', () {
    Map<String, Object?> doc(Map<String, Object?> extra) => <String, Object?>{
      'title': <String, Object?>{'gu': 'નૃત્ય'},
      'category': 'folkDance',
      ...extra,
    };

    test('keeps what is known and drops what is not valid', () {
      final DanceInfo d = ContentMappers.culture(
        'a',
        doc(<String, Object?>{
          'danceType': 'raas',
          'formation': 'spiral',
          'dancedBy': 'men',
          'inHands': 'sticks',
          'danceRegion': 'saurashtra',
          'beats': 8,
          'clapBeats': <Object?>[5, 1, 1, 9, 'x'],
        }),
      )!.dance!;
      expect(d.type, DanceType.raas);
      expect(d.formation, isNull);
      expect(d.region, Region.saurashtra);
      expect(d.clapBeats, <int>[1, 5]);
    });

    test('a taal outside 2 to 16 beats is ignored', () {
      final DanceInfo d = ContentMappers.culture(
        'a',
        doc(<String, Object?>{
          'beats': 40,
          'clapBeats': <Object?>[1],
        }),
      )!.dance!;
      expect(d.beats, isNull);
      expect(d.clapBeats, isEmpty);
    });

    test('other culture items are not dances', () {
      expect(
        ContentMappers.culture(
          'a',
          doc(<String, Object?>{'category': 'crafts'}),
        )!.dance,
        isNull,
      );
    });
  });

  test('featured dances first, then by kind', () {
    final List<Dance> l = sortDances(<Dance>[
      _dance('c', type: DanceType.work),
      _dance('b', type: DanceType.garba),
      _dance('a', type: DanceType.raas, featured: true),
    ]);
    expect(l.map((Dance d) => d.id), <String>['a', 'b', 'c']);
  });

  test('choices combine; a dance for everyone suits women and men', () {
    final Dance garba = _dance(
      'g',
      type: DanceType.garba,
      by: DancedBy.everyone,
    );
    final Dance raas = _dance(
      'r',
      type: DanceType.raas,
      by: DancedBy.men,
      region: Region.saurashtra,
    );
    const DanceFilter women = DanceFilter(dancedBy: DancedBy.women);
    expect(women.matches(garba), isTrue);
    expect(women.matches(raas), isFalse);
    final DanceFilter f = const DanceFilter(type: DanceType.raas)
        .copyWith(region: () => Region.saurashtra);
    expect(f.matches(raas), isTrue);
    expect(f.matches(garba), isFalse);
    expect(f.copyWith(type: () => null, region: () => null).isEmpty, isTrue);
  });

  group('taal', () {
    test('claps can be moved, and go when the round gets shorter', () {
      TaalPattern p = TaalPattern.opening(3);
      expect(p.claps, <int>{1, 2, 3});
      p = p.toggle(2).toggle(7);
      expect(p.claps, <int>{1, 3, 7});
      expect(p.withBeats(6).claps, <int>{1, 3});
      expect(p.withBeats(99).beats, DanceInfo.maxBeats);
    });

    test('each beat starts on time, round after round', () {
      final TaalAudio a = renderTaal(
        const TaalPattern(beats: 4, claps: <int>{1}),
        rounds: taalRounds(4, 60),
        sound: TaalSound.clap,
      );
      // Two rounds of four seconds make the shortest loop of eight.
      expect(a.length, const Duration(seconds: 8));
      expect(a.beatAt(Duration.zero), 1);
      expect(a.beatAt(const Duration(milliseconds: 999)), 1);
      expect(a.beatAt(const Duration(milliseconds: 1001)), 2);
      expect(a.beatAt(const Duration(milliseconds: 4001)), 1);
      expect(a.beatAt(const Duration(milliseconds: 7990)), 4);
    });

    test('the sound is a valid file, loud on the beat and never clipped', () {
      for (final TaalSound s in TaalSound.values) {
        final TaalAudio a = renderTaal(
          const TaalPattern(beats: 2, claps: <int>{1}),
          rounds: <int>[60],
          sound: s,
        );
        final ByteData d = ByteData.sublistView(a.wav);
        expect(ascii.decode(a.wav.sublist(0, 4)), 'RIFF');
        expect(d.getUint32(40, Endian.little), a.wav.length - 44);
        expect(a.wav.length, 44 + 2 * 22050 * 2);
        int peak(double from, double to) {
          int top = 0;
          for (int i = (from * 22050).round(); i < to * 22050; i++) {
            final int v = d.getInt16(44 + i * 2, Endian.little).abs();
            if (v > top) top = v;
          }
          return top;
        }

        expect(peak(0, 0.1), inInclusiveRange(12000, 31999), reason: '$s');
        expect(peak(0.7, 0.95), lessThan(400), reason: '$s');
        // The clapped beat stands out from the plain one.
        expect(peak(0, 0.1), greaterThan(peak(1, 1.1) * 1.5), reason: '$s');
      }
    });

    test('"rising" gets faster but stays within reach', () {
      final List<int> r = taalRounds(8, 100, rising: true);
      expect(r.first, 100);
      expect(r.last, 170);
      for (int i = 1; i < r.length; i++) {
        expect(r[i], greaterThanOrEqualTo(r[i - 1]));
      }
      expect(taalRounds(8, 190, rising: true).last, maxTempo);
    });
  });

  group('practice', () {
    late ProviderContainer c;
    late DanceProgressController ctl;

    Future<void> open(Map<String, Object> stored) async {
      SharedPreferences.setMockInitialValues(stored);
      final SharedPreferences p = await SharedPreferences.getInstance();
      c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(p)],
      );
      addTearDown(c.dispose);
      ctl = c.read(danceProgressProvider.notifier);
    }

    test(
      'a minute a day lights one lamp; the tenth day starts again',
      () async {
        await open(<String, Object>{});
        DateTime now = DateTime(2026, 10, 1, 20);
        ctl.clock = () => now;
        expect(await ctl.practised(const Duration(seconds: 40)), isFalse);
        expect(c.read(danceProgressProvider).litLamps, 0);
        expect(await ctl.practised(const Duration(seconds: 25)), isTrue);
        expect(await ctl.practised(const Duration(minutes: 5)), isFalse);
        expect(c.read(danceProgressProvider).litLamps, 1);
        for (int i = 0; i < 8; i++) {
          now = now.add(const Duration(days: 1));
          await ctl.practised(const Duration(minutes: 1));
        }
        expect(c.read(danceProgressProvider).litLamps, 9);
        now = now.add(const Duration(days: 1));
        await ctl.practised(const Duration(minutes: 1));
        expect(c.read(danceProgressProvider).litLamps, 1);
        expect(c.read(danceProgressProvider).garlands, 1);
      },
    );

    test('is kept on the phone, and two phones merge', () async {
      await open(<String, Object>{});
      ctl.clock = () => DateTime(2026, 10, 1);
      await ctl.toggleLearned('garba');
      await ctl.practised(const Duration(minutes: 2));
      final SharedPreferences p = c.read(sharedPreferencesProvider);
      final LibrarySnapshot a = LibrarySnapshot.read(p);
      final LibrarySnapshot b = LibrarySnapshot(<String, Object>{
        DanceProgressController.storageKey: jsonEncode(<Object>[
          <String, Object>{'kind': 'learned', 'id': 'hudo', 'at': 5},
        ]),
      });
      await LibrarySnapshot.merge(a, b).write(p);
      c.invalidate(danceProgressProvider);
      final DanceProgress d = c.read(danceProgressProvider);
      expect(d.learned.keys, containsAll(<String>['garba', 'hudo']));
      expect(d.litLamps, 1);
    });

    test('unreadable storage starts empty', () async {
      await open(<String, Object>{
        DanceProgressController.storageKey: 'not json',
      });
      expect(c.read(danceProgressProvider).learned, isEmpty);
    });
  });
}
