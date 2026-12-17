import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/gs_bottom_navigation.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../profile/presentation/consent_prompt_gate.dart';
import '../../audio/presentation/listen_widgets.dart';
import '../../music/presentation/music_widgets.dart';
import '../../offline/presentation/offline_widgets.dart';

// Hosts the five tabs. One textile background sits behind all of them, so
// the cloth stays still while tabs change.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const Set<String> _tabRoots = <String>{
    AppRoutes.home,
    AppRoutes.explore,
    AppRoutes.journey,
    AppRoutes.saved,
    AppRoutes.profile,
  };

  @override
  Widget build(BuildContext context) {
    final String location = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .uri
        .path;
    final bool atTabRoot = _tabRoots.contains(location);

    return ConsentPromptGate(
      child: PopScope(
        // Only the Home root exits the app. Back on a page inside a tab
        // (search, a category) returns to that tab's root; back on another
        // tab's root returns to Home.
        canPop: navigationShell.currentIndex == 0 && atTabRoot,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (didPop) return;
          if (atTabRoot) {
            navigationShell.goBranch(0);
          } else {
            context.pop();
          }
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: GSTextileBackground(
            showPattern: true,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: navigationShell,
              bottomNavigationBar: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Each shows only when needed.
                  const OfflineBanner(),
                  const MiniPlayer(),
                  const MusicMiniPlayer(),
                  GSBottomNavigation(
                    selectedIndex: navigationShell.currentIndex,
                    onSelected: (int index) => navigationShell.goBranch(
                      index,
                      // Tapping the active tab returns to that tab's root.
                      initialLocation: index == navigationShell.currentIndex,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
