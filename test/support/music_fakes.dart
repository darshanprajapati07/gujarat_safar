import 'dart:async';

import 'package:gujarat_safar/features/audio/domain/audio_track.dart';
import 'package:gujarat_safar/features/music/application/music_downloads.dart';
import 'package:gujarat_safar/features/music/domain/music.dart';
import 'package:gujarat_safar/features/music/domain/music_engine.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';

// Made-up test data only: no real songs or singers.
LocalizedText guText(String gu, [String? en]) => LocalizedText(gu: gu, en: en);

Track testTrack(
  String id, {
  MusicType type = MusicType.lokgeet,
  String singer = 's1',
  Region? region,
  int? year,
  String? lyrics,
  bool downloadable = false,
  MusicOccasion? occasion,
  List<String> instruments = const <String>[],
}) => Track(
  id: id,
  title: guText('ગીત $id', 'Song $id'),
  type: type,
  audioUrl: 'https://example.com/$id.mp3',
  rightsNote: 'ટીમનું રેકોર્ડિંગ',
  singers: <FeaturedItem>[
    FeaturedItem(id: singer, title: guText('ગાયક $singer', 'Singer $singer')),
  ],
  region: region,
  releaseYear: year,
  occasion: occasion,
  duration: const Duration(minutes: 3, seconds: 20),
  lyrics: lyrics == null ? null : guText(lyrics),
  instruments: <LocalizedText>[for (final String i in instruments) guText(i)],
  downloadable: downloadable,
);

class FakeMusicRepository implements MusicRepository {
  FakeMusicRepository(this.catalog);

  final MusicCatalog catalog;

  @override
  Future<MusicCatalog> load() async => catalog;
}

/// Records what it is told and lets tests send player events.
class FakeMusicEngine implements MusicEngine {
  final List<String> log = <String>[];
  late void Function(MusicEngineEvent) send;
  late MusicRemote remote;
  String? lastPath;

  @override
  void connect({
    required void Function(MusicEngineEvent event) onEvent,
    required MusicRemote remote,
  }) {
    send = onEvent;
    this.remote = remote;
  }

  @override
  Future<void> start(
    Track track, {
    required String title,
    String? artist,
    String? localPath,
    required double speed,
  }) async {
    log.add('start ${track.id}');
    lastPath = localPath;
    send(const MusicEngineEvent(playing: true, loading: false));
  }

  @override
  Future<void> play() async => log.add('play');
  @override
  Future<void> pause() async => log.add('pause');
  @override
  Future<void> seek(Duration to) async => log.add('seek ${to.inSeconds}');
  @override
  Future<void> setSpeed(double speed) async => log.add('speed $speed');
  @override
  Future<void> stop() async => log.add('stop');
}

/// Read-aloud that never makes a sound.
class SilentAudioEngine implements AudioEngine {
  @override
  Future<bool> hasVoice(String languageTag) async => true;
  @override
  Future<void> start(
    AudioTrack track, {
    required double speed,
    required void Function(AudioEngineEvent event) onEvent,
  }) async => onEvent(const AudioEngineEvent(playing: true));
  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> setSpeed(double speed) async {}
  @override
  Future<void> seek(Duration to) async {}
}

class FakeMusicFiles implements MusicFiles {
  final Set<String> saved = <String>{};
  bool fail = false;

  @override
  Future<String?> pathOf(String url) async =>
      saved.contains(url) ? '/files/${url.split('/').last}' : null;

  @override
  Stream<double> download(String url) async* {
    yield 0.5;
    if (fail) throw StateError('no network');
    saved.add(url);
    yield 1;
  }

  @override
  Future<void> remove(String url) async => saved.remove(url);
}
