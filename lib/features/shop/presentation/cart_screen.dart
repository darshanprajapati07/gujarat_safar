import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../festivals/presentation/festival_presentation.dart'
    show localDigits;
import '../application/shop_providers.dart';
import '../domain/shop.dart';
import 'shop_widgets.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool empty = ref.watch(cartProvider).isEmpty;
    final AsyncValue<List<CartGroup>> async = ref.watch(cartGroupsProvider);
    final List<String> missing =
        ref.watch(cartMissingProvider).value ?? const <String>[];
    final Widget body;
    if (empty) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.shopping_bag_outlined,
          title: l10n.shopCartEmptyTitle,
          message: l10n.shopCartEmptyBody,
          action: FilledButton(
            onPressed: () => context.push(AppRoutes.shop),
            child: Text(l10n.shopBrowse),
          ),
        ),
      );
    } else if (async.value == null && async.hasError) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(cartGroupsProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (async.value == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      final List<CartGroup> groups = async.value!;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          if (groups.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.info_outline, color: AppColors.blue),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.shopOneOrderEach,
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          if (missing.isNotEmpty)
            Card(
              color: AppColors.lightMaroon,
              child: ListTile(
                leading: const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                ),
                title: Text(l10n.shopMissingItems(missing.length)),
                trailing: TextButton(
                  onPressed: () =>
                      ref.read(cartProvider.notifier).removeAll(missing),
                  child: Text(l10n.shopRemove),
                ),
              ),
            ),
          for (final CartGroup g in groups) _GroupCard(group: g),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopCartTitle)),
      body: body,
    );
  }
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({required this.group});

  final CartGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final CartProblem? problem = group.problem;
    final String? problemText = switch (problem) {
      null => null,
      CartProblem.tooManyLines => l10n.shopProblemTooMany(
        localDigits(maxOrderLines, locale),
      ),
      CartProblem.unavailable => l10n.shopProblemUnavailable,
      CartProblem.notEnoughStock => l10n.shopProblemStock,
      CartProblem.sellerClosed => l10n.shopProblemClosed,
    };
    final String name = group.seller?.name.resolve(locale) ?? group.sellerName;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.storefront_outlined, color: AppColors.maroon),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.shopFromMaker(name),
                    style: AppTextStyles.title,
                  ),
                ),
              ],
            ),
          ),
          for (final CartItem i in group.items) _Line(item: i),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TotalsTable(
                  itemsTotal: group.itemsTotal,
                  shipping: group.shipping,
                  total: group.total,
                ),
                if (problemText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      problemText,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: problem == null
                      ? () => context.push(AppRoutes.checkout(group.sellerId))
                      : null,
                  icon: const Icon(Icons.lock_outline),
                  label: Text(l10n.shopCheckoutMaker),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends ConsumerWidget {
  const _Line({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final CartController cart = ref.read(cartProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            onTap: () => context.push(AppRoutes.productItem(item.product.id)),
            child: ProductThumb(product: item.product, size: 72),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.product.name.resolve(locale),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                PriceTag(amount: item.price),
                StockNote(product: item.product),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: <Widget>[
                    QtyStepper(
                      qty: item.qty,
                      min: 0,
                      max: item.maxAllowed < item.qty
                          ? item.qty
                          : item.maxAllowed,
                      onChanged: (int q) => cart.setQty(item.product.id, q),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => cart.remove(item.product.id),
                      child: Text(l10n.shopRemove),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Items, delivery and total, with the total in bold.
class TotalsTable extends StatelessWidget {
  const TotalsTable({
    super.key,
    required this.itemsTotal,
    required this.shipping,
    required this.total,
  });

  final int itemsTotal;
  final int shipping;
  final int total;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    Widget row(String a, String b, {bool bold = false, Color? colour}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  a,
                  style: bold ? AppTextStyles.title : AppTextStyles.body,
                ),
              ),
              Text(
                b,
                style: (bold ? AppTextStyles.title : AppTextStyles.body)
                    .copyWith(
                      color: colour ?? (bold ? AppColors.maroon : null),
                      fontWeight: bold ? FontWeight.w800 : null,
                    ),
              ),
            ],
          ),
        );
    return Column(
      children: <Widget>[
        row(l10n.shopItemsTotal, rupees(itemsTotal, locale)),
        row(
          l10n.shopShipping,
          shipping == 0 ? l10n.shopFreeShipping : rupees(shipping, locale),
          colour: shipping == 0 ? AppColors.green : null,
        ),
        const Divider(),
        row(l10n.shopTotal, rupees(total, locale), bold: true),
      ],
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
