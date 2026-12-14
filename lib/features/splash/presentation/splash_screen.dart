import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/widgets/gs_logo.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/textile/textile_tile.dart';
import '../splash_constants.dart';
import '../../../core/utils/startup_trace.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../onboarding/application/onboarding_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this);

    final CurvedAnimation curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.curve,
    );

    _fade = curved;

    _scale = Tween<double>(
      begin: SplashConstants.logoStartScale,
      end: 1,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_started) {
      return;
    }

    _started = true;

    _controller.duration = AppMotion.resolve(
      context,
      SplashConstants.logoReveal,
    );

    _run();
  }

  Future<void> _run() async {
    final Future<void> minimum = Future<void>.delayed(
      SplashConstants.minimumDisplay,
    );

    final Future<void> warmUp = Future.wait<void>(<Future<void>>[
      TextileTile.load(MediaQuery.devicePixelRatioOf(context))
          .then<void>((_) {}),
      precacheImage(
        const AssetImage(GSLogo.assetPath),
        context,
        onError: (Object error, StackTrace? stackTrace) {},
      ),
    ]).timeout(SplashConstants.maxWarmUp, onTimeout: () => <void>[]);

    await Future.wait<void>(<Future<void>>[
      warmUp,
      Future<void>.delayed(
        AppMotion.resolve(context, SplashConstants.logoDelay),
      ),
    ]);

    if (!mounted) {
      return;
    }

    _controller.forward();

    await minimum;

    if (!mounted) {
      return;
    }

    final bool onboardingSeen = ref.read(onboardingCompleteProvider);
    StartupTrace.mark('splash finished');
    context.go(onboardingSeen ? AppRoutes.home : AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width =
        (MediaQuery.sizeOf(context).width * SplashConstants.logoWidthFraction)
            .clamp(0, SplashConstants.logoMaxWidth);

    return GSTextileBackground(
      showPattern: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: <Widget>[
            // The toran is hung first, the way a home welcomes a guest.
            const SafeArea(
              bottom: false,
              child: GSToran(height: 76, animate: true),
            ),
            Expanded(
              child: Center(
                child: FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: GSLogo(width: width),
                  ),
                ),
              ),
            ),
            const SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: GSCraftBand(pattern: CraftPattern.kairi, height: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
