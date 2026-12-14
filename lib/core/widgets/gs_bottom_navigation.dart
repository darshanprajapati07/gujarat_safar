import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import 'motifs/craft_bands.dart';

/// Bottom navigation (spec section 15). Colours, height and label style come
/// from AppNavigationTheme; this adds the top shadow and gives the Journey
/// tab a slightly larger icon.
class GSBottomNavigation extends StatelessWidget {
  const GSBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const double _journeyIconSize = 28;

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.warmWhite,
        boxShadow: AppShadows.bottomBar,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // A thin Bandhani edge, like the border of an odhni.
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 6),
          NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected,
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.explore_outlined),
                selectedIcon: const Icon(Icons.explore_rounded),
                label: l10n.navExplore,
              ),
              NavigationDestination(
                icon: const Icon(Icons.route_outlined, size: _journeyIconSize),
                selectedIcon: const Icon(
                  Icons.route_rounded,
                  size: _journeyIconSize,
                ),
                label: l10n.navJourney,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bookmark_border_rounded),
                selectedIcon: const Icon(Icons.bookmark_rounded),
                label: l10n.navSaved,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: l10n.navProfile,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
