import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/taal.dart';

/// Loops the taal with the phone's media player, whose own clock also moves
/// the lamps, so sound and picture can't drift apart.
class DeviceTaalEngine implements TaalEngine {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _states;

  /// Keeps time if the phone can't play the sound.
  final Stopwatch _silent = Stopwatch();
  Duration _length = Duration.zero;
  int _file = 0;
  int _run = 0;

  @override
  Future<void> play(
    TaalAudio audio, {
    required bool muted,
    required void Function() onStopped,
  }) async {
    final int run = ++_run;
    await _states?.cancel();
    _states = null;
    _length = audio.length;
    try {
      final Directory dir = await getTemporaryDirectory();
      // A new name each time: the player may still hold the last file.
      _file = (_file + 1) % 3;
      final File f = File('${dir.path}/gs_taal_$_file.wav');
      await f.writeAsBytes(audio.wav, flush: true);
      if (run != _run) return;
      final AudioPlayer p = _player ??= AudioPlayer();
      await p.setFilePath(f.path);
      await p.setLoopMode(LoopMode.one);
      await p.setVolume(muted ? 0 : 1);
      if (run != _run) return;
      _silent
        ..stop()
        ..reset();
      bool started = false;
      _states = p.playerStateStream.listen((PlayerState s) {
        if (s.playing) started = true;
        if (started && !s.playing && run == _run) onStopped();
      });
      // Completes only when the loop is stopped.
      unawaited(p.play().catchError((Object _) {}));
    } catch (_) {
      if (run != _run) return;
      _silent
        ..reset()
        ..start();
    }
    await _screen(true);
  }

  @override
  Future<void> setMuted(bool muted) async => _player?.setVolume(muted ? 0 : 1);

  @override
  Duration get position {
    if (_silent.isRunning) {
      return _length == Duration.zero
          ? Duration.zero
          : Duration(
              microseconds:
                  _silent.elapsedMicroseconds % _length.inMicroseconds,
            );
    }
    return _player?.position ?? Duration.zero;
  }

  @override
  Future<void> stop() async {
    _run++;
    _silent.stop();
    await _states?.cancel();
    _states = null;
    await _player?.stop();
    await _screen(false);
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _player?.dispose();
    _player = null;
  }

  static const MethodChannel _channel = MethodChannel('gujarat_safar/screen');

  /// The screen stays on while practising: nobody touches the phone then.
  Future<void> _screen(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepOn', on);
    } on MissingPluginException {
      // Only Android has it.
    }
  }
}
