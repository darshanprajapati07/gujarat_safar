import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/device_audio_engine.dart';
import '../domain/audio_track.dart';

/// The engine that really plays sound; tests replace it.
final audioEngineProvider = Provider<AudioEngine>((ref) => DeviceAudioEngine());

final audioProvider = NotifierProvider<AudioController, AudioState>(
  AudioController.new,
);

/// One thing plays at a time, app-wide: pages start it, the mini player
/// and the page's listen card control it.
class AudioController extends Notifier<AudioState> {
  static const List<double> speeds = <double>[0.75, 1, 1.25, 1.5];

  /// Kept from the start: providers can't be read while shutting down.
  late AudioEngine _engine;

  /// Ignores events from a track that has since been replaced.
  int _session = 0;

  @override
  AudioState build() {
    final AudioEngine engine = ref.watch(audioEngineProvider);
    _engine = engine;
    ref.onDispose(engine.stop);
    return const AudioState();
  }

  Future<void> play(AudioTrack track) async {
    final int session = ++_session;
    final double speed = state.speed;
    state = AudioState(track: track, phase: AudioPhase.loading, speed: speed);
    if (track.isReadAloud && !await _engine.hasVoice(track.languageTag!)) {
      if (session != _session) return;
      state = state.copyWith(
        phase: AudioPhase.error,
        problem: AudioProblem.noVoice,
      );
      return;
    }
    if (session != _session) return;
    await _engine.start(
      track,
      speed: speed,
      onEvent: (AudioEngineEvent e) {
        if (session == _session) _apply(e);
      },
    );
  }

  void _apply(AudioEngineEvent e) {
    if (e.failed) {
      state = state.copyWith(
        phase: AudioPhase.error,
        problem: AudioProblem.failed,
      );
      return;
    }
    if (e.ended) {
      state = state.copyWith(
        phase: AudioPhase.ended,
        progress: 1,
        position: e.position,
        duration: e.duration,
      );
      return;
    }
    final AudioPhase phase = switch (e.playing) {
      true => AudioPhase.playing,
      false => AudioPhase.paused,
      null => state.phase,
    };
    state = state.copyWith(
      phase: phase,
      position: e.position,
      duration: e.duration,
      progress: e.progress,
    );
  }

  /// Plays [track], or pauses/resumes it if it is the one already loaded.
  Future<void> toggle(AudioTrack track) async {
    if (!state.isFor(track.key) ||
        state.phase == AudioPhase.ended ||
        state.phase == AudioPhase.error ||
        state.phase == AudioPhase.idle) {
      return play(track);
    }
    if (state.phase == AudioPhase.playing) return pause();
    if (state.phase == AudioPhase.paused) return resume();
  }

  Future<void> pause() async {
    state = state.copyWith(phase: AudioPhase.paused);
    await _engine.pause();
  }

  Future<void> resume() async {
    state = state.copyWith(phase: AudioPhase.playing);
    await _engine.resume();
  }

  Future<void> seek(Duration to) async {
    state = state.copyWith(position: to);
    await _engine.seek(to);
  }

  /// Moves through [speeds].
  Future<void> nextSpeed() async {
    final int i = speeds.indexOf(state.speed);
    final double next = speeds[(i + 1) % speeds.length];
    state = state.copyWith(speed: next);
    await _engine.setSpeed(next);
  }

  Future<void> close() async {
    _session++;
    state = AudioState(speed: state.speed);
    await _engine.stop();
  }
}
