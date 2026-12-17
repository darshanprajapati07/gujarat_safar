import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/watch_video.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/external_links.dart';
import '../gs_network_image.dart';

/// Tells YouTube which app its player is in; without this it refuses to play.
const String _appOrigin = 'https://com.gujaratsafar.gujarat_safar';

/// The video's picture, without the black bars YouTube adds to it.
class GSVideoThumb extends StatelessWidget {
  const GSVideoThumb({super.key, required this.video, this.placeholder});

  final WatchVideo video;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Transform.scale(
      scale: 4 / 3,
      child: GSNetworkImage(
        url: video.thumb,
        decodeWidth: 480,
        placeholder: placeholder == null
            ? const ColoredBox(color: AppColors.deepBrown)
            // Drawings have no bars to cut off.
            : Transform.scale(scale: 3 / 4, child: placeholder),
      ),
    ),
  );
}

/// The round play button used on video pictures.
class GSPlayBadge extends StatelessWidget {
  const GSPlayBadge({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.warmWhite.withValues(alpha: 0.92),
      boxShadow: const <BoxShadow>[
        BoxShadow(color: Color(0x40000000), blurRadius: 8),
      ],
    ),
    child: Icon(
      Icons.play_arrow_rounded,
      size: size * 0.64,
      color: AppColors.maroon,
    ),
  );
}

/// One or more YouTube videos: a player, whose they are, and the others to
/// choose from. YouTube's player only loads when the user taps play.
class GSWatchSection extends StatefulWidget {
  const GSWatchSection({
    super.key,
    required this.title,
    required this.videos,
    required this.label,
  });

  final String title;
  final List<WatchVideo> videos;

  /// Names a video that has no title of its own.
  final String label;

  @override
  State<GSWatchSection> createState() => _GSWatchSectionState();
}

class _GSWatchSectionState extends State<GSWatchSection> {
  int _index = 0;
  bool _started = false;

  void _play(int i) => setState(() {
    _index = i;
    _started = true;
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final WatchVideo video =
        widget.videos[_index.clamp(0, widget.videos.length - 1)];
    String name(WatchVideo v) => v.title?.resolve(locale) ?? widget.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(widget.title, style: AppTextStyles.heritageH3),
        ),
        const SizedBox(height: AppSpacing.sm),
        DecoratedBox(
          decoration: AppDecorations.card(),
          child: ClipRRect(
            borderRadius: AppRadius.cardBorder,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_started)
                  _YouTubePlayer(
                    key: ValueKey<String>(video.youtubeId),
                    video: video,
                    label: name(video),
                  )
                else
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Semantics(
                      button: true,
                      label: '${l10n.videoPlay}: ${name(video)}',
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTap: () => _play(_index),
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            GSVideoThumb(video: video),
                            const Center(child: GSPlayBadge()),
                          ],
                        ),
                      ),
                    ),
                  ),
                _Credit(video: video, name: name(video)),
              ],
            ),
          ),
        ),
        if (widget.videos.length > 1) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.videoMore,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          for (int i = 0; i < widget.videos.length; i++)
            if (i != _index)
              _Other(
                video: widget.videos[i],
                name: name(widget.videos[i]),
                onTap: () => _play(i),
              ),
        ],
      ],
    );
  }
}

class _Credit extends StatelessWidget {
  const _Credit({required this.video, required this.name});

  final WatchVideo video;
  final String name;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: AppColors.warmWhite,
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.sm,
          top: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.videoCredit(video.by),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.videoOpenYouTube,
              icon: const Icon(Icons.open_in_new_rounded),
              color: AppColors.maroon,
              onPressed: () => openExternal(
                context,
                video.page,
                failedMessage: l10n.videoLoadFailed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Other extends StatelessWidget {
  const _Other({required this.video, required this.name, required this.onTap});

  final WatchVideo video;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 112,
                height: 63,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    GSVideoThumb(video: video),
                    const Center(child: GSPlayBadge(size: 30)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).videoCredit(video.by),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

enum _Phase { loading, ready, offline, blocked }

/// YouTube's embedded player. Starts playing at once: it is only built after
/// the user tapped play. Pauses when the app or this page is left.
class _YouTubePlayer extends StatefulWidget {
  const _YouTubePlayer({super.key, required this.video, required this.label});

  final WatchVideo video;
  final String label;

  @override
  State<_YouTubePlayer> createState() => _YouTubePlayerState();
}

class _YouTubePlayerState extends State<_YouTubePlayer>
    with WidgetsBindingObserver {
  static const Duration _timeout = Duration(seconds: 25);

  late WebViewController _web;
  Timer? _giveUp;
  _Phase _phase = _Phase.loading;
  double _speed = 1;
  bool _fullscreen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another page opened on top; our own full screen doesn't count.
    if (ModalRoute.isCurrentOf(context) == false && !_fullscreen) _pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _giveUp?.cancel();
    // Stops the sound at once, not when the web view is cleaned up.
    _web.loadHtmlString('').ignore();
    super.dispose();
  }

  void _pause() {
    if (_phase == _Phase.ready) _run('p.pauseVideo()');
  }

  void _run(String js) => _web.runJavaScript(js).ignore();

  void _load() {
    final PlatformWebViewControllerCreationParams params =
        defaultTargetPlatform == TargetPlatform.iOS
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
          )
        : const PlatformWebViewControllerCreationParams();
    final WebViewController web =
        WebViewController.fromPlatformCreationParams(params)
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.black)
          ..addJavaScriptChannel('Gs', onMessageReceived: _onMessage)
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (NavigationRequest r) {
                if (!r.isMainFrame ||
                    r.url.startsWith(_appOrigin) ||
                    r.url.startsWith('about:') ||
                    r.url.startsWith('data:')) {
                  return NavigationDecision.navigate;
                }
                // "Watch on YouTube" and the like leave the app.
                final Uri? uri = Uri.tryParse(r.url);
                if (uri != null && uri.scheme == 'https' && mounted) {
                  openExternal(
                    context,
                    uri,
                    failedMessage: AppLocalizations.of(context).videoLoadFailed,
                  );
                }
                return NavigationDecision.prevent;
              },
            ),
          );
    if (web.platform case final AndroidWebViewController platform) {
      platform
        ..setMediaPlaybackRequiresUserGesture(false)
        ..setCustomWidgetCallbacks(
          onShowCustomWidget: _enterFullscreen,
          onHideCustomWidget: _leaveFullscreen,
        );
    }
    _web = web;
    _speed = 1;
    _phase = _Phase.loading;
    _giveUp?.cancel();
    _giveUp = Timer(_timeout, () {
      if (mounted && _phase == _Phase.loading) {
        setState(() => _phase = _Phase.offline);
      }
    });
    web.loadHtmlString(
      _page(widget.video.youtubeId, _language()),
      baseUrl: _appOrigin,
    );
  }

  String _language() =>
      WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'gu'
      ? 'gu'
      : 'en';

  void _onMessage(JavaScriptMessage m) {
    if (!mounted) return;
    _giveUp?.cancel();
    setState(() {
      _phase = switch (m.message) {
        'ready' => _Phase.ready,
        'offline' => _Phase.offline,
        _ => _Phase.blocked,
      };
    });
  }

  VoidCallback? _hide;

  Future<void> _enterFullscreen(Widget video, VoidCallback onHidden) async {
    if (!mounted || _fullscreen) return;
    _fullscreen = true;
    _hide = onHidden;
    final NavigatorState nav = Navigator.of(context, rootNavigator: true);
    SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]).ignore();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky).ignore();
    await nav.push(
      PageRouteBuilder<void>(
        // Not opaque: a covered page is taken off the screen, and YouTube
        // pauses a player it thinks is hidden.
        opaque: false,
        fullscreenDialog: true,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) =>
            Scaffold(backgroundColor: Colors.black, body: video),
      ),
    );
    // Left with the back button: tell the web page too.
    _fullscreen = false;
    final VoidCallback? hide = _hide;
    _hide = null;
    hide?.call();
    SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]).ignore();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge).ignore();
  }

  /// YouTube's own full screen button was tapped again.
  void _leaveFullscreen() {
    if (!_fullscreen || _hide == null || !mounted) return;
    _hide = null;
    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool failed = _phase == _Phase.offline || _phase == _Phase.blocked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ColoredBox(
            color: Colors.black,
            child: failed
                ? _Failed(
                    offline: _phase == _Phase.offline,
                    onRetry: () => setState(_load),
                    page: widget.video.page,
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Semantics(
                        label: widget.label,
                        child: WebViewWidget(
                          controller: _web,
                          // Sideways drags seek in the video; up and down
                          // still scroll the page.
                          gestureRecognizers:
                              const <Factory<OneSequenceGestureRecognizer>>{
                                Factory<HorizontalDragGestureRecognizer>(
                                  HorizontalDragGestureRecognizer.new,
                                ),
                              },
                        ),
                      ),
                      if (_phase == _Phase.loading)
                        Center(
                          child: Semantics(
                            label: l10n.commonLoading,
                            child: const CircularProgressIndicator(
                              color: AppColors.cream,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        if (_phase == _Phase.ready)
          Container(
            color: AppColors.warmWhite,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(l10n.videoSpeed, style: AppTextStyles.caption),
                for (final double s in const <double>[0.5, 0.75, 1])
                  ChoiceChip(
                    label: Text('$s×'.replaceFirst('.0', '')),
                    tooltip: '${l10n.videoSpeed}: $s×',
                    selected: _speed == s,
                    onSelected: (_) {
                      _run('p.setPlaybackRate($s)');
                      setState(() => _speed = s);
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({
    required this.offline,
    required this.onRetry,
    required this.page,
  });

  final bool offline;
  final VoidCallback onRetry;
  final Uri page;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: <Widget>[
            Text(
              offline ? l10n.videoLoadFailed : l10n.videoBlocked,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.cream),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.cream),
              onPressed: offline
                  ? onRetry
                  : () => openExternal(
                      context,
                      page,
                      failedMessage: l10n.videoLoadFailed,
                    ),
              child: Text(offline ? l10n.homeRetry : l10n.videoOpenYouTube),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page around YouTube's player. [id] is already checked to hold only
/// letters, digits, - and _ (see WatchVideo.idFrom).
String _page(String id, String language) =>
    '''
<!DOCTYPE html><html><head>
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="referrer" content="strict-origin-when-cross-origin">
<style>html,body,#v{margin:0;width:100%;height:100%;background:#000;overflow:hidden;border:0}</style>
</head><body><div id="v"></div><script>
var p;
function say(m){Gs.postMessage(m)}
function onYouTubeIframeAPIReady(){
  p=new YT.Player('v',{
    host:'https://www.youtube-nocookie.com',width:'100%',height:'100%',videoId:'$id',
    playerVars:{playsinline:1,rel:0,hl:'$language',origin:'$_appOrigin'},
    events:{
      onReady:function(){say('ready');p.playVideo()},
      onError:function(e){say(e.data===5?'offline':'blocked')}
    }});
}
var s=document.createElement('script');
s.src='https://www.youtube.com/iframe_api';
s.onerror=function(){say('offline')};
document.body.appendChild(s);
</script></body></html>
''';
