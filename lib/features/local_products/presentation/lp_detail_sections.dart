import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/local_product_info.dart';
import '../../../models/localized_text.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/local_products_providers.dart';
import '../domain/local_products.dart';
import 'lp_art.dart';
import 'lp_presentation.dart';
import 'lp_widgets.dart';

import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../models/product_item.dart';
import '../../shop/application/shop_providers.dart';
import '../../shop/presentation/shop_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

List<String> _texts(List<LocalizedText> l, Locale locale) => <String>[
  for (final LocalizedText t in l)
    if (t.resolve(locale).trim().isNotEmpty) t.resolve(locale),
];

/// The picture at the top of a product page when there is no photo: its
/// motif on a cloth of its colour, a toran above and its GI seal.
class GSLpHeroArt extends StatelessWidget {
  const GSLpHeroArt({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final LpEntry e = LpEntry(item: item);
    final Color ink = lpInk(e);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 0.9,
              colors: <Color>[
                Color.lerp(ink, Colors.white, 0.88)!,
                Color.lerp(ink, Colors.white, 0.55)!,
              ],
            ),
          ),
        ),
        Center(
          child: GSLpMotif(motif: lpMotif(e), ink: ink, size: 132),
        ),
        const Align(alignment: Alignment.topCenter, child: GSToran(height: 24)),
        const Align(
          alignment: Alignment.bottomCenter,
          child: GSCraftBand(pattern: CraftPattern.bandhani, height: 10),
        ),
        if (e.info.giNo case final int n)
          Positioned(right: 12, bottom: 18, child: GiSeal(number: n)),
      ],
    );
  }
}

/// "At a glance": kind, GI, holder, where, region, makers, age, season.
Widget? lpFacts(BuildContext context, CultureItem item) {
  final LocalProductInfo i = item.localProduct!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  String t(LocalizedText v) => v.resolve(locale);
  final List<(IconData, String, String)> facts = <(IconData, String, String)>[
    if (i.kind case final LpKind k)
      (Icons.category_outlined, l10n.lpFactKind, k.label(l10n)),
    if (i.giNo case final int n)
      (
        Icons.verified_outlined,
        l10n.lpFactGi,
        i.giYear == null
            ? l10n.lpGiNumber(localDigits(n, locale))
            : '${l10n.lpGiNumber(localDigits(n, locale))} · ${localDigits(i.giYear!, locale)}',
      ),
    if (i.giHolder case final LocalizedText h)
      (Icons.groups_outlined, l10n.lpFactHolder, t(h)),
    if (i.town case final LocalizedText c)
      (Icons.place_outlined, l10n.lpFactTown, t(c)),
    if (i.district case final LocalizedText d)
      (Icons.location_city_outlined, l10n.lpFactDistrict, t(d)),
    if (i.region case final r?)
      (Icons.map_outlined, l10n.herFactRegion, r.label(l10n)),
    if (i.makers case final LocalizedText m)
      (Icons.back_hand_outlined, l10n.lpFactMakers, t(m)),
    if (i.since case final LocalizedText s)
      (Icons.history_rounded, l10n.lpFactSince, t(s)),
    if (i.months.isNotEmpty)
      (
        Icons.calendar_month_outlined,
        l10n.lpFactSeason,
        i.months.map((int m) => monthShort(l10n, m)).join(', '),
      ),
  ];
  if (facts.isEmpty) return null;
  final double scale = MediaQuery.textScalerOf(context).scale(1);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _heading(l10n.herFactsTitle),
      const SizedBox(height: AppSpacing.sm),
      LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final int cols = c.maxWidth < 300 * scale ? 1 : 2;
          final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
          return Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final (IconData icon, String name, String value) in facts)
                SizedBox(
                  width: value.length > 24 ? c.maxWidth : w,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.warmWhite,
                      borderRadius: AppRadius.cardBorder,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: MergeSemantics(
                      child: Row(
                        children: <Widget>[
                          Icon(icon, size: 22, color: AppColors.maroon),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  name,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.mutedBrown,
                                  ),
                                ),
                                Text(
                                  value,
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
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
            ],
          );
        },
      ),
    ],
  );
}

/// What it is made of, how, how to tell the real one, its uses, its
/// season, facts, where to buy and what belongs with it.
List<Widget> lpSections(CultureItem item) {
  final LocalProductInfo i = item.localProduct!;
  return <Widget>[
    if (i.materials.isNotEmpty) _Materials(item: item),
    if (i.steps.isNotEmpty) _Steps(item: item),
    if (i.spot.isNotEmpty) _Spot(item: item),
    if (i.uses.isNotEmpty)
      _ListBlock(
        list: i.uses,
        title: (AppLocalizations l) => l.lpUses,
        icon: Icons.checkroom_outlined,
      ),
    if (i.months.isNotEmpty) _Season(item: item),
    if (i.facts.isNotEmpty) _Facts(item: item),
    if (i.buy.isNotEmpty)
      _ListBlock(
        list: i.buy,
        title: (AppLocalizations l) => l.lpBuy,
        icon: Icons.storefront_outlined,
      ),
    _Makers(item: item),
    if (i.links.isNotEmpty)
      Builder(
        builder: (BuildContext context) => GSFeaturedSection(
          title: AppLocalizations.of(context).lpLinks,
          items: i.links,
        ),
      ),
  ];
}

/// After the history: more from the same region and of the same kind.
List<Widget> lpMore(CultureItem item) => <Widget>[_More(item: item)];

class _Materials extends StatelessWidget {
  const _Materials({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final Color ink = lpInk(LpEntry(item: item));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(AppLocalizations.of(context).lpMaterials),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final String m in _texts(item.localProduct!.materials, locale))
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: Color.lerp(ink, Colors.white, 0.88),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ink.withValues(alpha: 0.35)),
                ),
                child: Text(m, style: AppTextStyles.bodySmall),
              ),
          ],
        ),
      ],
    );
  }
}

/// How it is made, as numbered steps on a thread.
class _Steps extends StatelessWidget {
  const _Steps({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<String> steps = _texts(item.localProduct!.steps, locale);
    final Color ink = lpInk(LpEntry(item: item));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.lpSteps),
        const SizedBox(height: AppSpacing.sm),
        for (int k = 0; k < steps.length; k++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 32,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ink,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.gold, width: 2),
                        ),
                        child: Text(
                          localDigits(k + 1, locale),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.warmWhite,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (k < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: ink.withValues(alpha: 0.35),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xxs,
                      bottom: AppSpacing.md,
                    ),
                    child: Text(steps[k], style: AppTextStyles.body),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// How to tell the real one: each check with a tick.
class _Spot extends StatelessWidget {
  const _Spot({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.zoom_in_rounded, color: AppColors.terracotta),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: _heading(l10n.lpSpotTitle)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final String s in _texts(item.localProduct!.spot, locale))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(s, style: AppTextStyles.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The year as twelve beads, the months it is in season lit.
class _Season extends StatelessWidget {
  const _Season({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<int> on = item.localProduct!.months.toSet();
    final Color ink = lpInk(LpEntry(item: item));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.lpFactSeason),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          label: on.map((int m) => monthShort(l10n, m)).join(', '),
          excludeSemantics: true,
          child: Wrap(
            spacing: AppSpacing.xxs,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              for (int m = 1; m <= 12; m++)
                Container(
                  width: 44,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on.contains(m) ? ink : AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: on.contains(m) ? AppColors.gold : AppColors.border,
                    ),
                  ),
                  child: Text(
                    monthShort(l10n, m),
                    maxLines: 1,
                    style: AppTextStyles.caption.copyWith(
                      color: on.contains(m)
                          ? AppColors.warmWhite
                          : AppColors.mutedBrown,
                      fontWeight: on.contains(m)
                          ? FontWeight.w800
                          : FontWeight.w400,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.herDidYouKnow),
        const SizedBox(height: AppSpacing.sm),
        for (final String s in _texts(item.localProduct!.facts, locale))
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.lightMaroon,
              border: Border(
                left: BorderSide(color: AppColors.maroon, width: 4),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.lightbulb_outline,
                  size: 20,
                  color: AppColors.terracotta,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(s, style: AppTextStyles.body)),
              ],
            ),
          ),
      ],
    );
  }
}

class _ListBlock extends StatelessWidget {
  const _ListBlock({
    required this.list,
    required this.title,
    required this.icon,
  });

  final List<LocalizedText> list;
  final String Function(AppLocalizations) title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(title(AppLocalizations.of(context))),
        const SizedBox(height: AppSpacing.sm),
        for (final String s in _texts(list, locale))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 18, color: AppColors.terracotta),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(s, style: AppTextStyles.body)),
              ],
            ),
          ),
      ],
    );
  }
}

/// More from the same region, then more of the same kind.
class _More extends ConsumerWidget {
  const _More({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<LpEntry> all =
        ref.watch(localProductsProvider).value ?? const <LpEntry>[];
    final LpEntry me = LpEntry(item: item);
    final List<LpEntry> sameRegion = me.region == null
        ? const <LpEntry>[]
        : <LpEntry>[
            for (final LpEntry e in inRegion(all, me.region!))
              if (e.id != me.id) e,
          ];
    final Set<String> shown = <String>{
      for (final LpEntry e in sameRegion) e.id,
    };
    final List<LpEntry> sameKind = me.kind == null
        ? const <LpEntry>[]
        : <LpEntry>[
            for (final LpEntry e in ofKind(all, me.kind!))
              if (e.id != me.id && !shown.contains(e.id)) e,
          ];
    if (sameRegion.isEmpty && sameKind.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (sameRegion.isNotEmpty) ...<Widget>[
          _heading('${l10n.lpSameRegion} · ${me.region!.label(l10n)}'),
          const SizedBox(height: AppSpacing.sm),
          LpShelf(entries: sameRegion),
          const SizedBox(height: AppSpacing.md),
        ],
        if (sameKind.isNotEmpty) ...<Widget>[
          _heading('${l10n.lpSameKind} · ${me.kind!.label(l10n)}'),
          const SizedBox(height: AppSpacing.sm),
          LpShelf(entries: sameKind),
        ],
      ],
    );
  }
}

/// Items for sale by makers of this product, and the makers themselves.
/// Until a maker joins, an invitation to suggest one.
/// A craft page only describes the craft. Items for sale live in the Haat
/// bazaar: this card links there, opened on this craft, and introduces the
/// makers who sell it.
class _Makers extends ConsumerWidget {
  const _Makers({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<ProductItem> items =
        ref.watch(shopListingsForProvider(item.id)).value ??
        const <ProductItem>[];
    final List<String> makers = <String>{
      for (final ProductItem p in items)
        if (p.artisan != null) p.artisan!.id,
    }.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.lightGold,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const GSCraftBand(pattern: CraftPattern.bandhani, height: 6),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.storefront_outlined,
                          color: AppColors.maroon,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: _heading(l10n.bzOnCraftTitle)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      items.isEmpty
                          ? l10n.bzOnCraftNone
                          : l10n.bzOnCraftSome(items.length),
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FilledButton.icon(
                        onPressed: () => context.push(
                          items.isEmpty
                              ? AppRoutes.shop
                              : AppRoutes.shopForCraft(item.id),
                        ),
                        icon: const Icon(Icons.storefront_outlined),
                        label: Text(l10n.bzOpen),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (makers.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          _heading(
            makers.length == 1 ? l10n.shopMeetTitle : l10n.shopMeetMakersTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final String id in makers)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: MeetMakerCard(artisanId: id),
            ),
        ],
      ],
    );
  }
}
