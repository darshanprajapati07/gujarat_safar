import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/local_product_info.dart';
import '../../../models/region.dart';
import '../../events/application/events_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../food/domain/food.dart';
import '../../food/presentation/food_widgets.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/local_products_providers.dart';
import '../domain/local_products.dart';
import 'lp_art.dart';
import 'lp_presentation.dart';
import 'lp_widgets.dart';
import '../../shop/presentation/shop_widgets.dart' show CartButton;

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → Local products: a village haat in the morning, search, the
/// GI-registered products, a product a day, what is made by kind, region
/// by region, what is in season, tastes to carry home, how to tell the
/// real thing, a quiz and Suggest.
class LocalProductsScreen extends ConsumerStatefulWidget {
  const LocalProductsScreen({super.key});

  @override
  ConsumerState<LocalProductsScreen> createState() =>
      _LocalProductsScreenState();
}

class _LocalProductsScreenState extends ConsumerState<LocalProductsScreen> {
  Region? _region;
  int _dayShift = 0;
  int _spotShift = 0;

  Future<void> _refresh() async {
    ref.invalidate(localProductsProvider);
    await ref.read(localProductsProvider.future).catchError((_) => <LpEntry>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<LpEntry>> async = ref.watch(localProductsProvider);
    final List<LpEntry>? all = async.value;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(localProductsProvider),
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
        title: Text(CultureCategory.localProducts.label(l10n)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.lpAll,
            icon: const Icon(Icons.search),
            onPressed: () => context.push(AppRoutes.localProductsList()),
          ),
          IconButton(
            tooltip: l10n.shopTitle,
            icon: const Icon(Icons.storefront_outlined),
            onPressed: () => context.push(AppRoutes.shop),
          ),
          const CartButton(),
        ],
      ),
      body: body,
    );
  }

  Widget _section(String title, {String? body, VoidCallback? onAll}) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSSectionHeader(
            title: title,
            actionLabel: onAll == null ? null : l10n.herSeeAll,
            onAction: onAll,
          ),
          if (body != null)
            Text(
              body,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(List<LpEntry> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime today = ref.watch(todayProvider);
    final List<LpEntry> gi = giProducts(all);
    final List<LpEntry> seasonal = inSeason(all, today.month);
    final List<LpLine> spots = allSpotTips(all);
    final List<LpLine> facts = allFacts(all);
    final List<Region> regions = <Region>[
      for (final Region r in Region.values)
        if (inRegion(all, r).isNotEmpty) r,
    ];
    final Region? region = _region ?? regions.firstOrNull;
    final List<Food> tastes =
        ref.watch(takeHomeFoodsProvider).value ?? const <Food>[];
    final LpEntry? ofDay = all.isEmpty
        ? null
        : all[(ofTheDay(all.length, today) + _dayShift) % all.length];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          count: all.length,
          gi: gi.length,
          onQuiz: !canTownQuiz(all)
              ? null
              : () => context.push(AppRoutes.localProductsQuiz),
        ),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.localProducts.icon,
              title: l10n.lpEmptyTitle,
              message: l10n.lpEmptyBody,
            ),
          )
        else ...<Widget>[
          if (gi.isNotEmpty) ...<Widget>[
            _section(
              l10n.lpGiTitle,
              body: l10n.lpGiBody,
              onAll: () =>
                  context.push(AppRoutes.localProductsList(giOnly: true)),
            ),
            SizedBox(
              height:
                  186 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: _side,
                itemCount: gi.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int i) =>
                    _GiCard(entry: gi[i]),
              ),
            ),
          ],
          if (ofDay != null)
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: _OfTheDay(
                entry: ofDay,
                onNext: all.length < 2
                    ? null
                    : () => setState(() => _dayShift++),
              ),
            ),
          _section(l10n.lpKindsTitle, body: l10n.lpKindsBody),
          Padding(
            padding: _side,
            child: _KindGrid(all: all),
          ),
          if (region != null) ...<Widget>[
            _section(l10n.lpRegionsTitle, body: l10n.lpRegionsBody),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: _side,
              child: Row(
                children: <Widget>[
                  for (final Region r in regions)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(
                          '${r.label(l10n)} · ${localDigits(inRegion(all, r).length, Localizations.localeOf(context))}',
                        ),
                        selected: r == region,
                        onSelected: (_) => setState(() => _region = r),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            LpShelf(entries: inRegion(all, region), padding: _side),
          ],
          if (seasonal.isNotEmpty) ...<Widget>[
            _section(
              l10n.lpSeasonTitle(monthShort(l10n, today.month)),
              body: l10n.lpSeasonBody,
            ),
            LpShelf(entries: seasonal, padding: _side),
          ],
          if (spots.isNotEmpty)
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: _SpotCard(
                line:
                    spots[(ofTheDay(spots.length, today) + _spotShift) %
                        spots.length],
                onNext: spots.length < 2
                    ? null
                    : () => setState(() => _spotShift++),
              ),
            ),
          if (tastes.isNotEmpty) ...<Widget>[
            _section(l10n.lpTastesTitle, body: l10n.lpTastesBody),
            SizedBox(
              height:
                  244 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: _side,
                itemCount: tastes.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                // A horizontal list gives no width of its own: fix it here,
                // or the card cannot be laid out and the page stops drawing.
                itemBuilder: (BuildContext context, int i) => SizedBox(
                  width: 150,
                  child: FoodCard(food: tastes[i], width: 150, showType: false),
                ),
              ),
            ),
          ],
          if (facts.isNotEmpty)
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: _FactStrip(line: facts[ofTheDay(facts.length, today)]),
            ),
          if (canTownQuiz(all))
            Padding(
              padding: _side.copyWith(top: AppSpacing.xl),
              child: const _QuizCard(),
            ),
        ],
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
            AppSpacing.screenHorizontal,
            0,
          ),
          child: _SuggestCard(),
        ),
      ],
    );
  }
}

/// The haat in the morning, a toran over it, and search.
class _Hero extends StatelessWidget {
  const _Hero({required this.count, required this.gi, this.onQuiz});

  final int count;
  final int gi;
  final VoidCallback? onQuiz;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (count > 0) l10n.lpStatProducts(count),
      if (gi > 0) l10n.lpStatGi(gi),
    ].join(' · ');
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
        color: const Color(0xFF1F3463),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 220,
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
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.lpHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.lpHeroBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.85),
                  ),
                ),
                if (counts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    counts,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.gold,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Material(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(28),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () =>
                        context.push(AppRoutes.localProductsList(search: true)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.search, color: AppColors.maroon),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.lpSearchHint,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    if (count > 0)
                      _HeroButton(
                        icon: Icons.format_list_bulleted_rounded,
                        label: l10n.lpAll,
                        onTap: () =>
                            context.push(AppRoutes.localProductsList()),
                      ),
                    _HeroButton(
                      icon: Icons.storefront_outlined,
                      label: l10n.shopTitle,
                      onTap: () => context.push(AppRoutes.shop),
                    ),
                    if (onQuiz != null)
                      _HeroButton(
                        icon: Icons.quiz_outlined,
                        label: l10n.lpQuizTitle,
                        onTap: onQuiz!,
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

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.gold,
      foregroundColor: const Color(0xFF1F3463),
    ),
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label),
  );
}

/// A GI product, large: its seal, name, where from and the year.
class _GiCard extends StatelessWidget {
  const _GiCard({required this.entry});

  final LpEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = lpInk(entry);
    final String? line = lpLine(entry, locale);
    return SizedBox(
      width: 270,
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.gold, width: 1.5),
        ),
        child: InkWell(
          onTap: () => openProduct(context, entry.id),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color.lerp(ink, Colors.white, 0.1)!,
                  Color.lerp(ink, Colors.black, 0.45)!,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.warmWhite.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GSLpMotif(motif: lpMotif(entry), ink: ink, size: 60),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        GiSeal(number: entry.info.giNo!),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          entry.title.resolve(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.heritageH3.copyWith(
                            color: AppColors.warmWhite,
                            height: 1.25,
                          ),
                        ),
                        if (line != null)
                          Text(
                            line,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.warmWhite.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                        const Spacer(),
                        if (entry.info.giYear case final int y)
                          Text(
                            l10n.lpGiSince(localDigits(y, locale)),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w700,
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
      ),
    );
  }
}

/// "From the haat today": one product, its first lines, and another on a
/// tap.
class _OfTheDay extends StatelessWidget {
  const _OfTheDay({required this.entry, this.onNext});

  final LpEntry entry;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = lpInk(entry);
    final String about = entry.item.about?.resolve(locale) ?? '';
    final String line = lpLine(entry, locale) ?? '';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Column(
          key: ValueKey<String>(entry.id),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.wb_sunny_outlined,
                  color: AppColors.terracotta,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(l10n.lpDayTitle, style: AppTextStyles.heritageH3),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GSLpMotif(motif: lpMotif(entry), ink: ink, size: 64),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.title.resolve(locale),
                        style: AppTextStyles.title.copyWith(color: ink),
                      ),
                      if (line.isNotEmpty)
                        Text(
                          line,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      if (about.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xxs),
                          child: Text(
                            about,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                FilledButton.tonal(
                  onPressed: () => openProduct(context, entry.id),
                  child: Text(l10n.lpReadMore),
                ),
                if (onNext != null)
                  TextButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.lpAnother),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A tile for each kind of product, with how many there are.
class _KindGrid extends StatelessWidget {
  const _KindGrid({required this.all});

  final List<LpEntry> all;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<LpKind> kinds = kindsPresent(all);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double scale = MediaQuery.textScalerOf(context).scale(1);
        final int cols = c.maxWidth / scale > 360 ? 3 : 2;
        final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final LpKind k in kinds)
              SizedBox(
                width: w,
                child: Material(
                  color: Color.lerp(k.colour, Colors.white, 0.9),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.cardBorder,
                    side: BorderSide(color: k.colour.withValues(alpha: 0.3)),
                  ),
                  child: InkWell(
                    borderRadius: AppRadius.cardBorder,
                    onTap: () =>
                        context.push(AppRoutes.localProductsList(kind: k)),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: <Widget>[
                          GSLpMotif(motif: k.motif, ink: k.colour, size: 40),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            k.label(l10n),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            localDigits(ofKind(all, k).length, locale),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// "How to tell the real one": a tip, the product it is for, another on a
/// tap. Framed like a magnifying glass on cloth.
class _SpotCard extends StatelessWidget {
  const _SpotCard({required this.line, this.onNext});

  final LpLine line;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = lpInk(line.product);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: ink.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.ajrakh, height: 10),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.zoom_in_rounded, color: ink),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        l10n.lpSpotTitle,
                        style: AppTextStyles.heritageH3,
                      ),
                    ),
                  ],
                ),
                Text(
                  l10n.lpSpotBody,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    line.text.resolve(locale),
                    key: ValueKey<String>(line.text.gu),
                    style: AppTextStyles.bodyLarge,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    ActionChip(
                      avatar: GSLpMotif(
                        motif: lpMotif(line.product),
                        ink: ink,
                        size: 20,
                      ),
                      label: Text(line.product.title.resolve(locale)),
                      onPressed: () => openProduct(context, line.product.id),
                    ),
                    if (onNext != null)
                      TextButton.icon(
                        onPressed: onNext,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.lpAnother),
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

/// "Did you know?": a fact, in a mirror-work frame.
class _FactStrip extends StatelessWidget {
  const _FactStrip({required this.line});

  final LpLine line;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Material(
      color: AppColors.lightMaroon,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: AppColors.maroon.withValues(alpha: 0.25)),
      ),
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => openProduct(context, line.product.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const GSLpMotif(
                motif: LpMotif.mirror,
                ink: AppColors.maroon,
                size: 40,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.herDidYouKnow,
                      style: AppTextStyles.heritageH3.copyWith(
                        color: AppColors.maroon,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(line.text.resolve(locale), style: AppTextStyles.body),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      line.product.title.resolve(locale),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.maroon,
                        fontWeight: FontWeight.w700,
                      ),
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

class _QuizCard extends StatelessWidget {
  const _QuizCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: LinearGradient(
          colors: <Color>[Color(0xFF1F3463), Color(0xFFA8322D)],
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.storefront, color: AppColors.warmWhite, size: 40),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.lpQuizTitle,
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.warmWhite,
                  ),
                ),
                Text(
                  l10n.lpQuizBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.warmWhite,
              foregroundColor: const Color(0xFF1F3463),
            ),
            onPressed: () => context.push(AppRoutes.localProductsQuiz),
            child: Text(l10n.herQuizStart),
          ),
        ],
      ),
    );
  }
}

class _SuggestCard extends StatelessWidget {
  const _SuggestCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightMaroon,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.lpSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.lpSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.herSuggestButton),
          ),
        ],
      ),
    );
  }
}
