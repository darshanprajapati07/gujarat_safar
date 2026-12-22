import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/share_content.dart';
import 'gs_round_button.dart';
import 'gs_save_icon.dart';
import '../../features/suggestions/domain/suggestion.dart';
import '../../features/suggestions/presentation/suggest_screen.dart';

/// A collapsing hero app bar with Back, Add to trip, Share and Save
/// buttons, then [body].
/// Share appears only when [shareText] is given.
/// The caller supplies the textile background.
class GSDetailScaffold extends StatelessWidget {
  const GSDetailScaffold({
    super.key,
    required this.hero,
    required this.heroHeight,
    this.saved = false,
    this.onToggleSave,
    required this.body,
    this.shareText,
    this.shareSubject,
    this.onAddToTrip,
    this.suggestTarget,
    this.bottomBar,
  });

  final Widget hero;
  final double heroHeight;
  final bool saved;

  /// Null hides the save button (for pages that can't be saved).
  final VoidCallback? onToggleSave;
  final Widget body;
  final String? shareText;
  final String? shareSubject;

  /// Shows an "Add to trip" button when given.
  final VoidCallback? onAddToTrip;

  /// Adds "Suggest a correction to this page" at the bottom when given.
  final SuggestionTarget? suggestTarget;

  /// Kept at the bottom of the screen, such as a buy bar.
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: bottomBar,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            expandedHeight: heroHeight,
            backgroundColor: AppColors.warmWhite,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leadingWidth: 56,
            leading: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: GSRoundButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.home),
              ),
            ),
            actions: <Widget>[
              if (onAddToTrip != null) ...<Widget>[
                GSRoundButton(
                  tooltip: l10n.tripAdd,
                  icon: const Icon(Icons.luggage_outlined),
                  onPressed: onAddToTrip!,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              if (shareText != null) ...<Widget>[
                Builder(
                  builder: (BuildContext anchor) => GSRoundButton(
                    tooltip: l10n.share,
                    icon: const Icon(Icons.share_outlined),
                    onPressed: () => shareContent(
                      anchor,
                      text: shareText!,
                      subject: shareSubject ?? l10n.appName,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              if (onToggleSave != null) ...<Widget>[
                GSRoundButton(
                  tooltip: saved ? l10n.cultureUnsave : l10n.cultureSave,
                  icon: GSSaveIcon(saved: saved),
                  onPressed: onToggleSave!,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: hero,
            ),
          ),
          SliverToBoxAdapter(child: body),
          if (suggestTarget != null)
            SliverToBoxAdapter(
              child: SuggestCorrectionLink(target: suggestTarget!),
            ),
        ],
      ),
    );
  }
}
