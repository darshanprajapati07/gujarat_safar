import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/gs_medallion.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/artisan_item.dart';
import '../../../models/product_availability.dart';
import '../../../models/product_item.dart';
import '../../artisans/application/artisan_providers.dart';
import '../../artisans/domain/contact_links.dart';
import '../../artisans/presentation/widgets/artisan_contact_section.dart';
import '../../festivals/presentation/festival_presentation.dart'
    show localDigits;
import '../application/shop_providers.dart';
import '../domain/shop.dart';

/// "₹1,25,000", in Gujarati digits when the app is in Gujarati.
String rupees(int amount, Locale locale) =>
    '₹${localDigits(groupIndian(amount), locale)}';

/// The status of an order, in words.
String statusLabel(AppLocalizations l10n, OrderStatus s) => switch (s) {
  OrderStatus.placed => l10n.shopStatusPlaced,
  OrderStatus.confirmed => l10n.shopStatusConfirmed,
  OrderStatus.packed => l10n.shopStatusPacked,
  OrderStatus.shipped => l10n.shopStatusShipped,
  OrderStatus.delivered => l10n.shopStatusDelivered,
  OrderStatus.cancelled => l10n.shopStatusCancelled,
};

IconData statusIcon(OrderStatus s) => switch (s) {
  OrderStatus.placed => Icons.receipt_long_outlined,
  OrderStatus.confirmed => Icons.handshake_outlined,
  OrderStatus.packed => Icons.inventory_2_outlined,
  OrderStatus.shipped => Icons.local_shipping_outlined,
  OrderStatus.delivered => Icons.home_outlined,
  OrderStatus.cancelled => Icons.cancel_outlined,
};

Color statusColour(OrderStatus s) => switch (s) {
  OrderStatus.cancelled => AppColors.mutedBrown,
  OrderStatus.delivered => AppColors.green,
  OrderStatus.shipped => AppColors.blue,
  _ => AppColors.terracotta,
};

String paymentLabel(AppLocalizations l10n, ShopOrder o) => switch (o.payment) {
  PaymentState.pending =>
    o.method == PaymentMethod.cod
        ? l10n.shopPaymentCodDue
        : l10n.shopPaymentPending,
  PaymentState.claimed => l10n.shopPaymentClaimed,
  PaymentState.paid => l10n.shopPaymentPaid,
  PaymentState.refunded => l10n.shopPaymentRefunded,
};

String methodLabel(AppLocalizations l10n, PaymentMethod m) => switch (m) {
  PaymentMethod.upi => l10n.shopMethodUpi,
  PaymentMethod.cod => l10n.shopMethodCod,
  PaymentMethod.razorpay => l10n.shopPayCard,
};

/// The item's first photo, else a medallion on cream.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.product, this.size});

  final ProductItem product;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final String? url = product.images.firstOrNull?.url;
    final Widget child = url == null
        ? const ColoredBox(
            color: AppColors.lightGold,
            child: Center(
              child: GSMedallion(icon: Icons.inventory_2_outlined, size: 56),
            ),
          )
        : GSNetworkImage(url: url, fit: BoxFit.cover, decodeWidth: 400);
    return size == null
        ? child
        : SizedBox.square(
            dimension: size,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.small),
              child: child,
            ),
          );
  }
}

/// Price in maroon, with a gold rule under it like a price tag's string.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.amount, this.large = false});

  final int amount;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Text(
      rupees(amount, locale),
      style: (large ? AppTextStyles.h2 : AppTextStyles.title).copyWith(
        color: AppColors.maroon,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

/// Sold out, only a few left, made to order or in stock, as words and icon.
class StockNote extends StatelessWidget {
  const StockNote({super.key, required this.product});

  final ProductItem product;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int? stock = product.stock;
    final (IconData icon, String text, Color colour) = !product.sellable
        ? product.buyElsewhere
              ? (Icons.storefront_outlined, l10n.bzElsewhere, AppColors.blue)
              : (Icons.block, l10n.shopNotForSale, AppColors.mutedBrown)
        : (stock == 0 ||
              product.availability == ProductAvailability.unavailable)
        ? (
            Icons.remove_shopping_cart_outlined,
            l10n.shopSoldOut,
            AppColors.error,
          )
        : (stock != null && stock <= 3)
        ? (
            Icons.hourglass_bottom,
            l10n.shopOnlyLeft(localDigits(stock, locale)),
            AppColors.terracotta,
          )
        : product.availability == ProductAvailability.madeToOrder
        ? (Icons.handyman_outlined, l10n.shopMadeToOrder, AppColors.blue)
        : (Icons.check_circle_outline, l10n.shopInStock, AppColors.green);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: colour),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(color: colour),
          ),
        ),
      ],
    );
  }
}

/// − n + for a quantity.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.max,
    required this.onChanged,
    this.min = 1,
  });

  final int qty;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.shopLess,
            onPressed: qty > min ? () => onChanged(qty - 1) : null,
            icon: Icon(
              qty <= 1 && min == 0 ? Icons.delete_outline : Icons.remove,
            ),
          ),
          Semantics(
            label: l10n.shopQty,
            value: '$qty',
            child: SizedBox(
              width: 28,
              child: Text(
                localDigits(qty, locale),
                textAlign: TextAlign.center,
                style: AppTextStyles.title,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.shopMore,
            onPressed: qty < max ? () => onChanged(qty + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

/// The cart in the app bar, with a count of pieces.
class CartButton extends ConsumerWidget {
  const CartButton({super.key, this.color});

  /// The icon's colour, for dark app bars.
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int n = ref.watch(cartCountProvider);
    return IconButton(
      tooltip: l10n.shopCartTooltip,
      onPressed: () => context.push(AppRoutes.cart),
      color: color,
      icon: Badge(
        isLabelVisible: n > 0,
        backgroundColor: AppColors.maroon,
        label: Text(
          localDigits(n > 99 ? 99 : n, Localizations.localeOf(context)),
        ),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}

/// Adds one to the cart and offers to open it.
Future<void> addToCart(
  BuildContext context,
  WidgetRef ref,
  ProductItem p, {
  int qty = 1,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final GoRouter router = GoRouter.of(context);
  await ref
      .read(cartProvider.notifier)
      .add(p.id, qty: qty, max: p.stock ?? maxQty);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.shopAdded),
        action: SnackBarAction(
          label: l10n.shopGoToCart,
          onPressed: () => router.push(AppRoutes.cart),
        ),
      ),
    );
}

/// An item for sale: photo, name, maker, price and an add button.
class ListingCard extends ConsumerWidget {
  const ListingCard({super.key, required this.product, this.width});

  final ProductItem product;
  final double? width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int inCart = ref.watch(
      cartProvider.select(
        (List<CartLine> c) =>
            c
                .where((CartLine l) => l.productId == product.id)
                .firstOrNull
                ?.qty ??
            0,
      ),
    );
    final String? maker = product.artisan?.title.resolve(locale);
    final Widget card = Material(
      color: AppColors.warmWhite,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => context.push(AppRoutes.productItem(product.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 1.1,
              child: ProductThumb(product: product),
            ),
            Container(height: 3, color: AppColors.gold),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name.resolve(locale),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  if (maker != null)
                    Text(
                      l10n.shopBy(maker),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: product.priceInr == null
                            ? const SizedBox()
                            : PriceTag(amount: product.priceInr!),
                      ),
                      if (product.canBuy)
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: inCart > 0
                                ? AppColors.green
                                : AppColors.maroon,
                          ),
                          visualDensity: VisualDensity.compact,
                          tooltip: inCart > 0
                              ? l10n.shopGoToCart
                              : l10n.shopAddToCart,
                          onPressed: inCart > 0
                              ? () => context.push(AppRoutes.cart)
                              : () => addToCart(context, ref, product),
                          icon: Icon(
                            inCart > 0
                                ? Icons.shopping_bag
                                : Icons.add_shopping_cart,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                  StockNote(product: product),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return width == null ? card : SizedBox(width: width, child: card);
  }
}

/// A horizontal shelf of items for sale.
class ListingShelf extends StatelessWidget {
  const ListingShelf({super.key, required this.products, this.padding});

  final List<ProductItem> products;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 168 / 1.1 + 3 + 16 + 104 * scale.clamp(1.0, 2.0),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) =>
            ListingCard(product: products[i], width: 168),
      ),
    );
  }
}

/// The maker: who they are, how long the family has done this, whether
/// visitors are welcome, the workshop address and the consented contact.
class MeetMakerCard extends ConsumerWidget {
  const MeetMakerCard({super.key, required this.artisanId, this.productName});

  final String artisanId;

  /// Used in the message sent to the maker.
  final String? productName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ArtisanItem? a = ref
        .watch(artisanItemProvider(artisanId))
        .asData
        ?.value;
    if (a == null || !ContentPolicy.isPublishable(a.status)) {
      return const SizedBox.shrink();
    }
    return MakerCardBody(artisan: a, productName: productName);
  }
}

class MakerCardBody extends StatelessWidget {
  const MakerCardBody({super.key, required this.artisan, this.productName});

  final ArtisanItem artisan;
  final String? productName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ArtisanItem a = artisan;
    final String name = a.name.resolve(locale);
    final bool consented = ContentPolicy.canShowContact(
      a.status,
      consent: a.contactConsent,
    );
    final List<ContactAction> actions = (consented && a.contact != null)
        ? ContactLinks.actionsFor(
            a.contact!,
            message: productName == null
                ? null
                : l10n.supportMessageProduct(name, productName!),
            subject: productName,
          )
        : const <ContactAction>[];
    final String? address = consented ? a.contact?.address : null;
    final List<(IconData, String)> facts = <(IconData, String)>[
      if (a.generations case final int g)
        (Icons.family_restroom, l10n.shopGenerations(localDigits(g, locale))),
      if (a.yearsActive case final int y)
        (Icons.history_edu, l10n.shopYearsActive(localDigits(y, locale))),
      if (a.offersVisits) (Icons.door_front_door_outlined, l10n.shopVisits),
      if (a.takesOrders) (Icons.receipt_long_outlined, l10n.shopTakesOrders),
      if (a.shipsIndia) (Icons.local_shipping_outlined, l10n.shopShipsIndia),
      if (a.acceptsCod) (Icons.payments_outlined, l10n.shopCod),
      if (a.languages?.resolve(locale) case final String langs)
        (Icons.translate, l10n.shopLanguages(langs)),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                ClipOval(
                  child: SizedBox.square(
                    dimension: 64,
                    child: a.photoUrl == null
                        ? const ColoredBox(
                            color: AppColors.lightMaroon,
                            child: Icon(
                              Icons.person_outline,
                              color: AppColors.maroon,
                              size: 34,
                            ),
                          )
                        : GSNetworkImage(
                            url: a.photoUrl!,
                            fit: BoxFit.cover,
                            decodeWidth: 200,
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(name, style: AppTextStyles.heritageH3),
                      if (a.craft?.resolve(locale) case final String c)
                        Text(
                          c,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.maroon,
                          ),
                        ),
                      if (a.location?.resolve(locale) case final String l)
                        Row(
                          children: <Widget>[
                            const Icon(
                              Icons.place_outlined,
                              size: 14,
                              color: AppColors.mutedBrown,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                l,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.mutedBrown,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (a.about?.resolve(locale) case final String about) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                about,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body,
              ),
            ],
            if (facts.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final (IconData icon, String text) in facts)
                    Chip(
                      avatar: Icon(icon, size: 16, color: AppColors.maroon),
                      label: Text(text),
                      backgroundColor: AppColors.warmWhite,
                      side: const BorderSide(color: AppColors.border),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (a.visitNote?.resolve(locale) case final String note)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  note,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.deepBrown,
                  ),
                ),
              ),
            if (address != null && address.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.shopWorkshop, style: AppTextStyles.overline),
              Text(address, style: AppTextStyles.body),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => launchUrl(
                    mapsSearchUri(address),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.directions_outlined),
                  label: Text(l10n.shopDirections),
                ),
              ),
            ],
            if (actions.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.shopContactHint,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              ArtisanContactSection(actions: actions, enabled: true),
            ],
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => context.push(AppRoutes.artisanItem(a.id)),
                child: Text(l10n.shopSeeMaker),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// On an item's page: price, stock, quantity, Add to cart and Buy now.
class BuyBox extends ConsumerStatefulWidget {
  const BuyBox({super.key, required this.product, this.maker});

  final ProductItem product;

  /// The maker, for the delivery charge.
  final ArtisanItem? maker;

  @override
  ConsumerState<BuyBox> createState() => _BuyBoxState();
}

class _BuyBoxState extends ConsumerState<BuyBox> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ProductItem p = widget.product;
    final int max = p.stock == null ? maxQty : p.stock!.clamp(1, maxQty);
    final int inCart = ref.watch(
      cartProvider.select(
        (List<CartLine> c) =>
            c.where((CartLine l) => l.productId == p.id).firstOrNull?.qty ?? 0,
      ),
    );
    final int? shipping = widget.maker?.shippingInr;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: PriceTag(amount: p.priceInr!, large: true)),
              StockNote(product: p),
            ],
          ),
          if (widget.maker != null)
            Text(
              shipping == null
                  ? l10n.shopFreeShipping
                  : '${l10n.shopShipping}: ${rupees(shipping, locale)}',
              style: AppTextStyles.caption.copyWith(
                color: shipping == null
                    ? AppColors.green
                    : AppColors.mutedBrown,
              ),
            ),
          if (p.canBuy) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Text(l10n.shopQty, style: AppTextStyles.body),
                const SizedBox(width: AppSpacing.sm),
                QtyStepper(
                  qty: _qty.clamp(1, max),
                  max: max,
                  onChanged: (int q) => setState(() => _qty = q),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: inCart > 0
                        ? () => context.push(AppRoutes.cart)
                        : () => addToCart(context, ref, p, qty: _qty),
                    icon: Icon(
                      inCart > 0 ? Icons.shopping_bag : Icons.add_shopping_cart,
                    ),
                    label: Text(
                      inCart > 0 ? l10n.shopGoToCart : l10n.shopAddToCart,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      final GoRouter router = GoRouter.of(context);
                      final CartController cart = ref.read(
                        cartProvider.notifier,
                      );
                      if (inCart == 0) {
                        await cart.add(p.id, qty: _qty, max: max);
                      }
                      router.push(AppRoutes.checkout(p.artisan!.id));
                    },
                    icon: const Icon(Icons.bolt),
                    label: Text(l10n.shopBuyNow),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
