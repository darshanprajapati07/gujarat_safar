import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../suggestions/domain/suggestion.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/product_item.dart';
import '../../local_products/presentation/lp_art.dart';
import '../application/shop_providers.dart';
import 'shop_widgets.dart';

/// The haat bazaar: every item makers sell through the app.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  String _query = '';
  String? _craft;

  Future<void> _refresh() async {
    ref.invalidate(shopListingsProvider);
    await ref.read(shopListingsProvider.future);
  }

  static bool matches(ProductItem p, String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final String hay = <String?>[
      p.name.gu,
      p.name.en,
      p.artisan?.title.gu,
      p.artisan?.title.en,
      p.location?.gu,
      p.location?.en,
      p.craftCategory?.gu,
      p.craftCategory?.en,
      p.craft?.title.gu,
      p.craft?.title.en,
    ].whereType<String>().join(' ').toLowerCase();
    return q.split(RegExp(r'\s+')).every(hay.contains);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<ProductItem>> async = ref.watch(shopListingsProvider);
    final List<ProductItem>? all = async.value;
    final Widget body;
    if (all == null && async.hasError) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(shopListingsProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      body = GSKiteRefresh(onRefresh: _refresh, child: _list(all));
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.shopTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.shopOrdersTitle,
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push(AppRoutes.orders),
          ),
          const CartButton(),
        ],
      ),
      body: body,
    );
  }

  Widget _list(List<ProductItem> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Map<String, FeaturedItem> crafts = <String, FeaturedItem>{
      for (final ProductItem p in all)
        if (p.craft != null) p.craft!.id: p.craft!,
    };
    final List<ProductItem> shown = <ProductItem>[
      for (final ProductItem p in all)
        if ((_craft == null || p.craft?.id == _craft) && matches(p, _query)) p,
    ];
    final double width = MediaQuery.sizeOf(context).width;
    final int columns = width > 900 ? 4 : (width > 600 ? 3 : 2);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return CustomScrollView(
      slivers: <Widget>[
        const SliverToBoxAdapter(child: _Hero()),
        const SliverToBoxAdapter(child: _TrustStrip()),
        if (all.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: GSEmptyState(
                icon: Icons.storefront_outlined,
                title: l10n.shopEmptyTitle,
                message: l10n.shopEmptyBody,
                action: FilledButton(
                  onPressed: () => context.push(
                    AppRoutes.exploreCategory(CultureCategory.localProducts),
                  ),
                  child: Text(l10n.shopSeeCrafts),
                ),
              ),
            ),
          )
        else ...<Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
              ),
              child: TextField(
                onChanged: (String v) => setState(() => _query = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.shopSearchHint,
                ),
              ),
            ),
          ),
          if (crafts.length > 1)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(l10n.shopAll),
                        selected: _craft == null,
                        onSelected: (_) => setState(() => _craft = null),
                      ),
                    ),
                    for (final FeaturedItem c in crafts.values)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(c.title.resolve(locale)),
                          selected: _craft == c.id,
                          onSelected: (bool on) =>
                              setState(() => _craft = on ? c.id : null),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (shown.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  l10n.shopNoMatch,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                AppSpacing.xxl,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisExtent:
                      (width -
                              2 * AppSpacing.screenHorizontal -
                              (columns - 1) * AppSpacing.sm) /
                          columns /
                          1.1 +
                      3 +
                      16 +
                      104 * scale.clamp(1.0, 2.0),
                ),
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int i) =>
                      ListingCard(product: shown[i]),
                  childCount: shown.length,
                ),
              ),
            ),
        ],
        const SliverToBoxAdapter(child: SellHereCard()),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
        AppSpacing.screenHorizontal,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        color: AppColors.darkMaroon,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 180,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSHaatScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 24),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.patola, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.shopHeroTitle,
                    style: AppTextStyles.heritageH2.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.shopHeroBody,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.lightGold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Three short promises, each with its own icon.
class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(IconData, String)> items = <(IconData, String)>[
      (Icons.handshake_outlined, l10n.shopSafe1),
      (Icons.verified_user_outlined, l10n.shopSafe2),
      (Icons.route_outlined, l10n.shopSafe3),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.shopSafeTitle, style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.xxs),
              for (final (IconData icon, String text) in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: <Widget>[
                      Icon(icon, size: 18, color: AppColors.green),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(text, style: AppTextStyles.bodySmall),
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
}

/// A centred message that scrolls instead of overflowing at large text.
Widget _scrollCenter(Widget child) => LayoutBuilder(
  builder: (BuildContext context, BoxConstraints c) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: c.maxHeight - 32),
      child: Center(child: child),
    ),
  ),
);

/// An invitation for makers: their request reaches the team as a suggestion.
class SellHereCard extends StatelessWidget {
  const SellHereCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.ajrakh, height: 10),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.front_hand_outlined,
                  color: AppColors.gold,
                  size: 36,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.shopSellHereTitle,
                        style: AppTextStyles.title.copyWith(
                          color: AppColors.warmWhite,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.shopSellHereBody,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.lightGold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.darkMaroon,
                        ),
                        onPressed: () => context.push(
                          AppRoutes.suggestKind(
                            SuggestionKind.artisan,
                            text: l10n.shopSellText,
                          ),
                        ),
                        child: Text(l10n.shopSellHere),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
