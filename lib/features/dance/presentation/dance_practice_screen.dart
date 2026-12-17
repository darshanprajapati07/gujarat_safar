import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/dance_info.dart';
import '../../audio/application/audio_controller.dart';
import '../../culture/application/culture_providers.dart';
import '../../music/application/music_player.dart';
import '../application/dance_progress.dart';
import '../data/device_taal_engine.dart';
import '../domain/taal.dart';
import 'dance_art.dart';
import 'dance_presentation.dart';
import 'dance_widgets.dart';

final taalEngineProvider = Provider.autoDispose<TaalEngine>((ref) {
  final TaalEngine e = DeviceTaalEngine();
  ref.onDispose(e.dispose);
  return e;
});

/// Builds the sound away from the screen's thread. Tests run it in place.
final taalRendererProvider =
    Provider<Future<TaalAudio> Function(TaalPattern, List<int>, TaalSound)>(
      (ref) =>
          (TaalPattern p, List<int> rounds, TaalSound s) =>
              compute(_render, (p, rounds, s)),
    );

TaalAudio _render((TaalPattern, List<int>, TaalSound) a) =>
    renderTaal(a.$1, rounds: a.$2, sound: a.$3);

/// Practise stepping and clapping to a taal: lamps around a garbo light up
/// beat by beat, counter-clockwise like the garba circle.
class DancePracticeScreen extends ConsumerStatefulWidget {
  const DancePracticeScreen({super.key, this.danceId});

  /// Starts with this dance's own taal.
  final String? danceId;

  @override
  ConsumerState<DancePracticeScreen> createState() =>
      _DancePracticeScreenState();
}

class _DancePracticeScreenState extends ConsumerState<DancePracticeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_tick);
  late TaalEngine _engine;

  TaalPattern _pattern = TaalPattern.opening(2);
  TaalSound _sound = TaalSound.clap;
  int _tempo = 90;
  bool _rising = false;
  bool _muted = false;
  bool _buzz = false;

  bool _touched = false;
  bool _playing = false;
  TaalAudio? _audio;
  int _index = -1;

  /// Bumped on every start and stop, so a slow start that was overtaken
  /// does nothing.
  int _run = 0;
  final Stopwatch _practised = Stopwatch();

  int? get _beat =>
      _playing && _index >= 0 ? _index % _pattern.beats + 1 : null;

  @override
  void initState() {
    super.initState();
    // Listening keeps the engine alive as long as this page.
    _engine = ref.listenManual(taalEngineProvider, (_, _) {}).read();
    WidgetsBinding.instance.addObserver(this);
    final CultureItem? known = widget.danceId == null
        ? null
        : ref.read(cultureItemProvider(widget.danceId!)).value;
    _useDance(known?.dance);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _run++;
    _ticker.dispose();
    _practised.stop();
    super.dispose();
  }

  void _useDance(DanceInfo? d) {
    final TaalPattern? p = TaalPattern.ofDance(d);
    if (p == null) return;
    _pattern = p;
    _sound = soundForHands(d!.hands);
    _tempo = (d.tempo ?? _tempo).clamp(minTempo, maxTempo);
  }

  void _tick(Duration _) {
    final TaalAudio? a = _audio;
    if (a == null) return;
    final int i = a.indexAt(_engine.position);
    if (i == _index) return;
    setState(() => _index = i);
    if (_buzz && _pattern.claps.contains(i % a.beats + 1)) {
      HapticFeedback.mediumImpact();
    }
    if (_practised.elapsed >= const Duration(minutes: 1)) {
      unawaited(_keepTime());
      _practised.start();
    }
  }

  Future<void> _start() async {
    final int run = ++_run;
    // One sound at a time.
    final MusicPlayer music = ref.read(musicPlayerProvider.notifier);
    if (ref.read(musicPlayerProvider).playing) unawaited(music.pause());
    if (ref.read(audioProvider).isActive) {
      unawaited(ref.read(audioProvider.notifier).close());
    }
    final TaalAudio audio = await ref.read(taalRendererProvider)(
      _pattern,
      taalRounds(_pattern.beats, _tempo, rising: _rising),
      _sound,
    );
    if (!mounted || run != _run) return;
    await _engine.play(audio, muted: _muted, onStopped: _stop);
    if (!mounted || run != _run) return;
    _practised.start();
    setState(() {
      _audio = audio;
      _index = 0;
      _playing = true;
    });
    if (!_ticker.isActive) unawaited(_ticker.start());
  }

  Future<void> _stop() async {
    _run++;
    if (!mounted) return;
    if (_ticker.isActive) _ticker.stop();
    setState(() {
      _playing = false;
      _index = -1;
    });
    unawaited(_keepTime());
    await _engine.stop();
  }

  /// Adds what was just practised to today, and says so if it lit a lamp.
  Future<void> _keepTime() async {
    _practised.stop();
    final Duration time = _practised.elapsed;
    _practised.reset();
    final bool lit = await ref
        .read(danceProgressProvider.notifier)
        .practised(time);
    if (!lit || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).danceLampLit)),
      );
  }

  /// Applies a change; if the taal is sounding, it starts again with it.
  void _change(VoidCallback change) {
    _touched = true;
    setState(change);
    if (_playing) {
      _index = 0;
      _start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    CultureItem? dance;
    if (widget.danceId case final String id) {
      dance = ref.watch(cultureItemProvider(id)).value;
      ref.listen(cultureItemProvider(id), (_, AsyncValue<CultureItem?> now) {
        final DanceInfo? d = now.value?.dance;
        if (d != null && !_touched && !_playing) {
          setState(() => _useDance(d));
        }
      });
    }
    final TaalPattern? own = TaalPattern.ofDance(dance?.dance);
    final List<(String, TaalPattern)> ready = <(String, TaalPattern)>[
      if (own != null)
        (dance!.title.resolve(Localizations.localeOf(context)), own),
      (l10n.practiceTwoClaps, TaalPattern.opening(2)),
      (l10n.practiceThreeClaps, TaalPattern.opening(3)),
    ];

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Semantics(
        header: true,
        child: Text(text, style: AppTextStyles.title),
      ),
    );

    return GSTextileBackground(
      showPattern: true,
      child: PopScope(
        onPopInvokedWithResult: (bool popped, _) {
          if (popped && _playing) _stop();
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(l10n.practiceTitle),
            actions: <Widget>[
              IconButton(
                tooltip: _muted ? l10n.practiceSoundOn : l10n.practiceSoundOff,
                icon: Icon(
                  _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                ),
                onPressed: () {
                  setState(() => _muted = !_muted);
                  _engine.setMuted(_muted);
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              0,
              AppSpacing.screenHorizontal,
              AppSpacing.xxl,
            ),
            children: <Widget>[
              Text(
                l10n.practiceIntro,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: TaalRing(
                    pattern: _pattern,
                    beat: _beat,
                    onTapBeat: (int b) =>
                        _change(() => _pattern = _pattern.toggle(b)),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _playing
                        ? AppColors.deepBrown
                        : AppColors.maroon,
                    minimumSize: const Size(190, 52),
                  ),
                  onPressed: _playing ? _stop : _start,
                  icon: Icon(
                    _playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    _playing ? l10n.practiceStop : l10n.practiceStart,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.practiceTempo(_tempo),
                textAlign: TextAlign.center,
                style: AppTextStyles.title,
              ),
              Row(
                children: <Widget>[
                  Text(l10n.dancePaceSlow, style: AppTextStyles.caption),
                  Expanded(
                    child: Slider(
                      value: _tempo.toDouble(),
                      min: minTempo.toDouble(),
                      max: maxTempo.toDouble(),
                      divisions: (maxTempo - minTempo) ~/ 5,
                      semanticFormatterCallback: (double v) =>
                          l10n.practiceTempo(v.round()),
                      onChanged: (double v) =>
                          setState(() => _tempo = v.round()),
                      onChangeEnd: (double v) =>
                          _change(() => _tempo = v.round()),
                    ),
                  ),
                  Text(l10n.dancePaceFast, style: AppTextStyles.caption),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.practiceRising, style: AppTextStyles.body),
                subtitle: Text(
                  l10n.practiceRisingBody,
                  style: AppTextStyles.caption,
                ),
                value: _rising,
                onChanged: (bool v) => _change(() => _rising = v),
              ),
              title(l10n.practicePattern),
              Wrap(
                spacing: AppSpacing.xs,
                children: <Widget>[
                  for (final (String name, TaalPattern p) in ready)
                    ChoiceChip(
                      label: Text(name),
                      selected: p.sameAs(_pattern),
                      onSelected: (_) => _change(() => _pattern = p),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: <Widget>[
                  IconButton.outlined(
                    tooltip: l10n.practiceBeatsLess,
                    icon: const Icon(Icons.remove_rounded),
                    onPressed: _pattern.beats <= DanceInfo.minBeats
                        ? null
                        : () => _change(
                            () => _pattern = _pattern.withBeats(
                              _pattern.beats - 1,
                            ),
                          ),
                  ),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Text(
                        l10n.practiceBeats(_pattern.beats),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: l10n.practiceBeatsMore,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: _pattern.beats >= DanceInfo.maxBeats
                        ? null
                        : () => _change(
                            () => _pattern = _pattern.withBeats(
                              _pattern.beats + 1,
                            ),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.practiceMoveClaps,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
              title(l10n.practiceSound),
              Wrap(
                spacing: AppSpacing.xs,
                children: <Widget>[
                  for (final TaalSound s in TaalSound.values)
                    ChoiceChip(
                      label: Text(s.label(l10n)),
                      selected: _sound == s,
                      onSelected: (_) => _change(() => _sound = s),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.practiceBuzz, style: AppTextStyles.body),
                value: _buzz,
                onChanged: (bool v) => setState(() => _buzz = v),
              ),
              const SizedBox(height: AppSpacing.md),
              const PracticeCard(showButton: false),
            ],
          ),
        ),
      ),
    );
  }
}

/// The beats as lamps around a garbo. [beat] is the one sounding now.
class TaalRing extends StatelessWidget {
  const TaalRing({
    super.key,
    required this.pattern,
    required this.beat,
    required this.onTapBeat,
  });

  final TaalPattern pattern;
  final int? beat;
  final ValueChanged<int> onTapBeat;

  /// Where beat [b] of [n] sits: the first at the top, then
  /// counter-clockwise.
  static Offset spot(int b, int n, Offset centre, double radius) {
    final double a = -math.pi / 2 - 2 * math.pi * (b - 1) / n;
    return centre + Offset(math.cos(a), math.sin(a)) * radius;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final double side = c.maxWidth;
          final Offset centre = Offset(side / 2, side / 2);
          final double radius = side * 0.395;
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _RingPainter(pattern: pattern, beat: beat),
                  ),
                ),
              ),
              for (int b = 1; b <= pattern.beats; b++)
                Positioned.fromRect(
                  rect: Rect.fromCircle(
                    center: spot(b, pattern.beats, centre, radius),
                    radius: 24,
                  ),
                  child: Semantics(
                    button: true,
                    toggled: pattern.claps.contains(b),
                    label: pattern.claps.contains(b)
                        ? l10n.practiceBeatClap(b)
                        : l10n.practiceBeatPlain(b),
                    child: InkResponse(
                      key: ValueKey<String>('beat-$b'),
                      radius: 24,
                      onTap: () => onTapBeat(b),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.pattern, required this.beat});

  final TaalPattern pattern;
  final int? beat;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double s = size.width;
    final bool clapNow = beat != null && pattern.claps.contains(beat);

    // The chowk at night, seen from above.
    canvas.drawCircle(
      c,
      s * 0.495,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0xFF7A3F35),
            Color(0xFF42234A),
            Color(0xFF1B2347),
          ],
          stops: <double>[0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: c, radius: s * 0.495)),
    );
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = MotifColors.haldi.withValues(alpha: 0.35);
    canvas
      ..drawCircle(c, s * 0.395, line)
      ..drawCircle(c, s * 0.275, line);
    // Rangoli dots inside the circle of steps.
    for (int i = 0; i < 24; i++) {
      final double a = 2 * math.pi * i / 24;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * s * 0.3,
        i.isEven ? 2.2 : 1.3,
        Paint()..color = MotifColors.lippanWhite.withValues(alpha: 0.55),
      );
    }

    final double pot = s * (clapNow ? 0.122 : 0.115);
    paintGarbo(
      canvas,
      c + Offset(0, pot * 0.95),
      pot,
      glow: beat == null ? 0.55 : (clapNow ? 1 : 0.75),
    );

    for (int b = 1; b <= pattern.beats; b++) {
      final Offset p = TaalRing.spot(b, pattern.beats, c, s * 0.395);
      final bool now = b == beat;
      final bool clap = pattern.claps.contains(b);
      final double r = math.min(s * 0.052, s * 1.05 / pattern.beats / 2.4);
      if (now) {
        canvas.drawCircle(
          p,
          r * 2.6,
          Paint()
            ..shader = RadialGradient(
              colors: <Color>[
                MotifColors.haldi.withValues(alpha: 0.85),
                MotifColors.haldi.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: p, radius: r * 2.6)),
        );
      }
      if (clap) {
        // A mirror behind the lamp marks a clap.
        AbhlaPainter.paintMirror(
          canvas,
          p,
          r * (now ? 1.15 : 1),
          ring: MotifColors.marigold,
        );
      }
      paintDiya(
        canvas,
        p + Offset(0, r * (clap ? 0.62 : 0.5)),
        r * (clap ? 0.62 : 0.72) * (now ? 1.2 : 1),
        lit: now || (beat == null && clap),
      );
      final TextPainter number = TextPainter(
        text: TextSpan(
          text: '$b',
          style: AppTextStyles.caption.copyWith(
            color: now
                ? AppColors.warmWhite
                : AppColors.lightGold.withValues(alpha: 0.8),
            fontWeight: now ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final Offset at = TaalRing.spot(b, pattern.beats, c, s * 0.232);
      number.paint(canvas, at - number.size.center(Offset.zero));
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.beat != beat || !old.pattern.sameAs(pattern);
}
