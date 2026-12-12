import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:video_player/video_player.dart';

import '../domain/audio_track.dart';

/// Plays narrations with the media player and reads text with the phone's
/// text-to-speech voice.
class DeviceAudioEngine implements AudioEngine {
  VideoPlayerController? _player;
  void Function()? _playerListener;

  final FlutterTts _tts = FlutterTts();
  bool _ttsReady = false;
  List<String> _chunks = const <String>[];
  int _chunk = 0;

  /// Where in the current chunk the last speak() began, and how far into
  /// the chunk speech has got (from the word events).
  int _pieceStart = 0;
  int _spoken = 0;
  int _doneBefore = 0;
  int _total = 1;
  bool _ttsActive = false;
  bool _ttsPaused = false;

  /// Bumped on every start, pause and stop, so an older speech loop that is
  /// still finishing never carries on.
  int _generation = 0;
  double _speed = 1;
  void Function(AudioEngineEvent)? _onEvent;

  @override
  Future<bool> hasVoice(String languageTag) async {
    try {
      final Object? ok = await _tts.isLanguageAvailable(languageTag);
      return ok == true || ok == 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> start(
    AudioTrack track, {
    required double speed,
    required void Function(AudioEngineEvent event) onEvent,
  }) async {
    await stop();
    _onEvent = onEvent;
    _speed = speed;
    if (track.isReadAloud) {
      await _startSpeech(track);
    } else {
      await _startNarration(track);
    }
  }

  Future<void> _startNarration(AudioTrack track) async {
    final VideoPlayerController c = VideoPlayerController.networkUrl(
      Uri.parse(track.url!),
      videoPlayerOptions: VideoPlayerOptions(
        allowBackgroundPlayback: true,
        mixWithOthers: false,
      ),
    );
    _player = c;
    bool ended = false;
    void listen() {
      final VideoPlayerValue v = c.value;
      if (v.hasError) {
        _onEvent?.call(const AudioEngineEvent(failed: true));
        return;
      }
      final Duration d = v.duration;
      final bool finished =
          v.isInitialized &&
          d > Duration.zero &&
          !v.isPlaying &&
          v.position >= d - const Duration(milliseconds: 300);
      if (finished && !ended) {
        ended = true;
        _onEvent?.call(AudioEngineEvent(position: d, duration: d, ended: true));
        return;
      }
      _onEvent?.call(
        AudioEngineEvent(
          position: v.position,
          duration: d > Duration.zero ? d : null,
          progress: d > Duration.zero
              ? (v.position.inMilliseconds / d.inMilliseconds).clamp(0.0, 1.0)
              : 0,
          playing: v.isPlaying,
        ),
      );
    }

    _playerListener = listen;
    c.addListener(listen);
    try {
      await c.initialize().timeout(const Duration(seconds: 20));
      await c.setPlaybackSpeed(_speed);
      await c.play();
    } catch (_) {
      _onEvent?.call(const AudioEngineEvent(failed: true));
    }
  }

  Future<void> _ensureTts() async {
    if (_ttsReady) return;
    _ttsReady = true;
    await _tts.awaitSpeakCompletion(true);
    // A failed sentence never "completes", so speak() would wait forever:
    // end the read-aloud here instead.
    _tts.setErrorHandler((dynamic message) {
      if (!_ttsActive) return;
      _ttsActive = false;
      _generation++;
      _onEvent?.call(const AudioEngineEvent(failed: true));
    });
    _tts.setProgressHandler((String text, int start, int end, String word) {
      if (!_ttsActive || _ttsPaused) return;
      _spoken = _pieceStart + start;
      _onEvent?.call(
        AudioEngineEvent(
          progress: ((_doneBefore + _spoken) / _total).clamp(0.0, 1.0),
          playing: true,
        ),
      );
    });
  }

  /// Android's engine: 0.5 is normal speed.
  double get _rate => (0.5 * _speed).clamp(0.1, 1.0);

  Future<void> _startSpeech(AudioTrack track) async {
    await _ensureTts();
    // Short pieces: online voices reject long requests, and pausing
    // resumes within the current piece.
    _chunks = speechChunks(track.text!, max: 400);
    _total = _chunks.fold<int>(0, (int n, String c) => n + c.length);
    if (_total == 0) _total = 1;
    _chunk = 0;
    _pieceStart = 0;
    _spoken = 0;
    _doneBefore = 0;
    _ttsPaused = false;
    _ttsActive = true;
    try {
      await _tts.setLanguage(track.languageTag!);
      await _preferOfflineVoice(track.languageTag!);
      await _tts.setSpeechRate(_rate);
    } catch (_) {
      _ttsActive = false;
      _onEvent?.call(const AudioEngineEvent(failed: true));
      return;
    }
    unawaited(_speakFromHere(++_generation));
  }

  /// Google's default voice for some languages (Gujarati among them) is an
  /// online one. Use a downloaded voice when the phone has one, so reading
  /// works offline and doesn't fail on a weak connection.
  Future<void> _preferOfflineVoice(String languageTag) async {
    try {
      final Object? raw = await _tts.getVoices;
      if (raw is! List) return;
      final String want = languageTag.toLowerCase();
      for (final Object? v in raw) {
        if (v is! Map) continue;
        final String locale = '${v['locale']}'.toLowerCase();
        final String features = '${v['features']}';
        if (locale == want &&
            v['network_required'] == '0' &&
            !features.contains('notInstalled')) {
          await _tts.setVoice(<String, String>{
            'name': '${v['name']}',
            'locale': '${v['locale']}',
          });
          return;
        }
      }
    } catch (_) {
      // Keep the engine's default voice.
    }
  }

  /// Speaks the rest of the current chunk, then the following chunks.
  Future<void> _speakFromHere(int generation) async {
    bool current() => generation == _generation && _ttsActive && !_ttsPaused;
    while (current() && _chunk < _chunks.length) {
      final String chunk = _chunks[_chunk];
      _onEvent?.call(const AudioEngineEvent(playing: true));
      try {
        await _tts.speak(chunk.substring(_pieceStart));
      } catch (_) {
        if (!current()) return;
        _ttsActive = false;
        _onEvent?.call(const AudioEngineEvent(failed: true));
        return;
      }
      if (!current()) return;
      _doneBefore += chunk.length;
      _chunk++;
      _pieceStart = 0;
      _spoken = 0;
    }
    if (current()) {
      _ttsActive = false;
      _onEvent?.call(const AudioEngineEvent(progress: 1, ended: true));
    }
  }

  @override
  Future<void> pause() async {
    if (_player != null) {
      await _player!.pause();
      return;
    }
    if (_ttsActive && !_ttsPaused) {
      // Android has no real pause: stop, and resume from the current word.
      _ttsPaused = true;
      _generation++;
      await _tts.stop();
      if (_chunk < _chunks.length) {
        final String c = _chunks[_chunk];
        int at = _spoken.clamp(0, c.length);
        while (at > 0 && c[at - 1] != ' ' && c[at - 1] != '\n') {
          at--;
        }
        _pieceStart = at;
      }
      _onEvent?.call(const AudioEngineEvent(playing: false));
    }
  }

  @override
  Future<void> resume() async {
    if (_player != null) {
      await _player!.play();
      return;
    }
    if (_ttsActive && _ttsPaused) {
      _ttsPaused = false;
      unawaited(_speakFromHere(++_generation));
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    _speed = speed;
    if (_player != null) {
      await _player!.setPlaybackSpeed(speed);
    } else if (_ttsReady) {
      // The new rate applies from the next speak(): restart at this word.
      final bool speaking = _ttsActive && !_ttsPaused;
      if (speaking) await pause();
      await _tts.setSpeechRate(_rate);
      if (speaking) await resume();
    }
  }

  @override
  Future<void> seek(Duration to) async => _player?.seekTo(to);

  @override
  Future<void> stop() async {
    _onEvent = null;
    final VideoPlayerController? c = _player;
    _player = null;
    if (c != null) {
      if (_playerListener != null) c.removeListener(_playerListener!);
      await c.dispose();
    }
    _generation++;
    if (_ttsActive) {
      _ttsActive = false;
      _ttsPaused = false;
      await _tts.stop();
    }
  }
}
