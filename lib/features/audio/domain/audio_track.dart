/// Something to listen to: a recorded narration, or page text read aloud
/// by the phone's own text-to-speech voice.
class AudioTrack {
  const AudioTrack.narration({
    required this.key,
    required this.title,
    required this.route,
    required String this.url,
    this.narrator,
  })  : text = null,
        languageTag = null;

  const AudioTrack.readAloud({
    required this.key,
    required this.title,
    required this.route,
    required String this.text,
    required String this.languageTag,
  })  : url = null,
        narrator = null;

  /// Identifies the page, e.g. "story:abc", so a page knows it is playing.
  final String key;
  final String title;

  /// Where the page is, for opening it from the mini player.
  final String route;

  final String? url;
  final String? narrator;

  final String? text;

  /// BCP-47, e.g. "gu-IN".
  final String? languageTag;

  bool get isReadAloud => text != null;
}

enum AudioPhase { idle, loading, playing, paused, ended, error }

/// Why a track couldn't play.
enum AudioProblem { none, noVoice, failed }

class AudioState {
  const AudioState({
    this.track,
    this.phase = AudioPhase.idle,
    this.position = Duration.zero,
    this.duration,
    this.progress = 0,
    this.speed = 1,
    this.problem = AudioProblem.none,
  });

  final AudioTrack? track;
  final AudioPhase phase;

  /// Narrations only.
  final Duration position;
  final Duration? duration;

  /// 0-1 for both kinds (read aloud: share of the text spoken).
  final double progress;

  final double speed;
  final AudioProblem problem;

  bool get isActive =>
      track != null &&
      (phase == AudioPhase.loading ||
          phase == AudioPhase.playing ||
          phase == AudioPhase.paused);

  bool isFor(String key) => track?.key == key;

  AudioState copyWith({
    AudioPhase? phase,
    Duration? position,
    Duration? duration,
    double? progress,
    double? speed,
    AudioProblem? problem,
  }) =>
      AudioState(
        track: track,
        phase: phase ?? this.phase,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        progress: progress ?? this.progress,
        speed: speed ?? this.speed,
        problem: problem ?? this.problem,
      );
}

/// What the controller drives: one engine plays one track at a time.
abstract interface class AudioEngine {
  /// Reports progress until the track ends, fails or is stopped.
  Future<void> start(
    AudioTrack track, {
    required double speed,
    required void Function(AudioEngineEvent event) onEvent,
  });

  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> setSpeed(double speed);

  /// Narrations: jump to a time. Read aloud: ignored.
  Future<void> seek(Duration to);

  /// Read aloud only: is there a voice for this language?
  Future<bool> hasVoice(String languageTag);
}

class AudioEngineEvent {
  const AudioEngineEvent({
    this.position,
    this.duration,
    this.progress,
    this.playing,
    this.ended = false,
    this.failed = false,
  });

  final Duration? position;
  final Duration? duration;
  final double? progress;
  final bool? playing;
  final bool ended;
  final bool failed;
}

/// Splits text into pieces short enough for Android's speech engine
/// (about 4000 characters), breaking after sentences where possible.
List<String> speechChunks(String text, {int max = 3000}) {
  final List<String> out = <String>[];
  String rest = text.trim();
  while (rest.length > max) {
    int cut = -1;
    for (final String mark in <String>['\n', '।', '. ', '? ', '! ']) {
      // The mark must end within the limit.
      final int i = rest.lastIndexOf(mark, max - mark.length);
      if (i >= 0 && i + mark.length > cut) cut = i + mark.length;
    }
    if (cut <= 0) cut = rest.lastIndexOf(' ', max) + 1;
    if (cut <= 0) cut = max;
    out.add(rest.substring(0, cut).trim());
    rest = rest.substring(cut).trim();
  }
  if (rest.isNotEmpty) out.add(rest);
  return out;
}
