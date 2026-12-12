import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'gs_round_button.dart';
import 'gs_save_icon.dart';
/// A collapsing hero app bar with Back and Save buttons, then [body].
/// The caller supplies the textile background.
class GSDetailScaffold extends StatelessWidget {
  const GSDetailScaffold({
    super.key,
    required this.hero,
    required this.heroHeight,
    required this.saved,
    required this.onToggleSave,
    required this.body,
  });

  final Widget hero;
  final double heroHeight;
  final bool saved;
  final VoidCallback onToggleSave;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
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
              GSRoundButton(
                tooltip: saved ? l10n.cultureUnsave : l10n.cultureSave,
                icon: GSSaveIcon(saved: saved),
                onPressed: onToggleSave,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: hero,
            ),
          ),
          SliverToBoxAdapter(child: body),
        ],
      ),
    );
  }
}