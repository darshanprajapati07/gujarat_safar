import 'music.dart';

/// Plays one recording at a time; the controller owns the queue.
abstract interface class MusicEngine {
  /// Called once. [remote] is what the lock screen, notification and
  /// headset buttons do.
  void connect({
    required void Function(MusicEngineEvent event) onEvent,
    required MusicRemote remote,
  });

  /// Loads and starts [track]. [title] and [artist] are for the lock screen.
  Future<void> start(
    Track track, {
    required String title,
    String? artist,
    String? localPath,
    required double speed,
  });

  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration to);
  Future<void> setSpeed(double speed);
  Future<void> stop();
}

/// Buttons outside the app.
abstract interface class MusicRemote {
  Future<void> play();
  Future<void> pause();
  Future<void> next();
  Future<void> previous();
  Future<void> seek(Duration to);
  Future<void> close();
}

class MusicEngineEvent {
  const MusicEngineEvent({
    this.position,
    this.duration,
    this.playing,
    this.loading,
    this.ended = false,
    this.failed = false,
  });

  final Duration? position;
  final Duration? duration;
  final bool? playing;
  final bool? loading;
  final bool ended;
  final bool failed;
}
