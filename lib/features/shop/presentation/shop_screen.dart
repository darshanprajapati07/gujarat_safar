import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/local_product_info.dart';
import '../../../models/product_item.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../local_products/application/local_products_providers.dart';
import '../../local_products/domain/local_products.dart';
import '../../local_products/presentation/lp_art.dart';
import '../../local_products/presentation/lp_presentation.dart';
import '../../local_products/presentation/lp_widgets.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/shop_providers.dart';
import '../domain/bazaar.dart';
import 'shop_widgets.dart';

/// The Haat bazaar: every item makers sell through the app, with search,
/// shopping by craft, sorting and filters. A craft's page links here with
/// [craftId] to open on that craft's items.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key, this.craftId});

  final String? craftId;

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  late BazaarFilter _f = BazaarFilter(craftId: widget.craftId);
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(shopListingsProvider);
    await ref.read(shopListingsProvider.future);
  }

  void _set(BazaarFilter f) => setState(() => _f = f);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<ProductItem>> async = ref.watch(shopListingsProvider);
    final List<LpEntry> lp =
        ref.watch(localProductsProvider).value ?? const <LpEntry>[];
    final Map<String, LpEntry> crafts = <String, LpEntry>{
      for (final LpEntry e in lp) e.id: e,
    };
    final List<ProductItem>? all = async.value;
    final Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: GSEmptyState(
            icon: Icons.cloud_off_outlined,
            title: l10n.homeLoadError,
            action: OutlinedButton(
              onPressed: () => ref.invalidate(shopListingsProvider),
              child: Text(l10n.homeRetry),
            ),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      body = GSKiteRefresh(onRefresh: _refresh, child: _page(all, crafts, lp));
    }
    // The textile background and the cream scaffold keep the page light;
    // a transparent scaffold on a pushed route showed black.
    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: AppColors.darkMaroon,
          foregroundColor: AppColors.warmWhite,
          iconTheme: const IconThemeData(color: AppColors.warmWhite),
          title: Text(
            l10n.bzTitle,
            style: AppTextStyles.heritageH3.copyWith(
              color: AppColors.warmWhite,
            ),
          ),
          actions: <Widget>[
            IconButton(
              tooltip: l10n.shopOrdersTitle,
              color: AppColors.warmWhite,
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: () => context.push(AppRoutes.orders),
            ),
            const CartButton(color: AppColors.warmWhite),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    0,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xs,
                  ),
                  child: SizedBox(
                    height: 48,
                    child: TextField(
                      controller: _search,
                      onChanged: (String v) => _set(_f.copyWith(query: v)),
                      textInputAction: TextInputAction.search,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.deepBrown,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.warmWhite,
                        contentPadding: EdgeInsets.zero,
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.mutedBrown,
                        ),
                        suffixIcon: _f.query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: MaterialLocalizations.of(context)
                                    .deleteButtonTooltip,
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _search.clear();
                                  _set(_f.copyWith(query: ''));
                                },
                              ),
                        hintText: l10n.shopSearchHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
                const GSCraftBand(pattern: CraftPattern.bandhani, height: 6),
              ],
            ),
          ),
        ),
        body: body,
      ),
    );
  }

  Widget _page(
    List<ProductItem> all,
    Map<String, LpEntry> crafts,
    List<LpEntry> lp,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<ProductItem> priced = <ProductItem>[
      for (final ProductItem p in all)
        if (p.priceInr != null) p,
    ];
    final List<ProductItem> shown = applyBazaar(priced, _f, crafts);
    final Map<LpKind, int> perKind = countByKind(priced, crafts);
    final List<LpKind> kinds = <LpKind>[
      for (final LpKind k in LpKind.values)
        if (lp.any((LpEntry e) => e.kind == k)) k,
    ];
    final LpEntry? craft = _f.craftId == null ? null : crafts[_f.craftId];
    final double width = MediaQuery.sizeOf(context).width;
    final int columns = width > 900 ? 4 : (width > 600 ? 3 : 2);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final bool narrowed =
        _f.query.isNotEmpty || _f.kind != null || _f.craftId != null;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        if (!narrowed) SliverToBoxAdapter(child: _Banner()),
        const SliverToBoxAdapter(child: _Promises()),
        if (kinds.isNotEmpty) ...<Widget>[
          _heading(l10n.bzByCraft),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 112 * scale.clamp(1, 1.6),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                itemCount: kinds.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (BuildContext context, int i) {
                  final LpKind k = kinds[i];
                  final LpEntry sample = lp.firstWhere(
                    (LpEntry e) => e.kind == k,
                  );
                  return _KindChip(
                    label: k.label(l10n),
                    count: perKind[k] ?? 0,
                    colour: k.colour,
                    motif: lpMotif(sample),
                    selected: _f.kind == k,
                    onTap: () => _set(
                      _f.kind == k
                          ? _f.copyWith(clearKind: true)
                          : _f.copyWith(kind: k, clearCraft: true),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
        if (priced.isNotEmpty)
          SliverPersistentHeader(
            pinned: true,
            delegate: _ToolbarDelegate(
              height: 52 * scale.clamp(1, 1.5),
              child: _Toolbar(
                count: shown.length,
                filter: _f,
                onSort: _openSort,
                onFilter: () => _openFilter(priced, crafts),
              ),
            ),
          ),
        if (craft != null || _f.kind != null || _f.sheetCount > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: <Widget>[
                  if (craft != null)
                    InputChip(
                      label: Text(craft.title.resolve(locale)),
                      onDeleted: () => _set(_f.copyWith(clearCraft: true)),
                    ),
                  if (_f.kind != null)
                    InputChip(
                      label: Text(_f.kind!.label(l10n)),
                      onDeleted: () => _set(_f.copyWith(clearKind: true)),
                    ),
                  if (_f.minPrice != null || _f.maxPrice != null)
                    InputChip(
                      label: Text(
                        '${rupees(_f.minPrice ?? 0, locale)} – ${_f.maxPrice == null ? '' : rupees(_f.maxPrice!, locale)}',
                      ),
                      onDeleted: () => _set(_f.copyWith(clearPrice: true)),
                    ),
                  for (final Region r in _f.regions)
                    InputChip(
                      label: Text(r.label(l10n)),
                      onDeleted: () => _set(
                        _f.copyWith(
                          regions: <Region>{..._f.regions}..remove(r),
                        ),
                      ),
                    ),
                  if (_f.inStockOnly)
                    InputChip(
                      label: Text(l10n.bzInStock),
                      onDeleted: () => _set(_f.copyWith(inStockOnly: false)),
                    ),
                  if (_f.giOnly)
                    InputChip(
                      label: Text(l10n.bzGiOnly),
                      onDeleted: () => _set(_f.copyWith(giOnly: false)),
                    ),
                ],
              ),
            ),
          ),
        if (priced.isEmpty)
          SliverToBoxAdapter(
            child: _Stalls(
              onCrafts: () => context.push(
                AppRoutes.exploreCategory(CultureCategory.localProducts),
              ),
            ),
          )
        else if (shown.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: GSEmptyState(
                icon: Icons.search_off,
                title: _f.kind != null && (perKind[_f.kind] ?? 0) == 0
                    ? l10n.bzKindEmpty
                    : l10n.shopNoMatch,
                action: OutlinedButton(
                  onPressed: () {
                    _search.clear();
                    _set(const BazaarFilter());
                  },
                  child: Text(l10n.bzClear),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.sm,
              AppSpacing.screenHorizontal,
              0,
            ),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisExtent: 300 * scale.clamp(1, 1.8),
              ),
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int i) => ListingCard(product: shown[i]),
                childCount: shown.length,
              ),
            ),
          ),
        if (lp.isNotEmpty) ...<Widget>[
          _heading(
            l10n.bzCraftsBehind,
            onAll: () => context.push(
              AppRoutes.exploreCategory(CultureCategory.localProducts),
            ),
          ),
          SliverToBoxAdapter(
            child: LpShelf(
              entries: <LpEntry>[
                for (final LpEntry e in lp)
                  if (_f.kind == null || e.kind == _f.kind) e,
              ].take(12).toList(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SellHereCard()),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }

  Widget _heading(String text, {VoidCallback? onAll}) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        child: Row(
          children: <Widget>[
            const Icon(
              Icons.local_fire_department,
              color: AppColors.terracotta,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(text, style: AppTextStyles.heritageH3),
              ),
            ),
            if (onAll != null)
              TextButton(onPressed: onAll, child: Text(l10n.bzSeeAll)),
          ],
        ),
      ),
    );
  }

  Future<void> _openSort() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BazaarSort? picked = await showModalBottomSheet<BazaarSort>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.warmWhite,
      builder: (BuildContext sheet) => SafeArea(
        child: RadioGroup<BazaarSort>(
          groupValue: _f.sort,
          onChanged: (BazaarSort? v) => Navigator.of(sheet).pop(v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.bzSort, style: AppTextStyles.heritageH3),
                ),
              ),
              for (final (BazaarSort s, String t) in <(BazaarSort, String)>[
                (BazaarSort.relevance, l10n.bzSortRelevance),
                (BazaarSort.priceLow, l10n.bzSortLow),
                (BazaarSort.priceHigh, l10n.bzSortHigh),
                (BazaarSort.name, l10n.bzSortName),
              ])
                RadioListTile<BazaarSort>(value: s, title: Text(t)),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (picked != null) _set(_f.copyWith(sort: picked));
  }

  Future<void> _openFilter(
    List<ProductItem> priced,
    Map<String, LpEntry> crafts,
  ) async {
    final BazaarFilter? next = await showModalBottomSheet<BazaarFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.warmWhite,
      builder: (BuildContext sheet) =>
          _FilterSheet(start: _f, items: priced, crafts: crafts),
    );
    if (next != null) _set(next);
  }
}

/// The top of the bazaar: a haat in the morning under a toran.
class _Banner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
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
            height: 140,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSHaatScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 22),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.patola, height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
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
                  style: AppTextStyles.bodySmall.copyWith(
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

/// Four promises, as small brass tags.
class _Promises extends StatelessWidget {
  const _Promises();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(IconData, String)> tags = <(IconData, String)>[
      (Icons.handshake_outlined, l10n.bzPromise1),
      (Icons.qr_code_2, l10n.bzPromise2),
      (Icons.payments_outlined, l10n.bzPromise3),
      (Icons.volunteer_activism_outlined, l10n.bzPromise4),
    ];
    return SizedBox(
      height: 46 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          0,
        ),
        itemCount: tags.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (BuildContext context, int i) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.lightGold,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.gold),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(tags[i].$1, size: 16, color: AppColors.green),
              const SizedBox(width: 6),
              Text(
                tags[i].$2,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.deepBrown,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A craft kind in the category rail: its motif in a round brass frame.
class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.label,
    required this.count,
    required this.colour,
    required this.motif,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color colour;
  final LpMotif motif;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.small),
        onTap: onTap,
        child: SizedBox(
          width: 82,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 4),
              Badge(
                isLabelVisible: count > 0,
                label: Text(localDigits(count, locale)),
                backgroundColor: AppColors.green,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(colour, Colors.white, 0.86),
                    border: Border.all(
                      color: selected ? AppColors.maroon : AppColors.gold,
                      width: selected ? 3 : 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: GSLpMotif(motif: motif, ink: colour, size: 40),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: selected ? AppColors.maroon : AppColors.deepBrown,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarDelegate extends SliverPersistentHeaderDelegate {
  _ToolbarDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) =>
      SizedBox(height: height, child: child);

  @override
  bool shouldRebuild(_ToolbarDelegate old) => true;
}

/// Count, Sort and Filter, kept at the top while the grid scrolls.
class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.count,
    required this.filter,
    required this.onSort,
    required this.onFilter,
  });

  final int count;
  final BazaarFilter filter;
  final VoidCallback onSort;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int n = filter.sheetCount;
    return Material(
      color: AppColors.warmWhite,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.bzItems(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton.icon(
              onPressed: onSort,
              icon: const Icon(Icons.swap_vert),
              label: Text(l10n.bzSort),
            ),
            TextButton.icon(
              onPressed: onFilter,
              icon: Badge(
                isLabelVisible: n > 0,
                label: Text('$n'),
                child: const Icon(Icons.tune),
              ),
              label: Text(l10n.bzFilter),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.start,
    required this.items,
    required this.crafts,
  });

  final BazaarFilter start;
  final List<ProductItem> items;
  final Map<String, LpEntry> crafts;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late BazaarFilter _f = widget.start;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<int> prices = <int>[
      for (final ProductItem p in widget.items) p.priceInr!,
    ];
    final int lo = prices.isEmpty ? 0 : prices.reduce(math.min);
    final int hi = prices.isEmpty ? 0 : prices.reduce(math.max);
    final Set<Region> regions = <Region>{
      for (final ProductItem p in widget.items)
        if (craftOf(p, widget.crafts)?.region case final Region r) r,
    };
    final int count = applyBazaar(widget.items, _f, widget.crafts).length;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(l10n.bzFilter, style: AppTextStyles.heritageH3),
                ),
                TextButton(
                  onPressed: () => setState(() => _f = _f.clearSheet()),
                  child: Text(l10n.bzClear),
                ),
              ],
            ),
            if (hi > lo) ...<Widget>[
              Text(l10n.bzPrice, style: AppTextStyles.title),
              RangeSlider(
                min: lo.toDouble(),
                max: hi.toDouble(),
                values: RangeValues(
                  (_f.minPrice ?? lo).clamp(lo, hi).toDouble(),
                  (_f.maxPrice ?? hi).clamp(lo, hi).toDouble(),
                ),
                labels: RangeLabels(
                  rupees(_f.minPrice ?? lo, locale),
                  rupees(_f.maxPrice ?? hi, locale),
                ),
                divisions: math.min(50, hi - lo),
                onChanged: (RangeValues v) => setState(() {
                  final int a = v.start.round();
                  final int b = v.end.round();
                  _f = _f.withPrice(a <= lo ? null : a, b >= hi ? null : b);
                }),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(rupees(_f.minPrice ?? lo, locale)),
                  Text(rupees(_f.maxPrice ?? hi, locale)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (regions.isNotEmpty) ...<Widget>[
              Text(l10n.bzRegion, style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: <Widget>[
                  for (final Region r in Region.values)
                    if (regions.contains(r))
                      FilterChip(
                        label: Text(r.label(l10n)),
                        selected: _f.regions.contains(r),
                        onSelected: (bool on) => setState(() {
                          final Set<Region> next = <Region>{..._f.regions};
                          on ? next.add(r) : next.remove(r);
                          _f = _f.copyWith(regions: next);
                        }),
                      ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.bzInStock),
              value: _f.inStockOnly,
              onChanged: (bool v) =>
                  setState(() => _f = _f.copyWith(inStockOnly: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.bzGiOnly),
              value: _f.giOnly,
              onChanged: (bool v) =>
                  setState(() => _f = _f.copyWith(giOnly: v)),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_f),
              child: Text('${l10n.bzApply} · ${l10n.bzItems(count)}'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Until the first maker joins: say so plainly, and where to go meanwhile.
class _Stalls extends StatelessWidget {
  const _Stalls({required this.onCrafts});

  final VoidCallback onCrafts;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.lg,
        AppSpacing.screenHorizontal,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Icon(
            Icons.storefront_outlined,
            size: 40,
            color: AppColors.maroon,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.bzStallsTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.heritageH3,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.bzStallsBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: OutlinedButton.icon(
              onPressed: onCrafts,
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(l10n.shopSeeCrafts),
            ),
          ),
        ],
      ),
    );
  }
}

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
