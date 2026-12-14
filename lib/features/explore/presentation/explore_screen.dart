import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_search_bar.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/region.dart';
import 'region_presentation.dart';
import 'widgets/explore_category_card.dart';
import '../../events/presentation/home_events_section.dart';
import '../../../core/widgets/gs_entry_card.dart';
import '../../../core/widgets/motifs/craft_bands.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Each tab wears a different Gujarati craft border.
            const GSCraftBand(pattern: CraftPattern.patola, height: 12),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(l10n.exploreTitle, style: AppTextStyles.heritageH1),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.exploreSubtitle,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GSSearchBar(
              hint: l10n.homeSearchHint,
              onTap: () => context.go(AppRoutes.exploreSearch),
            ),
            const SizedBox(height: AppSpacing.lg),
            const EventsEntryCard(),
            const SizedBox(height: AppSpacing.sm),
            GSEntryCard(
              icon: Icons.handyman_outlined,
              title: l10n.artisansTitle,
              subtitle: l10n.artisansSubtitle,
              tint: AppColors.lightGold,
              onTap: () => context.push(AppRoutes.artisans),
            ),
            const SizedBox(height: AppSpacing.md),
            GSEntryCard(
              icon: Icons.add_comment_outlined,
              title: l10n.suggestEntryTitle,
              subtitle: l10n.suggestEntrySubtitle,
              tint: AppColors.lightMaroon,
              onTap: () => context.push(AppRoutes.suggest),
            ),
            const SizedBox(height: AppSpacing.xxl),
            GSSectionHeader(title: l10n.exploreCategoriesTitle),
            const SizedBox(height: AppSpacing.sm),
            const _CategoryGrid(),
            const SizedBox(height: AppSpacing.xxl),
            GSSectionHeader(title: l10n.exploreRegionsTitle),
            const SizedBox(height: AppSpacing.sm),
            const _RegionList(),
          ],
        ),
      ),
    );
  }
}

/// Two tiles per row. Each row is as tall as its taller tile.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const List<CultureCategory> all = CultureCategory.values;

    Widget card(CultureCategory c) => ExploreCategoryCard(
      icon: c.icon,
      label: c.label(l10n),
      accent: c.accent,
      imageAssetPath: c.imageAssetPath,
      onTap: () => context.go(AppRoutes.exploreCategory(c)),
    );

    return Column(
      children: <Widget>[
        for (int i = 0; i < all.length; i += 2)
          Padding(
            padding: EdgeInsets.only(
              bottom: i + 2 < all.length ? AppSpacing.sm : 0,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: card(all[i])),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: i + 1 < all.length
                        ? card(all[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Region list presenting visual cover photo cards for each region.
class _RegionList extends StatelessWidget {
  const _RegionList();

  @override
  Widget build(BuildContext context) {
    const List<Region> regions = Region.values;

    return Column(
      children: <Widget>[
        for (final Region region in regions) _RegionCard(region: region),
      ],
    );
  }
}

class _RegionCard extends StatelessWidget {
  const _RegionCard({required this.region});

  final Region region;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      height: 120,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ClipRRect(
        borderRadius: AppRadius.cardBorder,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => context.go(AppRoutes.exploreRegion(region)),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.asset(
                  region.imageAssetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: AppColors.lightMaroon),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: <Color>[
                        Colors.black.withValues(alpha: 0.75),
                        Colors.black.withValues(alpha: 0.20),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          region.label(l10n),
                          style: AppTextStyles.heritageH2.copyWith(
                            color: AppColors.warmWhite,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.warmWhite.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.warmWhite,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
