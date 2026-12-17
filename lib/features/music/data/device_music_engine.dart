import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/music.dart';
import '../domain/music_engine.dart';
import 'song_cache.dart';

/// Plays songs with just_audio, inside an audio_service so they carry on
/// with the screen off and show lock-screen controls.
///
/// The service starts with the first song, not with the app.
class DeviceMusicEngine implements MusicEngine {
  void Function(MusicEngineEvent)? _onEvent;
  late MusicRemote _remote;
  Future<_Handler>? _handler;
  final SongCache _cache = SongCache();

  /// Bumped by every start and stop, so a song still loading when another
  /// is chosen never reports or plays.
  int _generation = 0;

  @override
  void connect({
    required void Function(MusicEngineEvent event) onEvent,
    required MusicRemote remote,
  }) {
    _onEvent = onEvent;
    _remote = remote;
  }

  Future<_Handler> _ready() => _handler ??= () async {
    try {
      final AudioSession session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      return await AudioService.init<_Handler>(
        builder: () =>
            _Handler(_remote, (MusicEngineEvent e) => _onEvent?.call(e)),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.gujaratsafar.music',
          androidNotificationChannelName: 'સંગીત / Music',
          androidNotificationIcon: 'drawable/ic_stat_music',
          androidStopForegroundOnPause: true,
          androidNotificationOngoing: true,
        ),
      );
    } catch (_) {
      _handler = null; // Try again with the next song.
      rethrow;
    }
  }();

  @override
  Future<void> start(
    Track track, {
    required String title,
    String? artist,
    String? localPath,
    required double speed,
  }) async {
    final int mine = ++_generation;
    try {
      final _Handler h = await _ready();
      if (mine != _generation) return;
      await h.load(
        MediaItem(
          id: track.id,
          title: title,
          artist: artist,
          duration: track.duration,
          artUri: track.imageUrl == null ? null : Uri.parse(track.imageUrl!),
        ),
        localPath == null
            ? await _source(track.audioUrl)
            : AudioSource.uri(Uri.file(localPath)),
        speed,
        online: localPath == null ? Uri.parse(track.audioUrl) : null,
        isCurrent: () => mine == _generation,
      );
    } catch (e) {
      // A newer song replaced this one while it was loading: not a fault.
      if (mine != _generation || e is PlayerInterruptedException) return;
      debugPrint('Music failed: $e');
      _onEvent?.call(const MusicEngineEvent(failed: true));
    }
  }

  /// The copy kept from an earlier play; else a stream that keeps one.
  /// Saving is a bonus: any trouble with it means plain streaming.
  Future<AudioSource> _source(String url) async {
    final Uri uri = Uri.parse(url);
    if (Platform.isAndroid) {
      try {
        final File? saved = await _cache.saved(url);
        if (saved != null) return AudioSource.uri(Uri.file(saved.path));
        final File? keepIn = await _cache.reserve(url);
        if (keepIn != null) {
          // ignore: experimental_member_use
          return LockCachingAudioSource(uri, cacheFile: keepIn);
        }
      } on FileSystemException catch (e) {
        debugPrint('Song cache unavailable: $e');
      }
    }
    return AudioSource.uri(uri);
  }

  Future<void> _with(Future<void> Function(_Handler h) act) async {
    final Future<_Handler>? f = _handler;
    if (f == null) return;
    try {
      await act(await f);
    } catch (e) {
      debugPrint('Music control failed: $e');
    }
  }

  @override
  Future<void> play() => _with((_Handler h) => h.resume());

  @override
  Future<void> pause() => _with((_Handler h) => h.player.pause());

  @override
  Future<void> seek(Duration to) => _with((_Handler h) => h.player.seek(to));

  @override
  Future<void> setSpeed(double speed) =>
      _with((_Handler h) => h.player.setSpeed(speed));

  @override
  Future<void> stop() {
    _generation++;
    return _with((_Handler h) => h.shutDown());
  }
}

class _Handler extends BaseAudioHandler with SeekHandler {
  _Handler(this._remote, this._emit) {
    player.playbackEventStream.listen(
      (PlaybackEvent _) => _broadcast(),
      onError: (Object e, StackTrace _) {
        // While a song is being loaded, load() deals with it.
        if (!_starting) unawaited(_recover(e));
      },
    );
    player.playerStateStream.listen((PlayerState s) {
      _broadcast();
      if (s.processingState == ProcessingState.completed) {
        if (!_ended) {
          _ended = true;
          _emit(const MusicEngineEvent(ended: true));
        }
        return;
      }
      if (s.processingState == ProcessingState.idle || _starting) return;
      _emit(
        MusicEngineEvent(
          playing: s.playing,
          loading:
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering,
        ),
      );
    });
    player.positionStream.listen((Duration p) {
      if (!_ended && player.processingState != ProcessingState.idle) {
        _emit(MusicEngineEvent(position: p));
      }
    });
    player.durationStream.listen((Duration? d) {
      if (d == null) return;
      _emit(MusicEngineEvent(duration: d));
      final MediaItem? item = mediaItem.value;
      if (item != null && item.duration != d) {
        mediaItem.add(item.copyWith(duration: d));
      }
    });
  }

  final AudioPlayer player = AudioPlayer();
  final MusicRemote _remote;
  final void Function(MusicEngineEvent) _emit;
  bool _ended = false;

  /// Between choosing a song and playing it. The player passes through
  /// "ready but not playing" then, which must not look like a pause.
  bool _starting = false;

  /// Where to stream from directly if the first way of playing fails.
  Uri? _online;

  /// Playback broke off: go on from the same place, streaming directly,
  /// once. If that fails too, say so.
  Future<void> _recover(Object error) async {
    final Uri? online = _online;
    _online = null;
    if (online == null) {
      _emit(const MusicEngineEvent(failed: true));
      return;
    }
    debugPrint('Music: streaming directly after $error');
    final String? id = mediaItem.value?.id;
    final Duration at = player.position;
    final bool playing = player.playing;
    _starting = true;
    try {
      await player.setAudioSource(AudioSource.uri(online), initialPosition: at);
      if (mediaItem.value?.id != id) return;
      _starting = false;
      _emit(MusicEngineEvent(playing: playing, loading: false));
    } on PlayerInterruptedException {
      // Another song was chosen meanwhile.
    } catch (_) {
      if (mediaItem.value?.id == id) {
        _emit(const MusicEngineEvent(failed: true));
      }
    }
  }

  Future<void> load(
    MediaItem item,
    AudioSource source,
    double speed, {
    required Uri? online,
    required bool Function() isCurrent,
  }) async {
    mediaItem.add(item);
    _starting = true;
    _online = null;
    try {
      await player.setAudioSource(source);
      _online = online;
    } on PlayerInterruptedException {
      rethrow;
    } catch (_) {
      if (online == null || !isCurrent()) rethrow;
      await player.setAudioSource(AudioSource.uri(online));
    }
    if (!isCurrent()) return;
    _ended = false;
    await player.setSpeed(speed);
    if (!isCurrent()) return;
    _starting = false;
    _emit(const MusicEngineEvent(playing: true, loading: false));
    // play() completes when the song does; nothing waits for that.
    unawaited(player.play());
  }

  Future<void> resume() async {
    if (player.processingState == ProcessingState.completed) {
      _ended = false;
      await player.seek(Duration.zero);
    }
    unawaited(player.play());
  }

  Future<void> shutDown() async {
    await player.stop();
    await super.stop();
  }

  void _broadcast() {
    final bool playing = player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: <MediaControl>[
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const <MediaAction>{MediaAction.seek},
        androidCompactActionIndices: const <int>[0, 1, 2],
        // "Completed" is shown as loading: the next song follows at once,
        // and the notification must not go away between the two.
        processingState: switch (player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.buffering,
        },
        playing: playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
      ),
    );
  }

  @override
  Future<void> play() => _remote.play();
  @override
  Future<void> pause() => _remote.pause();
  @override
  Future<void> skipToNext() => _remote.next();
  @override
  Future<void> skipToPrevious() => _remote.previous();
  @override
  Future<void> seek(Duration position) => _remote.seek(position);
  @override
  Future<void> stop() => _remote.close();

  /// The app was swiped away: stop, unless music is playing.
  @override
  Future<void> onTaskRemoved() async {
    if (!player.playing) await _remote.close();
  }
}
