import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/artisan_item.dart';
import '../../artisans/application/artisan_providers.dart';
import '../../auth/application/auth_controller.dart';
import '../../festivals/presentation/festival_presentation.dart'
    show localDigits;
import '../application/shop_providers.dart';
import '../domain/shop.dart';
import 'cart_screen.dart' show TotalsTable;
import 'checkout_screen.dart' show sellerUpi;
import 'shop_widgets.dart';

String orderDate(DateTime? d, Locale locale) => d == null
    ? ''
    : localDigits(
        '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}',
        locale,
      );

/// The buyer's orders, newest first.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final AsyncValue<List<ShopOrder>> async = ref.watch(myOrdersProvider);
    final Widget body;
    if (user == null) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.lock_outline,
          title: l10n.shopSignInTitle,
          message: l10n.shopSignInBody,
          action: FilledButton(
            onPressed: () => context.push(AppRoutes.login),
            child: Text(l10n.shopSignIn),
          ),
        ),
      );
    } else if (async.value == null && async.hasError) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(myOrdersProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (async.value == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else if (async.value!.isEmpty) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.receipt_long_outlined,
          title: l10n.shopOrdersEmptyTitle,
          message: l10n.shopOrdersEmptyBody,
          action: FilledButton(
            onPressed: () => context.push(AppRoutes.shop),
            child: Text(l10n.shopBrowse),
          ),
        ),
      );
    } else {
      body = GSKiteRefresh(
        onRefresh: () async {
          ref.invalidate(myOrdersProvider);
          await ref.read(myOrdersProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          children: <Widget>[
            for (final ShopOrder o in async.value!) _OrderTile(order: o),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopOrdersTitle)),
      body: body,
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ShopOrder o = order;
    final Color colour = statusColour(o.status);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.warmWhite,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.orderItem(o.id)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 6, color: colour),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                o.lines.map((OrderLine l) => l.name).join(', '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.title,
                              ),
                            ),
                            PriceTag(amount: o.total),
                          ],
                        ),
                        Text(
                          '${l10n.shopFromMaker(o.sellerName)} · ${l10n.shopPieces(o.pieces)}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                        Text(
                          '${o.shortId} · ${l10n.shopPlacedOn(orderDate(o.createdAt, locale))}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: 4,
                          children: <Widget>[
                            _Pill(
                              icon: statusIcon(o.status),
                              text: statusLabel(l10n, o.status),
                              colour: colour,
                            ),
                            if (o.status != OrderStatus.cancelled)
                              _Pill(
                                icon: Icons.payments_outlined,
                                text: paymentLabel(l10n, o),
                                colour: o.payment == PaymentState.paid
                                    ? AppColors.green
                                    : AppColors.mutedBrown,
                              ),
                          ],
                        ),
                      ],
                    ),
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

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, required this.colour});

  final IconData icon;
  final String text;
  final Color colour;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: colour.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(AppRadius.pill),
      border: Border.all(color: colour.withValues(alpha: 0.4)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: colour),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.caption.copyWith(color: colour)),
      ],
    ),
  );
}

/// One order: its progress, payment, items, address and the maker.
class OrderScreen extends ConsumerWidget {
  const OrderScreen({super.key, required this.id, this.justPlaced = false});

  final String id;
  final bool justPlaced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<ShopOrder?> async = ref.watch(orderProvider(id));
    final ShopOrder? o = async.value;
    final Widget body;
    if (o == null && async.hasError) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(orderProvider(id)),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (async.isLoading && o == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else if (o == null) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.receipt_long_outlined,
          title: l10n.shopOrdersEmptyTitle,
        ),
      );
    } else {
      body = GSKiteRefresh(
        onRefresh: () async {
          ref.invalidate(orderProvider(id));
          await ref.read(orderProvider(id).future);
        },
        child: _OrderBody(order: o, justPlaced: justPlaced),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          o == null ? l10n.shopOrdersTitle : l10n.shopOrderTitle(o.shortId),
        ),
      ),
      body: body,
    );
  }
}

class _OrderBody extends ConsumerWidget {
  const _OrderBody({required this.order, required this.justPlaced});

  final ShopOrder order;
  final bool justPlaced;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(l10n.shopCancelAsk),
        content: order.payment == PaymentState.claimed
            ? Text(l10n.shopCancelPaidNote)
            : null,
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.shopCancelNo),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.shopCancelYes),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await ref.read(shopRepositoryProvider).cancel(order.id);
      ref
        ..invalidate(orderProvider(order.id))
        ..invalidate(myOrdersProvider);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shopActionFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ShopOrder o = order;
    Widget box(String title, Widget child) => Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xxs),
          DefaultTextStyle.merge(style: AppTextStyles.body, child: child),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        if (justPlaced) _PlacedBanner(sellerName: o.sellerName),
        if (o.status == OrderStatus.cancelled)
          Card(
            color: AppColors.lightMaroon,
            child: ListTile(
              leading: const Icon(
                Icons.cancel_outlined,
                color: AppColors.error,
              ),
              title: Text(statusLabel(l10n, o.status)),
            ),
          )
        else
          _Timeline(status: o.status),
        if (o.needsUpiPayment || o.payment == PaymentState.claimed)
          _UpiPayCard(order: o),
        if (o.courier != null || o.tracking != null)
          box(
            l10n.shopTrackingTitle,
            SelectableText(
              <String?>[o.courier, o.tracking].whereType<String>().join(' · '),
            ),
          ),
        if (o.sellerNote != null) box(l10n.shopMakerNote, Text(o.sellerNote!)),
        box(
          l10n.shopFromMaker(o.sellerName),
          Column(
            children: <Widget>[
              for (final OrderLine l in o.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: InkWell(
                          onTap: () =>
                              context.push(AppRoutes.productItem(l.productId)),
                          child: Text(
                            '${l.name} × ${localDigits(l.qty, locale)}',
                          ),
                        ),
                      ),
                      Text(rupees(l.total, locale)),
                    ],
                  ),
                ),
              const Divider(),
              TotalsTable(
                itemsTotal: o.itemsTotal,
                shipping: o.shipping,
                total: o.total,
              ),
            ],
          ),
        ),
        box(
          l10n.shopStepPayment,
          Text(
            '${methodLabel(l10n, o.method)} · ${paymentLabel(l10n, o)}'
            '${o.utr == null ? '' : '\nUTR ${o.utr}'}',
          ),
        ),
        box(
          l10n.shopDeliverTo,
          Text('${o.address.name}\n${o.address.oneLine}\n${o.address.phone}'),
        ),
        if (o.note != null) box(l10n.shopYourNote, Text(o.note!)),
        Text(
          '${o.shortId} · ${l10n.shopPlacedOn(orderDate(o.createdAt, locale))}',
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.md),
        MeetMakerCard(artisanId: o.sellerId),
        if (o.canCancel) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => _cancel(context, ref),
            icon: const Icon(Icons.cancel_outlined),
            label: Text(l10n.shopCancel),
          ),
        ],
      ],
    );
  }
}

class _PlacedBanner extends StatelessWidget {
  const _PlacedBanner({required this.sellerName});

  final String sellerName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.kairi, height: 10),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.celebration_outlined,
                  color: AppColors.gold,
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.shopOrderPlacedTitle,
                        style: AppTextStyles.heritageH3.copyWith(
                          color: AppColors.warmWhite,
                        ),
                      ),
                      Text(
                        l10n.shopOrderPlacedBody(sellerName),
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.lightGold,
                        ),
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

/// Placed → confirmed → packed → shipped → delivered, as a beaded string.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int now = orderSteps.indexOf(status);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < orderSteps.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    width: 36,
                    child: Column(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: i <= now
                              ? (i == now ? AppColors.maroon : AppColors.green)
                              : AppColors.border,
                          child: Icon(
                            i < now ? Icons.check : statusIcon(orderSteps[i]),
                            size: 18,
                            color: AppColors.warmWhite,
                          ),
                        ),
                        if (i < orderSteps.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              color: i < now
                                  ? AppColors.green
                                  : AppColors.border,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 14),
                      child: Text(
                        statusLabel(l10n, orderSteps[i]),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: i == now ? FontWeight.w700 : null,
                          color: i <= now
                              ? AppColors.deepBrown
                              : AppColors.mutedBrown,
                        ),
                      ),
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

/// Pay the maker by UPI: open the UPI app or copy the ID, then give the
/// reference number so the maker can match the payment.
class _UpiPayCard extends ConsumerStatefulWidget {
  const _UpiPayCard({required this.order});

  final ShopOrder order;

  @override
  ConsumerState<_UpiPayCard> createState() => _UpiPayCardState();
}

class _UpiPayCardState extends ConsumerState<_UpiPayCard> {
  final TextEditingController _utr = TextEditingController();
  bool _bad = false;
  bool _busy = false;

  @override
  void dispose() {
    _utr.dispose();
    super.dispose();
  }

  Future<void> _open(String upi) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ShopOrder o = widget.order;
    bool ok = false;
    try {
      ok = await launchUrl(
        upiPayUri(
          upiId: upi,
          payee: o.sellerName,
          amount: o.total,
          orderRef: o.shortId,
        ),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shopNoUpiApp)));
    }
  }

  Future<void> _claim() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String utr = _utr.text.replaceAll(' ', '');
    if (!utrRe.hasMatch(utr)) {
      setState(() => _bad = true);
      return;
    }
    setState(() {
      _bad = false;
      _busy = true;
    });
    try {
      await ref.read(shopRepositoryProvider).claimPaid(widget.order.id, utr);
      ref
        ..invalidate(orderProvider(widget.order.id))
        ..invalidate(myOrdersProvider);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shopActionFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ShopOrder o = widget.order;
    final ArtisanItem? seller = ref
        .watch(artisanItemProvider(o.sellerId))
        .asData
        ?.value;
    final String? upi = sellerUpi(seller);
    final bool claimed = o.payment == PaymentState.claimed;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.ajrakh, height: 10),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: claimed
                ? Row(
                    children: <Widget>[
                      const Icon(Icons.hourglass_top, color: AppColors.blue),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.shopPaymentClaimed,
                              style: AppTextStyles.title,
                            ),
                            Text(
                              l10n.shopClaimedBody,
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l10n.shopPayNowTitle(rupees(o.total, locale)),
                        style: AppTextStyles.heritageH3.copyWith(
                          color: AppColors.maroon,
                        ),
                      ),
                      Text(
                        l10n.shopPayNowBody(o.sellerName),
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (upi == null)
                        Text(
                          l10n.shopUpiMissing,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.error,
                          ),
                        )
                      else ...<Widget>[
                        SelectableText(
                          upi,
                          style: AppTextStyles.title.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            FilledButton.icon(
                              onPressed: () => _open(upi),
                              icon: const Icon(Icons.open_in_new),
                              label: Text(l10n.shopOpenUpi),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final ScaffoldMessengerState m =
                                    ScaffoldMessenger.of(context);
                                await Clipboard.setData(
                                  ClipboardData(text: upi),
                                );
                                m.showSnackBar(
                                  SnackBar(content: Text(l10n.shopCopied)),
                                );
                              },
                              icon: const Icon(Icons.copy),
                              label: Text(l10n.shopCopyUpi),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _utr,
                        maxLength: 30,
                        decoration: InputDecoration(
                          labelText: l10n.shopUtr,
                          hintText: l10n.shopUtrHint,
                          errorText: _bad ? l10n.shopUtrBad : null,
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FilledButton.tonal(
                        onPressed: _busy ? null : _claim,
                        child: Text(l10n.shopIPaid),
                      ),
                    ],
                  ),
          ),
        ],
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
