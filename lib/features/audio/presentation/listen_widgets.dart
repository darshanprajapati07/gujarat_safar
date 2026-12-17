import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../application/audio_controller.dart';
import '../domain/audio_track.dart';

String _clock(Duration d) {
  final int m = d.inMinutes;
  final int s = d.inSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

String _speedText(double s) =>
    s == s.roundToDouble() ? s.toStringAsFixed(0) : s.toString();

/// "Listen" on a page: play the narration (or the text read aloud), see
/// progress, change speed. Controls the same player as the mini player.
class ListenCard extends ConsumerWidget {
  const ListenCard({super.key, required this.track});

  final AudioTrack track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AudioState audio = ref.watch(audioProvider);
    final AudioController player = ref.read(audioProvider.notifier);
    final bool mine = audio.isFor(track.key);
    final AudioPhase phase = mine ? audio.phase : AudioPhase.idle;
    final bool playing = phase == AudioPhase.playing;
    final bool loading = phase == AudioPhase.loading;
    final bool started =
        mine && (phase == AudioPhase.playing || phase == AudioPhase.paused);

    final String source = track.isReadAloud
        ? l10n.listenReadAloud
        : (track.narrator != null && track.narrator!.trim().isNotEmpty
              ? l10n.listenNarratedBy(track.narrator!)
              : l10n.listenNarration);

    String? problem;
    if (mine && phase == AudioPhase.error) {
      problem = audio.problem == AudioProblem.noVoice
          ? l10n.listenNoVoice
          : (track.isReadAloud ? l10n.listenVoiceFailed : l10n.listenFailed);
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox.square(
                dimension: 56,
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : IconButton.filled(
                        tooltip: playing
                            ? l10n.listenPause
                            : (phase == AudioPhase.ended
                                  ? l10n.listenAgain
                                  : l10n.listenPlay),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.maroon,
                          foregroundColor: AppColors.cream,
                        ),
                        iconSize: 30,
                        icon: Icon(
                          playing
                              ? Icons.pause_rounded
                              : (phase == AudioPhase.ended
                                    ? Icons.replay_rounded
                                    : Icons.play_arrow_rounded),
                        ),
                        onPressed: () => player.toggle(track),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.headphones_rounded,
                            size: 18,
                            color: AppColors.maroon,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Flexible(
                            child: Text(
                              l10n.listenTitle,
                              style: AppTextStyles.title.copyWith(
                                color: AppColors.maroon,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      loading ? l10n.listenLoading : source,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              if (started)
                TextButton(
                  onPressed: player.nextSpeed,
                  child: Text(l10n.listenSpeed(_speedText(audio.speed))),
                ),
            ],
          ),
          if (started) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _Progress(audio: audio),
          ],
          if (problem != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              problem,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            ),
          ] else if (track.isReadAloud) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.listenReadAloudNote,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A seek bar for narrations; a plain progress line for read aloud.
class _Progress extends ConsumerWidget {
  const _Progress({required this.audio});

  final AudioState audio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Duration? total = audio.duration;
    if (audio.track!.isReadAloud || total == null || total == Duration.zero) {
      return LinearProgressIndicator(
        value: audio.progress,
        minHeight: 4,
        borderRadius: BorderRadius.circular(2),
        color: AppColors.maroon,
        backgroundColor: AppColors.lightMaroon,
      );
    }
    final double max = total.inMilliseconds.toDouble();
    return Column(
      children: <Widget>[
        Slider(
          value: audio.position.inMilliseconds.toDouble().clamp(0, max),
          max: max,
          onChanged: (double v) => ref
              .read(audioProvider.notifier)
              .seek(Duration(milliseconds: v.round())),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(_clock(audio.position), style: AppTextStyles.caption),
              Text(_clock(total), style: AppTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }
}

/// Above the tab bar while something is playing or paused: the title,
/// play/pause and stop. Tapping it opens the page.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AudioState audio = ref.watch(audioProvider);
    final AudioTrack? track = audio.track;
    if (track == null || !audio.isActive) return const SizedBox.shrink();
    final AudioController player = ref.read(audioProvider.notifier);
    final bool playing = audio.phase == AudioPhase.playing;

    return Material(
      color: AppColors.warmWhite,
      child: InkWell(
        onTap: () => context.push(track.route),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            LinearProgressIndicator(
              value: audio.phase == AudioPhase.loading ? null : audio.progress,
              minHeight: 2,
              color: AppColors.maroon,
              backgroundColor: AppColors.border,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xxs,
                AppSpacing.xxs,
                AppSpacing.xxs,
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.headphones_rounded,
                    color: AppColors.maroon,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Semantics(
                      hint: l10n.listenOpen,
                      child: Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: playing ? l10n.listenPause : l10n.listenPlay,
                    icon: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    ),
                    color: AppColors.maroon,
                    onPressed: () => playing ? player.pause() : player.resume(),
                  ),
                  IconButton(
                    tooltip: l10n.listenClose,
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.mutedBrown,
                    onPressed: player.close,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
