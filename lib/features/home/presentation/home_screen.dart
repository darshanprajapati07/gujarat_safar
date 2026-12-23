import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_loading.dart';
import '../../../core/widgets/gs_search_bar.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../journey/application/journey_controller.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../trips/application/trips_controller.dart';
import '../../profile/application/user_profile_providers.dart';
import '../application/home_providers.dart';
import '../domain/home_content.dart';
import 'widgets/category_tile.dart';
import '../../journey/presentation/journey_navigation.dart';
import '../../../models/journey_entry.dart';
import '../../events/presentation/home_events_section.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(homeContentProvider);
    try {
      await ref.read(homeContentProvider.future);
    } catch (_) {
      // The error state is shown by the screen itself.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<HomeContent> content = ref.watch(homeContentProvider);

    return SafeArea(
      bottom: false,
      child: GSKiteRefresh(
        semanticsLabel: AppLocalizations.of(context).commonLoading,
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
            AppSpacing.screenHorizontal,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            const _HomeHeader(),
            const SizedBox(height: AppSpacing.md),
            const _HomeHeroBanner(),
            content.when(
              loading: () => const _Spaced(child: _HomeSkeleton()),
              error: (Object error, StackTrace stackTrace) => _Spaced(
                child: _HomeError(
                  onRetry: () => ref.invalidate(homeContentProvider),
                ),
              ),
              data: (HomeContent data) => _HomeSections(content: data),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? name = ref.watch(greetingNameProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const GSToran(height: 38),
        const SizedBox(height: AppSpacing.sm),
        Text(
          name == null ? l10n.homeGreeting : l10n.homeGreetingNamed(name),
          style: AppTextStyles.bodyLarge.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Semantics(
          header: true,
          child: Text(l10n.homeHeadline, style: AppTextStyles.heritageH1),
        ),
        const SizedBox(height: AppSpacing.md),
        GSSearchBar(
          hint: l10n.homeSearchHint,
          onTap: () => context.go(AppRoutes.exploreSearch),
        ),
      ],
    );
  }
}

class _HomeHeroBanner extends StatelessWidget {
  const _HomeHeroBanner();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x182D1F17),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardBorder,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => context.go(AppRoutes.explore),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.asset(
                  'assets/images/home_hero_banner.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: AppColors.lightMaroon),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.75),
                      ],
                    ),
                  ),
                ),
                // Hand-stitched edge, like a framed embroidery.
                const IgnorePointer(
                  child: CustomPaint(
                    painter: StitchedBorderPainter(
                      color: AppColors.lightGold,
                      radius: AppRadius.large,
                      inset: 7,
                    ),
                  ),
                ),
                const Positioned(
                  top: AppSpacing.md,
                  right: AppSpacing.md,
                  child: GSAbhla(size: 22, ring: AppColors.gold),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.homeHeroTitle,
                        style: AppTextStyles.heritageH2.copyWith(
                          color: AppColors.warmWhite,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.exploreSubtitle,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.lightGold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

class _Spaced extends StatelessWidget {
  const _Spaced({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: child,
    );
  }
}

class _HomeSections extends StatelessWidget {
  const _HomeSections({required this.content});

  final HomeContent content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (content.isEmpty)
          const _Spaced(child: _EmptyHero())
        else if (content.stories.isNotEmpty)
          _Spaced(
            child: GSFeaturedSection(
              title: l10n.homeSectionStories,
              items: content.stories,
            ),
          ),
        const _Spaced(child: _CategoriesSection()),
        const HomeEventsSection(),
        if (content.crafts.isNotEmpty)
          _Spaced(
            child: GSFeaturedSection(
              title: l10n.homeSectionCrafts,
              items: content.crafts,
            ),
          ),
        if (content.products.isNotEmpty)
          _Spaced(
            child: GSFeaturedSection(
              title: l10n.catLocalProducts,
              actionLabel: l10n.homeSeeAll,
              onAction: () => context.go(
                AppRoutes.exploreCategory(CultureCategory.localProducts),
              ),
              items: content.products,
            ),
          ),
        if (content.artisans.isNotEmpty)
          _Spaced(
            child: GSFeaturedSection(
              title: l10n.homeSectionArtisans,
              items: content.artisans,
            ),
          ),
        if (content.places.isNotEmpty)
          _Spaced(
            child: GSFeaturedSection(
              title: l10n.homeSectionPlaces,
              items: content.places,
            ),
          ),
        const _Spaced(child: _JourneyCard()),
        const _RecentSection(),
      ],
    );
  }
}

class _EmptyHero extends StatelessWidget {
  const _EmptyHero();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppDecorations.card(),
      child: GSEmptyState(
        icon: Icons.auto_stories_outlined,
        title: l10n.homeEmptyTitle,
        message: l10n.homeEmptyBody,
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  static const int _columns = 4;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(
          title: l10n.homeExploreTitle,
          actionLabel: l10n.homeSeeAll,
          onAction: () => context.go(AppRoutes.explore),
        ),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double itemWidth =
                (constraints.maxWidth - AppSpacing.xs * (_columns - 1)) /
                _columns;
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.md,
              children: <Widget>[
                for (final CultureCategory category in CultureCategory.values)
                  SizedBox(
                    width: itemWidth,
                    child: CategoryTile(
                      icon: category.icon,
                      label: category.label(l10n),
                      imageAssetPath: category.imageAssetPath,
                      onTap: () =>
                          context.go(AppRoutes.exploreCategory(category)),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _JourneyCard extends ConsumerWidget {
  const _JourneyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int trips = ref.watch(tripsProvider).length;
    final int visited = ref.watch(visitedPlacesProvider).length;
    final String body = trips == 0 && visited == 0
        ? l10n.homeJourneyBody
        : l10n.yatraHomeStats(trips, visited);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      foregroundDecoration: const _StitchDecoration(),
      decoration: AppDecorations.card(color: AppColors.lightGold),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(l10n.homeJourneyTitle, style: AppTextStyles.heritageH3),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            body,
            style: AppTextStyles.body.copyWith(color: AppColors.deepBrown),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: () => context.go(AppRoutes.journey),
            child: Text(l10n.homeJourneyOpen),
          ),
        ],
      ),
    );
  }
}

/// The last few culture, artisan, story and video pages the user opened
/// (spec section 17, "Recently discovered"). Hidden until there is one.
class _RecentSection extends ConsumerWidget {
  const _RecentSection();

  static const int _maxShown = 6;
  static const double _cardWidth = 168;
  static const double _cardHeight = 92;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<JourneyEntry> recent = ref
        .watch(journeyProvider)
        .where((JourneyEntry e) => e.kind != JourneyKind.region)
        .take(_maxShown)
        .toList();
    if (recent.isEmpty) return const SizedBox.shrink();
    return _Spaced(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSSectionHeader(title: l10n.homeRecentTitle),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: _cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recent.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (BuildContext context, int i) {
                final JourneyEntry e = recent[i];
                final String kind = journeyKindLabel(
                  l10n,
                  e.kind,
                  isPlace: e.isPlace,
                );
                return SizedBox(
                  width: _cardWidth,
                  child: DecoratedBox(
                    decoration: AppDecorations.card(),
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: AppRadius.cardBorder,
                        onTap: () => openJourneyEntry(context, e),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                kind.toUpperCase(),
                                style: AppTextStyles.overline.copyWith(
                                  color: AppColors.maroon,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Expanded(
                                child: Text(
                                  e.title?.resolve(locale) ?? kind,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).commonLoading,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GSLoading(height: 180),
          SizedBox(height: AppSpacing.xxl),
          GSLoading(width: 140, height: 24),
          SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(child: GSLoading(height: 120)),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: GSLoading(height: 120)),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GSEmptyState(
      icon: Icons.cloud_off_outlined,
      title: l10n.homeLoadError,
      action: OutlinedButton(onPressed: onRetry, child: Text(l10n.homeRetry)),
    );
  }
}

/// A running stitch inside a card's edge, as a [Decoration] so it can be a
/// container's foreground.
class _StitchDecoration extends Decoration {
  const _StitchDecoration();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _StitchBoxPainter();
}

class _StitchBoxPainter extends BoxPainter {
  static const StitchedBorderPainter _p = StitchedBorderPainter(
    color: AppColors.gold,
    radius: AppRadius.large,
  );

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size? size = configuration.size;
    if (size == null) return;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    _p.paint(canvas, size);
    canvas.restore();
  }
}
