import 'dart:async';
import 'dart:math';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/featured_item.dart';
import '../../audio/application/audio_controller.dart';
import '../../audio/domain/audio_track.dart';
import '../../profile/application/locale_controller.dart';
import '../data/device_music_engine.dart';
import '../domain/music.dart';
import '../domain/music_engine.dart';
import 'music_downloads.dart';
import 'music_library.dart';

/// The engine that really plays sound; tests replace it.
final musicEngineProvider = Provider<MusicEngine>((ref) => DeviceMusicEngine());

final musicPlayerProvider = NotifierProvider<MusicPlayer, MusicState>(
  MusicPlayer.new,
);

/// How far the song has got. Apart from [musicPlayerProvider] because it
/// changes several times a second.
final musicPositionProvider = NotifierProvider<MusicPosition, Duration>(
  MusicPosition.new,
);

class MusicPosition extends Notifier<Duration> {
  @override
  Duration build() => Duration.zero;

  void _set(Duration d) => state = d;
}

enum MusicRepeat { off, all, one }

/// One place in the queue. The same song can be queued twice, so places
/// are told apart by [key].
class QueueEntry {
  const QueueEntry(this.key, this.track);

  final int key;
  final Track track;
}

class MusicState {
  const MusicState({
    this.queue = const <QueueEntry>[],
    this.index = 0,
    this.playing = false,
    this.loading = false,
    this.failed = false,
    this.duration,
    this.shuffle = false,
    this.repeat = MusicRepeat.off,
    this.speed = 1,
    this.sleepAt,
    this.sleepAfterSong = false,
    this.source,
  });

  final List<QueueEntry> queue;
  final int index;
  final bool playing;
  final bool loading;
  final bool failed;
  final Duration? duration;
  final bool shuffle;
  final MusicRepeat repeat;
  final double speed;
  final DateTime? sleepAt;
  final bool sleepAfterSong;

  /// Where the queue came from, for "Playing from ...".
  final String? source;

  Track? get track => index < queue.length ? queue[index].track : null;
  bool get hasNext =>
      index + 1 < queue.length ||
      (repeat == MusicRepeat.all && queue.isNotEmpty);
  bool get sleepOn => sleepAt != null || sleepAfterSong;

  MusicState copyWith({
    List<QueueEntry>? queue,
    int? index,
    bool? playing,
    bool? loading,
    bool? failed,
    Duration? Function()? duration,
    bool? shuffle,
    MusicRepeat? repeat,
    double? speed,
    DateTime? Function()? sleepAt,
    bool? sleepAfterSong,
  }) => MusicState(
    queue: queue ?? this.queue,
    index: index ?? this.index,
    playing: playing ?? this.playing,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    duration: duration == null ? this.duration : duration(),
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    speed: speed ?? this.speed,
    sleepAt: sleepAt == null ? this.sleepAt : sleepAt(),
    sleepAfterSong: sleepAfterSong ?? this.sleepAfterSong,
    source: source,
  );
}

/// The music queue: what plays now, what comes next, and how.
class MusicPlayer extends Notifier<MusicState> implements MusicRemote {
  static const List<double> speeds = <double>[0.75, 1, 1.25, 1.5];

  /// A song counts as played after this long, so skipping through songs
  /// doesn't fill "recently played".
  static const Duration countsAsPlayed = Duration(seconds: 15);

  /// Pressing "previous" later than this starts the song again.
  static const Duration restartAfter = Duration(seconds: 3);

  late MusicEngine _engine;
  Timer? _sleep;
  int _nextKey = 0;
  bool _counted = false;

  /// Order before shuffling, by key; null while shuffle is off.
  List<int>? _order;

  /// For tests.
  Random random = Random();

  @override
  MusicState build() {
    _engine = ref.watch(musicEngineProvider)
      ..connect(onEvent: _onEvent, remote: this);
    ref.onDispose(() {
      _sleep?.cancel();
      _engine.stop();
    });
    // Narration and read-aloud take turns with music.
    ref.listen<AudioState>(audioProvider, (AudioState? was, AudioState now) {
      final bool speaking =
          now.phase == AudioPhase.loading || now.phase == AudioPhase.playing;
      if (speaking && state.playing) pause();
    });
    return const MusicState();
  }

  Duration get _position => ref.read(musicPositionProvider);
  set _position(Duration d) => ref.read(musicPositionProvider.notifier)._set(d);

  /// Plays [tracks] in order from [start].
  Future<void> playAll(List<Track> tracks, {int start = 0, String? source}) =>
      _playQueue(_entries(tracks), start, source: source);

  /// Plays [tracks] mixed, from a random one.
  Future<void> playShuffled(List<Track> tracks, {String? source}) {
    final List<QueueEntry> queue = _entries(tracks);
    final List<int> order = <int>[for (final QueueEntry e in queue) e.key];
    return _playQueue(
      queue..shuffle(random),
      0,
      source: source,
      order: order,
    );
  }

  List<QueueEntry> _entries(List<Track> tracks) => <QueueEntry>[
    for (final Track t in tracks) QueueEntry(_nextKey++, t),
  ];

  Future<void> _playQueue(
    List<QueueEntry> queue,
    int start, {
    String? source,
    List<int>? order,
  }) async {
    if (queue.isEmpty) return;
    _order = order;
    state = MusicState(
      queue: queue,
      index: start.clamp(0, queue.length - 1),
      shuffle: order != null,
      repeat: state.repeat,
      speed: state.speed,
      sleepAt: state.sleepAt,
      sleepAfterSong: state.sleepAfterSong,
      source: source,
    );
    await _start();
  }

  /// The play button on a song: pauses or resumes it if it is the current
  /// one, otherwise plays [from] starting there.
  Future<void> toggleTrack(Track t, List<Track> from, {String? source}) async {
    if (state.track?.id == t.id && !state.failed) return toggle();
    final int i = from.indexWhere((Track o) => o.id == t.id);
    await playAll(
      i < 0 ? <Track>[t] : from,
      start: i < 0 ? 0 : i,
      source: source,
    );
  }

  Future<void> _start() async {
    final Track? t = state.track;
    if (t == null) return;
    _counted = false;
    _position = Duration.zero;
    state = state.copyWith(
      playing: true,
      loading: true,
      failed: false,
      duration: () => t.duration,
    );
    final int key = state.queue[state.index].key;
    bool replaced() =>
        state.track == null || state.queue[state.index].key != key;

    if (ref.read(audioProvider).isActive) {
      await ref.read(audioProvider.notifier).close();
    }
    final String? local = await ref
        .read(musicDownloadsProvider.notifier)
        .pathOf(t);
    if (replaced()) return;
    final Locale locale = ref.read(localeProvider);
    await _engine.start(
      t,
      title: t.title.resolve(locale),
      artist: t.singers.isEmpty
          ? null
          : t.singers
                .map((FeaturedItem s) => s.title.resolve(locale))
                .join(', '),
      localPath: local,
      speed: state.speed,
    );
    // Paused while it was loading.
    if (!replaced() && !state.playing) await _engine.pause();
  }

  void _onEvent(MusicEngineEvent e) {
    final Track? t = state.track;
    if (t == null) return;
    if (e.failed) {
      state = state.copyWith(playing: false, loading: false, failed: true);
      return;
    }
    if (e.ended) {
      _count(t);
      unawaited(_songEnded());
      return;
    }
    if (e.position case final Duration p) {
      _position = p;
      if (p >= countsAsPlayed) _count(t);
    }
    if (e.duration != null || e.playing != null || e.loading != null) {
      state = state.copyWith(
        duration: e.duration == null ? null : () => e.duration,
        playing: e.playing,
        loading: e.loading,
      );
    }
  }

  void _count(Track t) {
    if (_counted) return;
    _counted = true;
    ref.read(musicLibraryProvider.notifier).played(t.id);
  }

  Future<void> _songEnded() async {
    if (state.sleepAfterSong) {
      _clearSleep();
    } else if (state.repeat == MusicRepeat.one) {
      return _start();
    } else if (state.hasNext) {
      return next();
    }
    // Nothing follows: stay on this song, ready to play again.
    _position = Duration.zero;
    await pause();
    await _engine.seek(Duration.zero);
  }

  Future<void> toggle() => state.playing ? pause() : play();

  @override
  Future<void> play() async {
    if (state.track == null) return;
    if (state.failed) return _start();
    if (ref.read(audioProvider).isActive) {
      await ref.read(audioProvider.notifier).close();
    }
    state = state.copyWith(playing: true);
    await _engine.play();
  }

  @override
  Future<void> pause() async {
    state = state.copyWith(playing: false);
    await _engine.pause();
  }

  @override
  Future<void> next() async {
    if (!state.hasNext) return;
    state = state.copyWith(index: (state.index + 1) % state.queue.length);
    await _start();
  }

  @override
  Future<void> previous() async {
    if (_position > restartAfter || state.index == 0) {
      return seek(Duration.zero);
    }
    state = state.copyWith(index: state.index - 1);
    await _start();
  }

  Future<void> jumpTo(int index) async {
    if (index < 0 || index >= state.queue.length) return;
    state = state.copyWith(index: index);
    await _start();
  }

  @override
  Future<void> seek(Duration to) async {
    _position = to;
    await _engine.seek(to);
  }

  Future<void> setSpeed(double speed) async {
    state = state.copyWith(speed: speed);
    await _engine.setSpeed(speed);
  }

  void nextRepeat() => state = state.copyWith(
    repeat: MusicRepeat
        .values[(state.repeat.index + 1) % MusicRepeat.values.length],
  );

  /// Mixes what comes next; turning it off returns to the original order.
  void toggleShuffle() {
    if (state.queue.isEmpty) return;
    final QueueEntry now = state.queue[state.index];
    if (!state.shuffle) {
      _order = <int>[for (final QueueEntry e in state.queue) e.key];
      final List<QueueEntry> rest = <QueueEntry>[
        for (final QueueEntry e in state.queue)
          if (e.key != now.key) e,
      ]..shuffle(random);
      state = state.copyWith(
        queue: <QueueEntry>[now, ...rest],
        index: 0,
        shuffle: true,
      );
      return;
    }
    final Map<int, int> place = <int, int>{
      for (final (int i, int k) in (_order ?? const <int>[]).indexed) k: i,
    };
    _order = null;
    // Songs added since the shuffle have no old place: they go last.
    int at(QueueEntry e) => place[e.key] ?? place.length + e.key;
    final List<QueueEntry> queue = List<QueueEntry>.of(state.queue)
      ..sort((QueueEntry a, QueueEntry b) => at(a).compareTo(at(b)));
    state = state.copyWith(
      queue: queue,
      index: queue.indexWhere((QueueEntry e) => e.key == now.key),
      shuffle: false,
    );
  }

  /// Plays right after the current song.
  Future<void> playNext(Track t) => _insert(t, state.index + 1);

  Future<void> addToQueue(Track t) => _insert(t, state.queue.length);

  Future<void> _insert(Track t, int at) async {
    if (state.queue.isEmpty) return playAll(<Track>[t]);
    final List<QueueEntry> queue = List<QueueEntry>.of(state.queue)
      ..insert(at, QueueEntry(_nextKey++, t));
    state = state.copyWith(queue: queue);
  }

  /// Takes a waiting song out; the current one can't be removed.
  void removeAt(int index) {
    if (index == state.index || index < 0 || index >= state.queue.length) {
      return;
    }
    state = state.copyWith(
      queue: List<QueueEntry>.of(state.queue)..removeAt(index),
      index: index < state.index ? state.index - 1 : state.index,
    );
  }

  /// [to] is the position after the moved song has been taken out.
  void move(int from, int to) {
    final List<QueueEntry> queue = List<QueueEntry>.of(state.queue);
    if (from < 0 || from >= queue.length) return;
    final int now = queue[state.index].key;
    final QueueEntry e = queue.removeAt(from);
    queue.insert(to.clamp(0, queue.length), e);
    state = state.copyWith(
      queue: queue,
      index: queue.indexWhere((QueueEntry q) => q.key == now),
    );
  }

  void sleepIn(Duration after) {
    _clearSleep();
    _sleep = Timer(after, () {
      _clearSleep();
      pause();
    });
    state = state.copyWith(sleepAt: () => DateTime.now().add(after));
  }

  void sleepAfterSong() {
    _clearSleep();
    state = state.copyWith(sleepAfterSong: true);
  }

  void cancelSleep() => _clearSleep();

  void _clearSleep() {
    _sleep?.cancel();
    _sleep = null;
    state = state.copyWith(sleepAt: () => null, sleepAfterSong: false);
  }

  @override
  Future<void> close() async {
    _sleep?.cancel();
    _sleep = null;
    _order = null;
    state = MusicState(repeat: state.repeat, speed: state.speed);
    _position = Duration.zero;
    await _engine.stop();
  }
}
