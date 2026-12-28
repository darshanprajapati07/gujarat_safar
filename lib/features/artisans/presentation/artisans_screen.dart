import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_loading.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/artisan_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../passport/presentation/passport_screen.dart' show visaInk;
import '../../suggestions/domain/suggestion.dart';
import '../application/artisan_providers.dart';
import 'artisans_art.dart';

/// The pattern drawn on a maker's card, from the words of their craft.
CraftPattern craftPatternFor(String? craftEn) {
  final String c = (craftEn ?? '').toLowerCase();
  if (c.contains('bandhani') || c.contains('tie')) return CraftPattern.bandhani;
  if (c.contains('patola') || c.contains('weav') || c.contains('loom')) {
    return CraftPattern.patola;
  }
  if (c.contains('ajrakh') ||
      c.contains('block') ||
      c.contains('print') ||
      c.contains('pachedi') ||
      c.contains('kalamkari')) {
    return CraftPattern.ajrakh;
  }
  if (c.contains('mirror') || c.contains('lippan') || c.contains('embroider')) {
    return CraftPattern.lippan;
  }
  if (c.contains('wood') ||
      c.contains('lacquer') ||
      c.contains('sankheda') ||
      c.contains('furniture')) {
    return CraftPattern.sankheda;
  }
  return CraftPattern.kairi;
}

/// One craft and the makers who practise it.
class _Craft {
  _Craft(this.key, this.name, this.pattern);
  final String key;
  final LocalizedText name;
  final CraftPattern pattern;
  int makers = 0;
}

String craftKeyOf(ArtisanItem a) =>
    (a.craft?.en ?? a.craft?.gu ?? '').trim().toLowerCase();

/// "Meet the artisans": every published maker, found by name, craft or
/// place, filtered by craft, region and what they offer, with tips for
/// visiting a workshop and a way to add a maker.
class ArtisansScreen extends ConsumerStatefulWidget {
  const ArtisansScreen({super.key});

  @override
  ConsumerState<ArtisansScreen> createState() => _ArtisansScreenState();
}

class _ArtisansScreenState extends ConsumerState<ArtisansScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String? _craft;
  Region? _region;
  bool _visits = false;
  bool _orders = false;
  bool _ships = false;
  bool _works = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _query.isNotEmpty ||
      _craft != null ||
      _region != null ||
      _visits ||
      _orders ||
      _ships ||
      _works;

  void _clear() => setState(() {
    _search.clear();
    _query = '';
    _craft = null;
    _region = null;
    _visits = _orders = _ships = _works = false;
  });

  bool _matches(ArtisanItem a) {
    if (_craft != null && craftKeyOf(a) != _craft) return false;
    if (_region != null && a.region != _region) return false;
    if (_visits && !a.offersVisits) return false;
    if (_orders && !a.takesOrders) return false;
    if (_ships && !a.shipsIndia) return false;
    if (_works && a.products.isEmpty) return false;
    if (_query.isEmpty) return true;
    final String q = _query.toLowerCase();
    bool has(LocalizedText? t) =>
        t != null &&
        (t.gu.toLowerCase().contains(q) ||
            (t.en?.toLowerCase().contains(q) ?? false));
    return has(a.name) ||
        has(a.craft) ||
        has(a.location) ||
        a.crafts.any((f) => has(f.title));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<ArtisanItem>> all = ref.watch(
      artisanDirectoryProvider,
    );

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.artisansTitle)),
        body: all.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: Semantics(
              container: true,
              label: l10n.commonLoading,
              child: const Column(
                children: <Widget>[
                  GSLoading(height: 200),
                  SizedBox(height: AppSpacing.sm),
                  GSLoading(height: 110),
                  SizedBox(height: AppSpacing.sm),
                  GSLoading(height: 110),
                ],
              ),
            ),
          ),
          error: (Object e, StackTrace st) => Center(
            child: GSEmptyState(
              icon: Icons.cloud_off_outlined,
              title: l10n.homeLoadError,
              action: OutlinedButton(
                onPressed: () => ref.invalidate(artisanDirectoryProvider),
                child: Text(l10n.homeRetry),
              ),
            ),
          ),
          data: (List<ArtisanItem> artisans) => GSKiteRefresh(
            semanticsLabel: l10n.commonLoading,
            onRefresh: () => ref.refresh(artisanDirectoryProvider.future),
            child: _body(context, l10n, artisans),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    List<ArtisanItem> artisans,
  ) {
    final Locale locale = Localizations.localeOf(context);
    final Map<String, _Craft> crafts = <String, _Craft>{};
    for (final ArtisanItem a in artisans) {
      final String k = craftKeyOf(a);
      if (k.isEmpty || a.craft == null) continue;
      (crafts[k] ??= _Craft(
        k,
        a.craft!,
        craftPatternFor(a.craft!.en),
      )).makers++;
    }
    final List<_Craft> craftList = crafts.values.toList()
      ..sort((x, y) => y.makers.compareTo(x.makers));
    final Set<Region> regions = <Region>{
      for (final ArtisanItem a in artisans)
        if (a.region != null) a.region!,
    };
    // Makers who welcome people first, then those with works to see.
    int rank(ArtisanItem a) =>
        (a.offersVisits ? 0 : 2) + (a.products.isNotEmpty ? 0 : 1);
    final List<ArtisanItem> shown = artisans.where(_matches).toList()
      ..sort((x, y) => rank(x).compareTo(rank(y)));
    const EdgeInsets side = EdgeInsets.symmetric(
      horizontal: AppSpacing.screenHorizontal,
    );

    Widget heading(String text, {String? sub}) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(text, style: AppTextStyles.heritageH2),
            if (sub != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Text(
                  sub,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          makers: artisans.length,
          crafts: craftList.length,
          regions: regions.length,
          search: _search,
          onSearch: (String v) => setState(() => _query = v.trim()),
        ),
        if (artisans.isEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: GSEmptyState(
              icon: Icons.handyman_outlined,
              title: l10n.artisansEmptyTitle,
              message: l10n.artisansEmptyBody,
            ),
          ),
        ] else ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Padding(padding: side, child: _WhyMeet()),
          if (craftList.isNotEmpty) ...<Widget>[
            heading(l10n.artisansByCraft, sub: l10n.artisansByCraftSub),
            SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: side,
                itemCount: craftList.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext c, int i) {
                  final _Craft k = craftList[i];
                  return _CraftTile(
                    name: k.name.resolve(locale),
                    makers: k.makers,
                    pattern: k.pattern,
                    selected: _craft == k.key,
                    onTap: () =>
                        setState(() => _craft = _craft == k.key ? null : k.key),
                  );
                },
              ),
            ),
          ],
          heading(l10n.artisansFind),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: side,
            child: Row(
              children: <Widget>[
                _chip(
                  l10n.artisansFilterAll,
                  _region == null,
                  () => setState(() => _region = null),
                ),
                for (final Region r in Region.values)
                  if (regions.contains(r))
                    _chip(
                      r.label(l10n),
                      _region == r,
                      () => setState(() => _region = _region == r ? null : r),
                    ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: side,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                _toggle(
                  Icons.storefront_outlined,
                  l10n.artisansFilterVisits,
                  _visits,
                  (bool v) => setState(() => _visits = v),
                ),
                _toggle(
                  Icons.design_services_outlined,
                  l10n.artisansFilterOrders,
                  _orders,
                  (bool v) => setState(() => _orders = v),
                ),
                _toggle(
                  Icons.local_shipping_outlined,
                  l10n.artisansFilterShips,
                  _ships,
                  (bool v) => setState(() => _ships = v),
                ),
                _toggle(
                  Icons.collections_outlined,
                  l10n.artisansFilterWorks,
                  _works,
                  (bool v) => setState(() => _works = v),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.sm,
              AppSpacing.screenHorizontal,
              AppSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.artisansCount(shown.length),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.maroon,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_filtered)
                  TextButton.icon(
                    onPressed: _clear,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(l10n.artisansClear),
                  ),
              ],
            ),
          ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.lg,
              ),
              child: Text(
                l10n.artisansNoMatch,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
              ),
            ),
          for (final ArtisanItem a in shown)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                0,
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
              ),
              child: ArtisanCard(item: a),
            ),
          heading(l10n.artisansVisitTitle, sub: l10n.artisansVisitSub),
          const Padding(padding: side, child: WorkshopVisitTips()),
        ],
        const SizedBox(height: AppSpacing.lg),
        const Padding(padding: side, child: _AddMaker()),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );

  Widget _toggle(
    IconData icon,
    String label,
    bool on,
    ValueChanged<bool> set,
  ) => FilterChip(
    avatar: Icon(icon, size: 18),
    label: Text(label),
    selected: on,
    onSelected: set,
  );
}

/// The top of the page: a craft courtyard at dusk under a toran, what the
/// page is for, live counts and the search box.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.makers,
    required this.crafts,
    required this.regions,
    required this.search,
    required this.onSearch,
  });

  final int makers;
  final int crafts;
  final int regions;
  final TextEditingController search;
  final ValueChanged<String> onSearch;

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
        color: AppColors.maroon,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 200,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSWorkshopScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 24),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.ajrakh, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.artisansHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.artisansSubtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.88),
                  ),
                ),
                if (makers > 0) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      _Stat('$makers', l10n.artisansStatMakers),
                      _Stat('$crafts', l10n.artisansStatCrafts),
                      _Stat('$regions', l10n.artisansStatRegions),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: search,
                    onChanged: onSearch,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.artisansSearchHint,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.maroon,
                      ),
                      filled: true,
                      fillColor: AppColors.warmWhite,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.shop),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold),
                  ),
                  icon: const Icon(Icons.storefront_outlined),
                  label: Text(l10n.shopTitle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: AppTextStyles.heritageH2.copyWith(color: AppColors.gold),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.lightGold),
        ),
      ],
    ),
  );
}

/// Three reasons to meet a maker, as a row of small cards.
class _WhyMeet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget item(IconData icon, String title, String body) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: AppColors.maroon),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              title,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              body,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          item(
            Icons.back_hand_outlined,
            l10n.artisansWhy1,
            l10n.artisansWhy1Body,
          ),
          const SizedBox(width: AppSpacing.xs),
          item(
            Icons.volunteer_activism_outlined,
            l10n.artisansWhy2,
            l10n.artisansWhy2Body,
          ),
          const SizedBox(width: AppSpacing.xs),
          item(
            Icons.auto_stories_outlined,
            l10n.artisansWhy3,
            l10n.artisansWhy3Body,
          ),
        ],
      ),
    );
  }
}

/// A craft as a cloth swatch with its name and how many makers practise it.
class _CraftTile extends StatelessWidget {
  const _CraftTile({
    required this.name,
    required this.makers,
    required this.pattern,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int makers;
  final CraftPattern pattern;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '$name, ${l10n.artisansMakerCount(makers)}',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 128,
          child: Material(
            color: selected ? AppColors.lightMaroon : AppColors.warmWhite,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? AppColors.maroon : AppColors.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(
                      height: 54,
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < 4; i++)
                            Expanded(
                              child: GSCraftBand(
                                pattern: pattern,
                                height: double.infinity,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.artisansMakerCount(makers),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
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
      ),
    );
  }
}

/// A maker in the list: a strip of their craft's pattern, a portrait (or a
/// monogram in a mirror-work ring), name, craft, place, region, how many
/// works and generations, and what they offer.
class ArtisanCard extends StatelessWidget {
  const ArtisanCard({super.key, required this.item});

  final ArtisanItem item;

  static const double _photo = 76;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String name = item.name.resolve(locale);
    final String? craft = item.craft?.resolve(locale);
    final String? place = item.location?.resolve(locale);
    final String? photo = item.photoUrl;
    final int dpr = MediaQuery.devicePixelRatioOf(context).ceil();
    final List<(IconData, String)> offers = <(IconData, String)>[
      if (item.offersVisits) (Icons.storefront_outlined, l10n.supportVisits),
      if (item.takesOrders)
        (Icons.design_services_outlined, l10n.supportOrders),
      if (item.shipsIndia) (Icons.local_shipping_outlined, l10n.supportShips),
    ];
    final List<String> facts = <String>[
      if (item.products.isNotEmpty) l10n.artisansWorks(item.products.length),
      if (item.generations != null && item.generations! > 1)
        l10n.artisansGenerations(item.generations!),
      if (item.yearsActive != null) l10n.artisansYears(item.yearsActive!),
    ];
    final Color ink = item.region == null
        ? AppColors.maroon
        : visaInk(item.region!);

    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          onTap: () => context.push(AppRoutes.artisanItem(item.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              GSCraftBand(pattern: craftPatternFor(item.craft?.en), height: 10),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox.square(
                      dimension: _photo,
                      child: photo == null
                          ? ArtisanMonogram(name: name, color: ink)
                          : ClipOval(
                              child: GSNetworkImage(
                                url: photo,
                                decodeWidth: (_photo * dpr).round(),
                              ),
                            ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(name, style: AppTextStyles.title),
                          if (craft != null)
                            Text(
                              craft,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.maroon,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (place != null || item.region != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.place_outlined,
                                    size: 14,
                                    color: AppColors.mutedBrown,
                                  ),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Text(
                                      <String>[
                                        ?place,
                                        if (item.region != null &&
                                            !(place ?? '')
                                                .toLowerCase()
                                                .contains(
                                                  item.region!
                                                      .label(l10n)
                                                      .toLowerCase(),
                                                ))
                                          item.region!.label(l10n),
                                      ].join(' · '),
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.mutedBrown,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (facts.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                facts.join(' · '),
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.deepBrown,
                                ),
                              ),
                            ),
                          if (offers.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.xxs),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xxs,
                              children: <Widget>[
                                for (final (IconData icon, String label)
                                    in offers)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        icon,
                                        size: 14,
                                        color: AppColors.green,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        label,
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.mutedBrown,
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

/// The first letter of a name in a ring of little mirrors, as on a
/// Kutchi wall, for makers without a portrait.
class ArtisanMonogram extends StatelessWidget {
  const ArtisanMonogram({super.key, required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) => CustomPaint(
        painter: _MirrorRing(color),
        child: Center(
          child: Text(
            name.characters.isEmpty ? '?' : name.characters.first,
            textScaler: TextScaler.noScaling,
            style: AppTextStyles.heritageH2.copyWith(
              color: color,
              fontSize: c.biggest.shortestSide * 0.37,
            ),
          ),
        ),
      ),
    ),
  );
}

class _MirrorRing extends CustomPainter {
  _MirrorRing(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    canvas.drawCircle(c, r - 2, Paint()..color = AppColors.cream);
    canvas.drawCircle(
      c,
      r - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
    canvas.drawCircle(
      c,
      r - 12 * r / 38,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.5),
    );
    final Paint clay = Paint()..color = color.withValues(alpha: 0.85);
    final Paint mirror = Paint()..color = Colors.white;
    const int n = 12;
    for (int i = 0; i < n; i++) {
      final double a = i * 2 * 3.14159265 / n;
      final double k = r / 38;
      final Offset p = c + Offset.fromDirection(a, r - 7 * k);
      canvas.drawCircle(p, 3 * k, clay);
      canvas.drawCircle(p, 1.3 * k, mirror);
    }
  }

  @override
  bool shouldRepaint(_MirrorRing old) => old.color != color;
}

/// Plain advice for visiting a workshop.
class WorkshopVisitTips extends StatelessWidget {
  const WorkshopVisitTips({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(IconData, String)> tips = <(IconData, String)>[
      (Icons.call_outlined, l10n.artisansTip1),
      (Icons.home_outlined, l10n.artisansTip2),
      (Icons.photo_camera_outlined, l10n.artisansTip3),
      (Icons.payments_outlined, l10n.artisansTip4),
      (Icons.schedule_outlined, l10n.artisansTip5),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        children: <Widget>[
          for (final (IconData icon, String text) in tips)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(icon, size: 20, color: AppColors.maroon),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// An invitation to add a maker, for visitors and for artisans themselves.
class _AddMaker extends StatelessWidget {
  const _AddMaker();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.lightMaroon,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.kairi, height: 10),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.artisansAddTitle, style: AppTextStyles.heritageH3),
                const SizedBox(height: AppSpacing.xxs),
                Text(l10n.artisansAddBody, style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: () => context.push(
                    AppRoutes.suggestKind(SuggestionKind.artisan),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.maroon,
                  ),
                  icon: const Icon(Icons.person_add_alt_outlined),
                  label: Text(l10n.artisansAddButton),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
