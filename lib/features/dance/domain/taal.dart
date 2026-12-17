import 'dart:math' as math;
import 'dart:typed_data';

import '../../../models/dance_info.dart';

/// What marks the clapped beats while practising.
enum TaalSound { clap, sticks, cymbals }

TaalSound soundForHands(DanceHands? hands) => switch (hands) {
  DanceHands.sticks ||
  DanceHands.poles ||
  DanceHands.swords => TaalSound.sticks,
  DanceHands.cymbals => TaalSound.cymbals,
  _ => TaalSound.clap,
};

/// One round of beats, and which of them are clapped (counted from 1).
///
/// The app never claims that one placement of claps is the right one: they
/// differ by place and teacher, so the user can move them.
class TaalPattern {
  const TaalPattern({required this.beats, required this.claps});

  /// [n] claps in a row at the start of eight beats: somewhere to begin.
  TaalPattern.opening(int n)
    : beats = 8,
      claps = <int>{for (int i = 1; i <= n; i++) i};

  static TaalPattern? ofDance(DanceInfo? d) => d?.beats == null
      ? null
      : TaalPattern(beats: d!.beats!, claps: d.clapBeats.toSet());

  final int beats;
  final Set<int> claps;

  TaalPattern toggle(int beat) => TaalPattern(
    beats: beats,
    claps: claps.contains(beat)
        ? (Set<int>.of(claps)..remove(beat))
        : <int>{...claps, beat},
  );

  TaalPattern withBeats(int n) {
    final int b = n.clamp(DanceInfo.minBeats, DanceInfo.maxBeats);
    return TaalPattern(
      beats: b,
      claps: <int>{
        for (final int c in claps)
          if (c <= b) c,
      },
    );
  }

  bool sameAs(TaalPattern o) =>
      beats == o.beats &&
      claps.length == o.claps.length &&
      claps.containsAll(o.claps);
}

const int minTempo = 40;
const int maxTempo = 200;

/// The tempo of each round. Steady practice repeats a few rounds; "rising"
/// starts at [bpm] and gets faster round by round, as garba does, up to
/// 1.7 times, then begins again.
List<int> taalRounds(int beats, int bpm, {bool rising = false}) {
  if (!rising) {
    // At least eight seconds, so the sound loops rarely.
    final double round = beats * 60 / bpm;
    return List<int>.filled(math.max(1, (8 / round).ceil()), bpm);
  }
  const int rounds = 24;
  final double top = math.min(bpm * 1.7, maxTempo.toDouble());
  return <int>[
    for (int i = 0; i < rounds; i++)
      (bpm + (math.max(top, bpm.toDouble()) - bpm) * i / (rounds - 1)).round(),
  ];
}

/// A finished sound file and the moment each beat starts in it.
class TaalAudio {
  const TaalAudio({
    required this.wav,
    required this.starts,
    required this.beats,
    required this.length,
  });

  final Uint8List wav;

  /// Every beat of every round, in order.
  final List<Duration> starts;
  final int beats;
  final Duration length;

  /// The index into [starts] of the beat sounding at [position].
  int indexAt(Duration position) {
    int lo = 0;
    int hi = starts.length - 1;
    while (lo < hi) {
      final int mid = (lo + hi + 1) ~/ 2;
      if (starts[mid] <= position) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// 1 to [beats].
  int beatAt(Duration position) => indexAt(position) % beats + 1;
}

const int _rate = 22050;

/// Builds the sound: a drum on the beats and a clap (or sticks, or small
/// cymbals) on the clapped ones. Made here from waves, so it needs no
/// recording and no internet. Runs well in a background isolate.
TaalAudio renderTaal(
  TaalPattern pattern, {
  required List<int> rounds,
  required TaalSound sound,
}) {
  final List<double> seconds = <double>[];
  double at = 0;
  for (final int bpm in rounds) {
    for (int b = 0; b < pattern.beats; b++) {
      seconds.add(at);
      at += 60 / bpm;
    }
  }
  final int total = (at * _rate).round();
  final Float64List mix = Float64List(total);

  final Float64List deep = _drum(low: 72, sweep: 70, decay: 9, level: 0.85);
  final Float64List light = _drum(low: 205, sweep: 60, decay: 26, level: 0.34);
  final Float64List mark = switch (sound) {
    TaalSound.clap => _clap(),
    TaalSound.sticks => _ring(
      const <double>[1180, 1930, 2970],
      decay: 62,
      level: 0.6,
    ),
    TaalSound.cymbals => _ring(
      const <double>[3150, 4420, 5610, 7350],
      decay: 13,
      level: 0.42,
    ),
  };

  void add(Float64List s, int from) {
    for (int i = 0; i < s.length; i++) {
      // The tail of the last beat carries on at the start, so it loops
      // without a break.
      mix[(from + i) % total] += s[i];
    }
  }

  for (int i = 0; i < seconds.length; i++) {
    final int from = (seconds[i] * _rate).round();
    final int beat = i % pattern.beats + 1;
    add(beat == 1 ? deep : light, from);
    if (pattern.claps.contains(beat)) add(mark, from);
  }

  // Where drum and clap add up past the limit, the whole loop gets quieter;
  // cutting the peaks off would crackle.
  double peak = 0;
  for (final double v in mix) {
    peak = math.max(peak, v.abs());
  }
  if (peak > 0.95) {
    for (int i = 0; i < total; i++) {
      mix[i] *= 0.95 / peak;
    }
  }

  return TaalAudio(
    wav: _wav(mix),
    starts: <Duration>[
      for (final double s in seconds) Duration(microseconds: (s * 1e6).round()),
    ],
    beats: pattern.beats,
    length: Duration(microseconds: (total / _rate * 1e6).round()),
  );
}

/// A skin drum: a low tone that drops in pitch as it dies away.
Float64List _drum({
  required double low,
  required double sweep,
  required double decay,
  required double level,
}) {
  final int n = (_rate * math.min(0.5, 5 / decay)).round();
  final Float64List out = Float64List(n);
  double phase = 0;
  for (int i = 0; i < n; i++) {
    final double t = i / _rate;
    phase += 2 * math.pi * (low + sweep * math.exp(-t * 32)) / _rate;
    final double attack = math.min(1, t * 900);
    out[i] = level * attack * math.exp(-t * decay) * math.sin(phase);
  }
  return out;
}

/// Several hands that don't quite land together.
Float64List _clap() {
  final math.Random r = math.Random(7);
  final int n = (_rate * 0.16).round();
  final Float64List out = Float64List(n);
  double last = 0;
  double smooth = 0;
  for (int i = 0; i < n; i++) {
    final double t = i / _rate;
    double level = 0;
    for (final double start in const <double>[0, 0.009, 0.019]) {
      if (t >= start) level = math.max(level, math.exp(-(t - start) * 190));
    }
    if (t >= 0.019) level = math.max(level, 0.55 * math.exp(-(t - 0.019) * 38));
    final double noise = r.nextDouble() * 2 - 1;
    // Keeps the middle of the sound: no hiss, no rumble.
    smooth += (noise - smooth) * 0.45;
    final double band = smooth - last;
    last += (smooth - last) * 0.16;
    out[i] = 1.25 * level * band;
  }
  return out;
}

/// Wood or metal: a few tones ringing out together.
Float64List _ring(
  List<double> tones, {
  required double decay,
  required double level,
}) {
  final int n = (_rate * math.min(0.45, 6 / decay)).round();
  final Float64List out = Float64List(n);
  for (int i = 0; i < n; i++) {
    final double t = i / _rate;
    double v = 0;
    for (int k = 0; k < tones.length; k++) {
      v +=
          math.sin(2 * math.pi * tones[k] * t) *
          math.exp(-t * decay * (1 + k * 0.35)) /
          (k + 1);
    }
    out[i] = level * math.min(1, t * 2500) * v / 1.6;
  }
  return out;
}

Uint8List _wav(Float64List mix) {
  final ByteData d = ByteData(44 + mix.length * 2);
  void ascii(int at, String s) {
    for (int i = 0; i < s.length; i++) {
      d.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  d.setUint32(4, 36 + mix.length * 2, Endian.little);
  ascii(8, 'WAVEfmt ');
  d
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  d.setUint32(40, mix.length * 2, Endian.little);
  for (int i = 0; i < mix.length; i++) {
    d.setInt16(
      44 + i * 2,
      (mix[i].clamp(-1.0, 1.0) * 32000).round(),
      Endian.little,
    );
  }
  return d.buffer.asUint8List();
}

/// Plays a [TaalAudio] in a loop; tests replace it.
abstract interface class TaalEngine {
  /// [onStopped] is called if something else stops the sound, such as a
  /// phone call.
  Future<void> play(
    TaalAudio audio, {
    required bool muted,
    required void Function() onStopped,
  });
  Future<void> setMuted(bool muted);

  /// How far into the loop the sound is.
  Duration get position;
  Future<void> stop();
  Future<void> dispose();
}
