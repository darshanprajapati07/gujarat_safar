import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/product_item.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/shop_providers.dart';
import '../domain/shop.dart';
import 'shop_widgets.dart';

/// The bar kept at the bottom of a product's page, as in a bazaar the
/// counter is always in front of you. Once makers sell this product it shows
/// the lowest price with Add to cart and Buy now (choosing a maker when there
/// are several); until then, "I want to buy this" and "I make this", which
/// reach the team as suggestions.
class LpBuyBar extends ConsumerWidget {
  const LpBuyBar({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ProductItem>? all = ref
        .watch(shopListingsForProvider(item.id))
        .value;
    if (all == null) return const SizedBox.shrink();
    final List<ProductItem> buyable =
        <ProductItem>[
          for (final ProductItem p in all)
            if (p.canBuy) p,
        ]..sort(
          (ProductItem a, ProductItem b) => a.priceInr!.compareTo(b.priceInr!),
        );
    final String name = item.title.resolve(Localizations.localeOf(context));
    return _BarFrame(
      child: buyable.isEmpty ? _NotYet(name: name) : _OnSale(items: buyable),
    );
  }
}

/// The same bar on an item's own page, once it is for sale.
class ProductBuyBar extends StatelessWidget {
  const ProductBuyBar({super.key, required this.product});

  final ProductItem product;

  @override
  Widget build(BuildContext context) =>
      _BarFrame(child: _OnSale(items: <ProductItem>[product]));
}

/// The bar's look: a bandhani edge over warm cloth, safe from the phone's
/// gesture area.
class _BarFrame extends StatelessWidget {
  const _BarFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.warmWhite,
    elevation: 12,
    shadowColor: AppColors.darkMaroon.withValues(alpha: 0.4),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 6),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: child,
          ),
        ],
      ),
    ),
  );
}

class _OnSale extends ConsumerWidget {
  const _OnSale({required this.items});

  final List<ProductItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ProductItem first = items.first;
    final int makers = <String>{
      for (final ProductItem p in items) p.artisan!.id,
    }.length;
    final bool one = items.length == 1;
    final bool inCart = ref.watch(
      cartProvider.select(
        (List<CartLine> c) => c.any((CartLine l) => l.productId == first.id),
      ),
    );

    Future<void> add() async {
      if (one) {
        await addToCart(context, ref, first);
      } else {
        await showMakerChooser(context, items);
      }
    }

    Future<void> buyNow() async {
      if (!one) return showMakerChooser(context, items);
      final GoRouter router = GoRouter.of(context);
      if (!inCart) {
        await ref
            .read(cartProvider.notifier)
            .add(first.id, max: first.stock ?? maxQty);
      }
      router.push(AppRoutes.checkout(first.artisan!.id));
    }

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                one
                    ? rupees(first.priceInr!, locale)
                    : l10n.shopBarFrom(
                        rupees(first.priceInr!, locale).substring(1),
                      ),
                style: AppTextStyles.title.copyWith(
                  color: AppColors.maroon,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                one
                    ? l10n.shopBy(first.artisan!.title.resolve(locale))
                    : l10n.shopBarMakers(makers),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        OutlinedButton(
          onPressed: one && inCart ? () => context.push(AppRoutes.cart) : add,
          child: Text(one && inCart ? l10n.shopGoToCart : l10n.shopAddToCart),
        ),
        const SizedBox(width: AppSpacing.xs),
        FilledButton(onPressed: buyNow, child: Text(l10n.shopBuyNow)),
      ],
    );
  }
}

class _NotYet extends StatelessWidget {
  const _NotYet({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '${l10n.shopBarNotYet} · ',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepBrown,
                ),
              ),
              TextSpan(text: l10n.shopBarNotYetBody),
            ],
          ),
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              flex: 3,
              child: FilledButton.icon(
                onPressed: () => context.push(
                  AppRoutes.suggestKind(
                    SuggestionKind.artisan,
                    text: l10n.shopWantText(name),
                  ),
                ),
                icon: const Icon(Icons.favorite_border),
                label: Text(l10n.shopWantIt),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  AppRoutes.suggestKind(
                    SuggestionKind.artisan,
                    text: l10n.shopMakeText(name),
                  ),
                ),
                icon: const Icon(
                  Icons.front_hand_outlined,
                  color: AppColors.green,
                ),
                label: Text(l10n.shopIMakeIt),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A sheet listing every maker's item for this product, cheapest first.
Future<void> showMakerChooser(BuildContext context, List<ProductItem> items) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.warmWhite,
    builder: (BuildContext sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          children: <Widget>[
            Text(l10n.shopChooseTitle, style: AppTextStyles.heritageH2),
            Text(
              l10n.shopChooseBody,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final ProductItem p in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _ChooserRow(product: p),
              ),
          ],
        ),
      ),
    ),
  );
}

class _ChooserRow extends ConsumerWidget {
  const _ChooserRow({required this.product});

  final ProductItem product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ProductItem p = product;
    return Material(
      color: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop();
          context.push(AppRoutes.productItem(p.id));
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            children: <Widget>[
              ProductThumb(product: p, size: 64),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      p.name.resolve(locale),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.shopBy(p.artisan!.title.resolve(locale)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                    PriceTag(amount: p.priceInr!),
                    StockNote(product: p),
                  ],
                ),
              ),
              IconButton.filled(
                tooltip: l10n.shopAddToCart,
                icon: const Icon(Icons.add_shopping_cart),
                onPressed: () async {
                  Navigator.of(context).pop();
                  await addToCart(context, ref, p);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
