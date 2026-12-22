import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/artisan_item.dart';
import '../../auth/application/auth_controller.dart';
import '../../festivals/presentation/festival_presentation.dart'
    show localDigits;
import '../data/sample_shop.dart';
import '../application/shop_providers.dart';
import '../domain/shop.dart';
import 'address_form.dart';
import 'cart_screen.dart' show TotalsTable;
import 'shop_widgets.dart';

/// The maker's UPI ID, when they agreed to share it and are published.
String? sellerUpi(ArtisanItem? a) {
  if (a == null ||
      !ContentPolicy.canShowContact(a.status, consent: a.contactConsent)) {
    return null;
  }
  final String? upi = a.contact?.upi?.trim();
  return (upi != null && upiRe.hasMatch(upi)) ? upi : null;
}

/// Ways this maker can be paid, in the order they are offered.
List<PaymentMethod> paymentMethodsFor(ArtisanItem? a) => <PaymentMethod>[
  if (sellerUpi(a) != null) PaymentMethod.upi,
  if (a?.acceptsCod ?? false) PaymentMethod.cod,
  if (razorpayEnabled) PaymentMethod.razorpay,
];

/// One maker's order: address, payment, review, place.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.sellerId});

  final String sellerId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  int _step = 0;
  Address? _address;
  PaymentMethod? _method;
  final TextEditingController _note = TextEditingController();
  bool _placing = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _newAddress({Address? old}) async {
    final User? user = ref.read(currentUserProvider);
    final Address? a = await showAddressForm(
      context,
      initial: old,
      name: user?.displayName,
    );
    if (a == null) return;
    await ref.read(addressBookProvider.notifier).put(a, old: old);
    setState(() => _address = a);
  }

  Future<void> _place(CartGroup group) async {
    final User? user = ref.read(currentUserProvider);
    final Address? address = _address;
    final PaymentMethod? method = _method;
    if (user == null || address == null || method == null) return;
    // Never send a sample item to the database.
    if (group.items.any((CartItem i) => isSampleId(i.product.id))) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _placing = true;
      _error = null;
    });
    try {
      final String id = await ref
          .read(shopRepositoryProvider)
          .place(
            orderJson(
              uid: user.uid,
              group: group,
              address: address,
              method: method,
              note: _note.text,
              lang: lang,
            ),
          );
      await ref
          .read(cartProvider.notifier)
          .removeAll(group.items.map((CartItem i) => i.product.id));
      ref.invalidate(myOrdersProvider);
      if (!mounted) return;
      context.pushReplacement(AppRoutes.orderItem(id, placed: true));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _placing = false;
        _error = l10n.shopPlaceFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final AsyncValue<List<CartGroup>> async = ref.watch(cartGroupsProvider);
    final CartGroup? group = async.value
        ?.where((CartGroup g) => g.sellerId == widget.sellerId)
        .firstOrNull;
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
    } else if (async.value == null && !async.hasError) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else if (group == null) {
      body = _scrollCenter(
        GSEmptyState(
          icon: Icons.shopping_bag_outlined,
          title: l10n.shopCartEmptyTitle,
          action: FilledButton(
            onPressed: () => context.pushReplacement(AppRoutes.cart),
            child: Text(l10n.shopGoToCart),
          ),
        ),
      );
    } else {
      body = _flow(group);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopCheckoutTitle)),
      body: body,
    );
  }

  Widget _flow(CartGroup group) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Address> book = ref.watch(addressBookProvider);
    _address ??= book.firstOrNull;
    if (_address != null && !book.contains(_address)) {
      _address = book.firstOrNull;
    }
    final List<PaymentMethod> methods = paymentMethodsFor(group.seller);
    if (_method == null || !methods.contains(_method)) {
      _method = methods.firstOrNull;
    }
    final List<String> titles = <String>[
      l10n.shopStepAddress,
      l10n.shopStepPayment,
      l10n.shopStepReview,
    ];
    final bool canNext = switch (_step) {
      0 => _address != null,
      1 => _method != null,
      _ => group.problem == null && !_placing,
    };
    final Widget page = switch (_step) {
      0 => _addressStep(book),
      1 => _paymentStep(group, methods),
      _ => _reviewStep(group),
    };
    return Column(
      children: <Widget>[
        _StepBeads(
          titles: titles,
          current: _step,
          onTap: (int i) {
            if (i < _step) setState(() => _step = i);
          },
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.sm,
              AppSpacing.screenHorizontal,
              AppSpacing.xl,
            ),
            children: <Widget>[
              if (group.sellerId == sampleMakerId)
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.lightGold,
                    borderRadius: BorderRadius.circular(AppRadius.small),
                    border: Border.all(color: AppColors.gold),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.science_outlined,
                        color: AppColors.maroon,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).shopSampleNoOrder,
                          style: AppTextStyles.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              page,
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.warmWhite,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.shopTotal, style: AppTextStyles.caption),
                      PriceTag(amount: group.total),
                    ],
                  ),
                ),
                if (_step < 2)
                  FilledButton(
                    onPressed: canNext ? () => setState(() => _step++) : null,
                    child: Text(l10n.shopNext),
                  )
                else
                  FilledButton.icon(
                    // Sample items go through every step but are never
                    // sent to the database.
                    onPressed: canNext && group.sellerId != sampleMakerId
                        ? () => _place(group)
                        : null,
                    icon: _placing
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _placing
                          ? l10n.shopPlacing
                          : l10n.shopPlaceOrder(
                              rupees(
                                group.total,
                                Localizations.localeOf(context),
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _addressStep(List<Address> book) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return RadioGroup<Address>(
      groupValue: _address,
      onChanged: (Address? a) => setState(() => _address = a),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final Address a in book)
            _Choice(
              selected: a == _address,
              onTap: () => setState(() => _address = a),
              leading: Radio<Address>(value: a),
              title: a.name,
              body: '${a.oneLine}\n${a.phone}',
              trailing: TextButton(
                onPressed: () => _newAddress(old: a),
                child: Text(l10n.shopEdit),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _newAddress,
            icon: const Icon(Icons.add_location_alt_outlined),
            label: Text(l10n.shopAddAddress),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.shopAddressHint,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }

  Widget _paymentStep(CartGroup group, List<PaymentMethod> methods) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (methods.isEmpty) {
      return GSEmptyState(
        icon: Icons.payments_outlined,
        title: l10n.shopPayNone,
      );
    }
    return RadioGroup<PaymentMethod>(
      groupValue: _method,
      onChanged: (PaymentMethod? m) => setState(() => _method = m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final PaymentMethod m in methods)
            _Choice(
              selected: m == _method,
              onTap: () => setState(() => _method = m),
              leading: Radio<PaymentMethod>(value: m),
              icon: m == PaymentMethod.upi
                  ? Icons.qr_code_2
                  : Icons.payments_outlined,
              title: m == PaymentMethod.upi ? l10n.shopPayUpi : l10n.shopPayCod,
              body: m == PaymentMethod.upi
                  ? l10n.shopPayUpiBody
                  : l10n.shopPayCodBody,
            ),
          if (!razorpayEnabled)
            Opacity(
              opacity: 0.55,
              child: _Choice(
                selected: false,
                leading: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.credit_card),
                ),
                title: l10n.shopPayCard,
                body: l10n.shopPayCardSoon,
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _note,
            maxLength: 300,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              labelText: l10n.shopNote,
              hintText: l10n.shopNoteHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewStep(CartGroup group) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Address a = _address!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Box(
          title: l10n.shopFromMaker(
            group.seller?.name.resolve(locale) ?? group.sellerName,
          ),
          child: Column(
            children: <Widget>[
              for (final CartItem i in group.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: <Widget>[
                      ProductThumb(product: i.product, size: 44),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '${i.product.name.resolve(locale)} × ${localDigits(i.qty, locale)}',
                          style: AppTextStyles.body,
                        ),
                      ),
                      Text(rupees(i.lineTotal, locale)),
                    ],
                  ),
                ),
              const Divider(),
              TotalsTable(
                itemsTotal: group.itemsTotal,
                shipping: group.shipping,
                total: group.total,
              ),
            ],
          ),
        ),
        _Box(
          title: l10n.shopDeliverTo,
          onEdit: () => setState(() => _step = 0),
          child: Text('${a.name}\n${a.oneLine}\n${a.phone}'),
        ),
        _Box(
          title: l10n.shopStepPayment,
          onEdit: () => setState(() => _step = 1),
          child: Text(methodLabel(l10n, _method!)),
        ),
        if (_note.text.trim().isNotEmpty)
          _Box(title: l10n.shopYourNote, child: Text(_note.text.trim())),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              _error!,
              style: AppTextStyles.body.copyWith(color: AppColors.error),
            ),
          ),
        Text(
          l10n.shopTerms,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
      ],
    );
  }
}

/// Three diyas in a row: the lit ones are done, the bright one is now.
class _StepBeads extends StatelessWidget {
  const _StepBeads({
    required this.titles,
    required this.current,
    required this.onTap,
  });

  final List<String> titles;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Container(
      color: AppColors.lightGold,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < titles.length; i++) ...<Widget>[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 2,
                  color: i <= current ? AppColors.maroon : AppColors.border,
                ),
              ),
            InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: i < current
                          ? AppColors.green
                          : i == current
                          ? AppColors.maroon
                          : AppColors.border,
                      child: i < current
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: AppColors.warmWhite,
                            )
                          : Text(
                              localDigits(i + 1, locale),
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.warmWhite,
                              ),
                            ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      titles[i],
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: i == current ? FontWeight.w700 : null,
                        color: i == current
                            ? AppColors.maroon
                            : AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.selected,
    required this.leading,
    required this.title,
    required this.body,
    this.onTap,
    this.trailing,
    this.icon,
  });

  final bool selected;
  final Widget leading;
  final String title;
  final String body;
  final VoidCallback? onTap;
  final Widget? trailing;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Material(
      color: selected ? AppColors.lightMaroon : AppColors.warmWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(
          color: selected ? AppColors.maroon : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              leading,
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          if (icon != null) ...<Widget>[
                            Icon(icon, size: 18, color: AppColors.maroon),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(title, style: AppTextStyles.title),
                          ),
                        ],
                      ),
                      Text(
                        body,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ?trailing,
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.title, required this.child, this.onEdit});

  final String title;
  final Widget child;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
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
          Row(
            children: <Widget>[
              Expanded(child: Text(title, style: AppTextStyles.title)),
              if (onEdit != null)
                TextButton(onPressed: onEdit, child: Text(l10n.shopEdit)),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          DefaultTextStyle.merge(style: AppTextStyles.body, child: child),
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
