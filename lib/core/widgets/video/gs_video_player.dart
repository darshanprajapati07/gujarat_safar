import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/video_source.dart';
import '../../../core/widgets/gs_network_image.dart';

enum _Phase { idle, loading, ready, failed }

/// A video that loads only when the user taps play, so no mobile data is used
/// beforehand. It never autoplays, and pauses when the app leaves the
/// foreground.
class GSVideoPlayer extends StatefulWidget {
  const GSVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.label,
    this.posterUrl,
    this.learning = false,
  });

  final String? videoUrl;

  /// Names the video for screen readers (usually its title).
  final String label;

  final String? posterUrl;

  /// Adds slow speeds and a mirror view, to follow dance steps.
  final bool learning;

  @override
  State<GSVideoPlayer> createState() => _GSVideoPlayerState();
}

class _GSVideoPlayerState extends State<GSVideoPlayer>
    with WidgetsBindingObserver {
  static const double _fallbackRatio = 16 / 9;
  static const int _posterDecodeWidth = 800;

  /// A link that never answers must not spin forever.
  static const Duration _loadTimeout = Duration(seconds: 20);

  VideoPlayerController? _controller;
  _Phase _phase = _Phase.idle;
  bool _mirrored = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _controller?.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final Uri? uri = VideoSource.parse(widget.videoUrl);
    if (uri == null) {
      setState(() => _phase = _Phase.failed);
      return;
    }
    setState(() => _phase = _Phase.loading);
    final VideoPlayerController controller = VideoPlayerController.networkUrl(
      uri,
    );
    _controller = controller;
    try {
      await controller.initialize().timeout(_loadTimeout);
      // If we were disposed meanwhile, dispose() already released it.
      if (!mounted) return;
      setState(() => _phase = _Phase.ready);
      await controller.play();
    } catch (_) {
      if (!mounted) return;
      await controller.dispose();
      _controller = null;
      setState(() => _phase = _Phase.failed);
    }
  }

  void _toggle() {
    final VideoPlayerController? c = _controller;
    if (c == null) return;
    c.value.isPlaying ? c.pause() : c.play();
  }

  Future<void> _openFullscreen() async {
    final VideoPlayerController? c = _controller;
    if (c == null) return;
    await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (BuildContext context) =>
            _FullscreenVideo(controller: c, mirrored: _mirrored),
      ),
    );
    await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  Widget build(BuildContext context) {
    final VideoPlayerController? c = _controller;
    final bool ready = _phase == _Phase.ready && c != null;
    final double ratio = ready && c.value.aspectRatio > 0
        ? c.value.aspectRatio
        : _fallbackRatio;

    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: ClipRRect(
        borderRadius: AppRadius.cardBorder,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AspectRatio(
              aspectRatio: ratio,
              child: ColoredBox(
                color: AppColors.deepBrown,
                child: _stage(context, ready ? c : null),
              ),
            ),
            if (ready) _Controls(controller: c, onFullscreen: _openFullscreen),
            if (ready && widget.learning)
              _LearningBar(
                controller: c,
                mirrored: _mirrored,
                onMirror: (bool v) => setState(() => _mirrored = v),
              ),
          ],
        ),
      ),
    );
  }

  Widget _stage(BuildContext context, VideoPlayerController? ready) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (VideoSource.parse(widget.videoUrl) == null) {
      return _Message(text: l10n.videoNoSource);
    }
    if (ready != null) {
      return Semantics(
        label: widget.label,
        child: GestureDetector(
          onTap: _toggle,
          child: Transform.flip(flipX: _mirrored, child: VideoPlayer(ready)),
        ),
      );
    }
    switch (_phase) {
      case _Phase.loading:
        return Center(
          child: Semantics(
            label: l10n.commonLoading,
            child: const CircularProgressIndicator(color: AppColors.cream),
          ),
        );
      case _Phase.failed:
        return _Message(
          text: l10n.videoLoadFailed,
          action: TextButton(
            onPressed: _load,
            style: TextButton.styleFrom(foregroundColor: AppColors.cream),
            child: Text(l10n.homeRetry),
          ),
        );
      case _Phase.idle:
      case _Phase.ready:
        return _Poster(
          posterUrl: widget.posterUrl,
          decodeWidth: _posterDecodeWidth,
          playLabel: '${l10n.videoPlay}: ${widget.label}',
          onPlay: _load,
        );
    }
  }
}

class _Poster extends StatelessWidget {
  const _Poster({
    required this.posterUrl,
    required this.decodeWidth,
    required this.playLabel,
    required this.onPlay,
  });

  static const double _buttonSize = 64;

  final String? posterUrl;
  final int decodeWidth;
  final String playLabel;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final String? url = posterUrl;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        if (url != null)
          GSNetworkImage(
            url: url,
            decodeWidth: decodeWidth,
            placeholder: const SizedBox.shrink(),
          ),
        Semantics(
          button: true,
          label: playLabel,
          excludeSemantics: true,
          child: InkWell(
            onTap: onPlay,
            child: Center(
              child: Container(
                width: _buttonSize,
                height: _buttonSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.warmWhite.withValues(alpha: 0.92),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: 40,
                  color: AppColors.maroon,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final Widget? button = action;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.cream),
            ),
            if (button != null) button,
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.controller, required this.onFullscreen});

  final VideoPlayerController controller;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: AppColors.warmWhite,
      child: ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (BuildContext context, VideoPlayerValue value, Widget? _) {
          final int total = value.duration.inMilliseconds;
          final double max = total > 0 ? total.toDouble() : 1;
          final double position = value.position.inMilliseconds
              .toDouble()
              .clamp(0, max)
              .toDouble();
          return Row(
            children: <Widget>[
              IconButton(
                tooltip: value.isPlaying ? l10n.videoPause : l10n.videoPlay,
                icon: Icon(
                  value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
                onPressed: () =>
                    value.isPlaying ? controller.pause() : controller.play(),
              ),
              Text(
                formatDuration(value.position),
                style: AppTextStyles.caption,
              ),
              Expanded(
                child: Slider(
                  value: position,
                  max: max,
                  semanticFormatterCallback: (double v) =>
                      formatDuration(Duration(milliseconds: v.round())),
                  onChanged: (double v) =>
                      controller.seekTo(Duration(milliseconds: v.round())),
                ),
              ),
              Text(
                formatDuration(value.duration),
                style: AppTextStyles.caption,
              ),
              IconButton(
                tooltip: l10n.videoFullscreen,
                icon: const Icon(Icons.fullscreen_rounded),
                onPressed: onFullscreen,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Slower speeds, and a mirror so the learner's left matches the teacher's
/// side of the screen.
class _LearningBar extends StatelessWidget {
  const _LearningBar({
    required this.controller,
    required this.mirrored,
    required this.onMirror,
  });

  final VideoPlayerController controller;
  final bool mirrored;
  final ValueChanged<bool> onMirror;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      color: AppColors.warmWhite,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        0,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (BuildContext context, VideoPlayerValue value, Widget? _) =>
            Wrap(
              spacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                for (final double s in const <double>[0.5, 0.75, 1])
                  ChoiceChip(
                    label: Text('$s×'.replaceFirst('.0', '')),
                    tooltip: '${l10n.videoSpeed}: $s×',
                    selected: value.playbackSpeed == s,
                    onSelected: (_) => controller.setPlaybackSpeed(s),
                  ),
                FilterChip(
                  avatar: const Icon(Icons.flip_rounded, size: 18),
                  label: Text(l10n.videoMirror),
                  tooltip: l10n.videoMirrorHint,
                  selected: mirrored,
                  showCheckmark: false,
                  onSelected: onMirror,
                ),
              ],
            ),
      ),
    );
  }
}

class _FullscreenVideo extends StatelessWidget {
  const _FullscreenVideo({required this.controller, this.mirrored = false});

  final VideoPlayerController controller;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (BuildContext context, VideoPlayerValue value, Widget? _) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Center(
                child: AspectRatio(
                  aspectRatio: value.aspectRatio > 0
                      ? value.aspectRatio
                      : 16 / 9,
                  child: GestureDetector(
                    onTap: () => value.isPlaying
                        ? controller.pause()
                        : controller.play(),
                    child: Transform.flip(
                      flipX: mirrored,
                      child: VideoPlayer(controller),
                    ),
                  ),
                ),
              ),
              if (!value.isPlaying)
                Center(
                  child: IconButton(
                    iconSize: 64,
                    tooltip: l10n.videoPlay,
                    color: AppColors.cream,
                    icon: const Icon(Icons.play_circle_outline_rounded),
                    onPressed: controller.play,
                  ),
                ),
              Positioned(
                left: AppSpacing.xs,
                top: AppSpacing.xs,
                child: SafeArea(
                  child: IconButton(
                    tooltip: l10n.videoCloseFullscreen,
                    color: AppColors.cream,
                    icon: const Icon(Icons.fullscreen_exit_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  child: VideoProgressIndicator(
                    controller,
                    allowScrubbing: true,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    colors: const VideoProgressColors(
                      playedColor: AppColors.gold,
                      bufferedColor: AppColors.mutedBrown,
                      backgroundColor: AppColors.deepBrown,
                    ),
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
