import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_filter_chips.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/festival_event.dart';
import '../../../models/food_info.dart';
import '../../../models/region.dart';
import '../../dance/presentation/dance_widgets.dart' show DanceEventTile;
import '../../explore/presentation/region_presentation.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/food_diary.dart';
import '../application/food_providers.dart';
import '../application/stall_providers.dart';
import '../../../models/food_stall.dart';
import 'stall_widgets.dart';
import '../domain/food.dart';
import 'food_art.dart';
import 'food_presentation.dart';
import 'food_widgets.dart';
import 'kitchen_art.dart';
import 'thali_builder.dart';

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → Food: a village kitchen to walk into, a thali to lay, what is
/// in season, what each region eats, every dish, and a spice box that fills
/// with what the user has tasted.
class FoodScreen extends ConsumerStatefulWidget {
  const FoodScreen({super.key});

  @override
  ConsumerState<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends ConsumerState<FoodScreen> {
  final GlobalKey _thaliKey = GlobalKey();
  final GlobalKey _listKey = GlobalKey();
  final TextEditingController _words = TextEditingController();
  FoodFilter _filter = const FoodFilter();

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(foodsProvider);
    await ref.read(foodsProvider.future).catchError((_) => <Food>[]);
  }

  void _scrollTo(GlobalKey key) {
    final BuildContext? at = key.currentContext;
    if (at == null) return;
    unawaited(
      Scrollable.ensureVisible(
        at,
        duration: AppMotion.resolve(context, const Duration(milliseconds: 500)),
        curve: AppMotion.curveInOut,
      ),
    );
  }

  void _setFilter(FoodFilter f) {
    if (f.words != _words.text) _words.text = f.words;
    setState(() => _filter = f);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<Food>> async = ref.watch(foodsProvider);
    final List<Food>? foods = async.value;

    Widget body;
    if (foods == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(foodsProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (foods == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      body = GSKiteRefresh(onRefresh: _refresh, child: _list(foods));
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(CultureCategory.food.label(l10n))),
      body: body,
    );
  }

  Widget _list(List<Food> foods) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FestivalEvent> events =
        ref.watch(foodEventsProvider).value ?? const <FestivalEvent>[];
    final FoodSeason season = ref.watch(foodSeasonProvider);
    final FoodDiary diary = ref.watch(foodDiaryProvider);
    final List<Food> inSeason = <Food>[
      for (final Food f in foods)
        if (f.info.season == season) f,
    ];
    final List<Food> featured = <Food>[
      for (final Food f in foods)
        if (f.featured) f,
    ].take(8).toList();
    final List<FoodStall> stalls =
        ref.watch(stallsProvider).value ?? const <FoodStall>[];
    final List<Food> recipes = <Food>[
      for (final Food f in foods)
        if (f.hasFullRecipe) f,
    ];
    final List<Food> want = <Food>[
      for (final Food f in foods)
        if (diary.has(FoodMark.want, f.id)) f,
    ];
    final List<Food> shown = foods.where(_filter.matches).toList();

    Widget section(String title, {Key? key}) => Padding(
      key: key,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
      ),
      child: GSSectionHeader(title: title),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          dishes: foods.length,
          tasted: foods
              .where((Food f) => diary.has(FoodMark.tasted, f.id))
              .length,
          onThali: foods.isEmpty ? null : () => _scrollTo(_thaliKey),
          onRecipes: recipes.isEmpty
              ? null
              : () {
                  _setFilter(_filter.copyWith(canCook: true));
                  _scrollTo(_listKey);
                },
          onStalls: () => context.push(AppRoutes.stalls),
        ),
        if (foods.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.food.icon,
              title: l10n.foodEmptyTitle,
              message: l10n.foodEmptyBody,
            ),
          )
        else ...<Widget>[
          Padding(
            key: _thaliKey,
            padding: _side.copyWith(top: AppSpacing.lg),
            child: ThaliBuilder(foods: foods),
          ),
          if (stalls.isNotEmpty) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
                AppSpacing.screenHorizontal,
                AppSpacing.xxs,
              ),
              child: GSSectionHeader(
                title: l10n.stallsHomeTitle,
                actionLabel: l10n.homeSeeAll,
                onAction: () => context.push(AppRoutes.stalls),
              ),
            ),
            Padding(
              padding: _side.copyWith(bottom: AppSpacing.sm),
              child: Text(
                l10n.stallsBody,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ),
            StallShelf(stalls: stalls.take(10).toList(), padding: _side),
          ],
          if (recipes.isNotEmpty) ...<Widget>[
            section(l10n.foodRecipesTitle),
            Padding(
              padding: _side.copyWith(bottom: AppSpacing.sm),
              child: Text(
                l10n.foodRecipesBody,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ),
            FoodShelf(foods: recipes.take(12).toList(), padding: _side),
          ],
          if (events.isNotEmpty) ...<Widget>[
            section(l10n.foodEventsTitle),
            for (final FestivalEvent e in events.take(3))
              Padding(
                padding: _side.copyWith(bottom: AppSpacing.xs),
                child: DanceEventTile(event: e),
              ),
          ],
          if (inSeason.isNotEmpty) ...<Widget>[
            section(season.title(l10n)),
            Padding(
              padding: _side.copyWith(bottom: AppSpacing.sm),
              child: Text(
                l10n.foodSeasonBody,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ),
            FoodShelf(foods: inSeason, padding: _side),
          ],
          // A shelf only helps when it picks from a longer list.
          if (featured.isNotEmpty && foods.length > 3) ...<Widget>[
            section(l10n.foodFeatured),
            _FeaturedShelf(foods: featured),
          ],
          section(l10n.foodRegionsTitle),
          _Regions(
            foods: foods,
            chosen: _filter.region,
            onChosen: (Region? r) {
              _setFilter(_filter.copyWith(region: () => r));
              _scrollTo(_listKey);
            },
          ),
          if (want.isNotEmpty) ...<Widget>[
            section(l10n.foodWantTitle),
            FoodShelf(foods: want, padding: _side),
          ],
          section(l10n.foodAll, key: _listKey),
          Padding(
            padding: _side.copyWith(bottom: AppSpacing.xs),
            child: TextField(
              controller: _words,
              textInputAction: TextInputAction.search,
              onChanged: (String v) =>
                  setState(() => _filter = _filter.copyWith(words: v)),
              decoration: InputDecoration(
                hintText: l10n.foodSearchHint,
                hintMaxLines: 2,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _filter.words.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.foodSearchClear,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () =>
                            _setFilter(_filter.copyWith(words: '')),
                      ),
              ),
            ),
          ),
          _Filters(foods: foods, filter: _filter, onFilter: _setFilter),
          const SizedBox(height: AppSpacing.sm),
          if (shown.isEmpty)
            Padding(
              padding: _side,
              child: Column(
                children: <Widget>[
                  Text(
                    l10n.foodNoMatch,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _setFilter(const FoodFilter()),
                    child: Text(l10n.danceClearFilters),
                  ),
                ],
              ),
            )
          // A long list is easier to take in course by course.
          else if (_filter.isEmpty && foods.length > 6)
            for (final MapEntry<FoodType?, List<Food>> g in groupFoods(
              shown,
            ).entries)
              Padding(
                padding: _side,
                child: _Group(
                  key: ValueKey<FoodType?>(g.key),
                  type: g.key,
                  foods: g.value,
                ),
              )
          else
            Padding(
              padding: _side,
              child: FoodGrid(foods: shown),
            ),
          Padding(
            padding: _side.copyWith(top: AppSpacing.xl),
            child: _DabboCard(foods: foods, diary: diary),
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

/// The kitchen, with a toran over the door.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.dishes,
    required this.tasted,
    required this.onThali,
    this.onRecipes,
    this.onStalls,
  });

  final int dishes;
  final int tasted;
  final VoidCallback? onThali;
  final VoidCallback? onRecipes;
  final VoidCallback? onStalls;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (dishes > 0) l10n.foodStat(dishes),
      if (tasted > 0) l10n.foodStatTasted(tasted),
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
        color: const Color(0xFF4A2315),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 232,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSKitchenScene(),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 26, animate: true),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.lippan, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.foodHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.foodHeroBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.lightGold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    if (onThali != null)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: MotifColors.haldi,
                          foregroundColor: AppColors.deepBrown,
                        ),
                        onPressed: onThali,
                        icon: const Icon(Icons.restaurant_menu_rounded),
                        label: Text(l10n.foodThaliButton),
                      ),
                    if (onRecipes != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.warmWhite,
                          side: const BorderSide(color: MotifColors.haldi),
                        ),
                        onPressed: onRecipes,
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(l10n.foodRecipesButton),
                      ),
                    if (onStalls != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.warmWhite,
                          side: const BorderSide(color: MotifColors.haldi),
                        ),
                        onPressed: onStalls,
                        icon: const Icon(Icons.storefront_outlined),
                        label: Text(l10n.stallsButton),
                      ),
                    if (counts.isNotEmpty)
                      Text(
                        counts,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.warmWhite,
                          fontWeight: FontWeight.w600,
                        ),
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

/// Large cards to swipe through, steam rising.
class _FeaturedShelf extends StatelessWidget {
  const _FeaturedShelf({required this.foods});

  final List<Food> foods;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final double width = (MediaQuery.sizeOf(context).width * 0.74).clamp(
      240,
      400,
    );
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 196 + 52 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: _side,
        itemCount: foods.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) {
          final Food f = foods[i];
          return SizedBox(
            width: width,
            child: Material(
              borderRadius: AppRadius.cardBorder,
              clipBehavior: Clip.antiAlias,
              color: AppColors.darkMaroon,
              child: InkWell(
                onTap: () => context.push(AppRoutes.cultureItem(f.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: FoodPicture(food: f, large: true, animate: true),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            f.title.resolve(locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.heritageH3.copyWith(
                              color: AppColors.warmWhite,
                            ),
                          ),
                          Text(
                            foodOrigin(context, f) ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: MotifColors.haldi,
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
        },
      ),
    );
  }
}

/// One brass plate for each region, carrying a dish of its own.
class _Regions extends StatelessWidget {
  const _Regions({
    required this.foods,
    required this.chosen,
    required this.onChosen,
  });

  final List<Food> foods;
  final Region? chosen;
  final ValueChanged<Region?> onChosen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final List<(Region, List<Food>)> all = <(Region, List<Food>)>[
      for (final Region r in Region.values)
        if (<Food>[
              for (final Food f in foods)
                if (f.info.region == r) f,
            ]
            case final List<Food> list when list.isNotEmpty)
          (r, list),
    ];
    return SizedBox(
      height: 112 + 60 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: _side,
        itemCount: all.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) {
          final (Region r, List<Food> list) = all[i];
          final bool on = r == chosen;
          return SizedBox(
            width: 112,
            child: Semantics(
              button: true,
              selected: on,
              child: InkWell(
                borderRadius: AppRadius.cardBorder,
                onTap: () => onChosen(on ? null : r),
                child: Column(
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: on ? AppColors.maroon : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: ExcludeSemantics(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: const Size.square(102),
                            painter: _PlatePainter(list.first.info),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      r.label(l10n),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: on ? AppColors.maroon : AppColors.deepBrown,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      l10n.foodStat(list.length),
                      maxLines: 1,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.info);

  final FoodInfo info;

  @override
  void paint(Canvas canvas, Size size) => paintServedDish(
    canvas,
    size.center(Offset.zero),
    size.shortestSide / 2 * 0.9,
    info,
  );

  @override
  bool shouldRepaint(_PlatePainter old) => old.info != info;
}

/// Only choices that exist among the published dishes are offered.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.foods,
    required this.filter,
    required this.onFilter,
  });

  final List<Food> foods;
  final FoodFilter filter;
  final ValueChanged<FoodFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    List<T> present<T>(List<T> all, bool Function(Food, T) has) => <T>[
      for (final T v in all)
        if (foods.any((Food f) => has(f, v))) v,
    ];
    final List<FoodType> types = present(
      FoodType.values,
      (Food f, FoodType t) => f.info.type == t,
    );
    final List<Region> regions = present(
      Region.values,
      (Food f, Region r) => f.info.region == r,
    );
    final List<FoodTaste> tastes = present(
      FoodTaste.values,
      (Food f, FoodTaste t) => f.info.tastes.contains(t),
    );
    final List<FoodSeason> seasons = present(
      FoodSeason.values,
      (Food f, FoodSeason s) => f.info.season == s,
    );
    final bool someMeat = foods.any((Food f) => f.info.diet == FoodDiet.nonVeg);
    final bool someCook = foods.any((Food f) => f.canCook);
    return Column(
      children: <Widget>[
        if (types.length > 1)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: _side,
              children: <Widget>[
                GSChoice(
                  label: l10n.danceAllChip,
                  on: filter.type == null,
                  onTap: () => onFilter(filter.copyWith(type: () => null)),
                ),
                for (final FoodType t in types)
                  GSChoice(
                    label: t.label(l10n),
                    on: filter.type == t,
                    onTap: () => onFilter(
                      filter.copyWith(type: () => filter.type == t ? null : t),
                    ),
                  ),
              ],
            ),
          ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: _side,
            children: <Widget>[
              if (regions.isNotEmpty)
                GSMenuChip<Region>(
                  icon: Icons.map_outlined,
                  title: l10n.danceFilterRegion,
                  value: filter.region,
                  options: regions,
                  labelOf: (Region r) => r.label(l10n),
                  onChanged: (Region? r) =>
                      onFilter(filter.copyWith(region: () => r)),
                ),
              if (tastes.length > 1)
                GSMenuChip<FoodTaste>(
                  icon: Icons.local_fire_department_outlined,
                  title: l10n.foodFilterTaste,
                  value: filter.taste,
                  options: tastes,
                  labelOf: (FoodTaste t) => t.label(l10n),
                  onChanged: (FoodTaste? t) =>
                      onFilter(filter.copyWith(taste: () => t)),
                ),
              if (seasons.isNotEmpty)
                GSMenuChip<FoodSeason>(
                  icon: Icons.wb_sunny_outlined,
                  title: l10n.foodFilterSeason,
                  value: filter.season,
                  options: seasons,
                  labelOf: (FoodSeason s) => s.label(l10n),
                  onChanged: (FoodSeason? s) =>
                      onFilter(filter.copyWith(season: () => s)),
                ),
              if (someCook)
                GSChoice(
                  label: l10n.foodFilterCook,
                  on: filter.canCook,
                  onTap: () =>
                      onFilter(filter.copyWith(canCook: !filter.canCook)),
                ),
              if (someMeat)
                GSChoice(
                  label: l10n.foodFilterVeg,
                  on: filter.vegOnly,
                  onTap: () =>
                      onFilter(filter.copyWith(vegOnly: !filter.vegOnly)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One part of the meal: a few dishes, and the rest on request.
class _Group extends StatefulWidget {
  const _Group({super.key, required this.type, required this.foods});

  final FoodType? type;
  final List<Food> foods;

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> with AutomaticKeepAliveClientMixin {
  static const int _few = 4;
  bool _open = false;

  // An opened group stays open when it scrolls out of view.
  @override
  bool get wantKeepAlive => _open;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = widget.foods.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              const GSAbhla(size: 16),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    widget.type?.label(l10n) ?? l10n.danceTypeOther,
                    style: AppTextStyles.heritageH3,
                  ),
                ),
              ),
              Text(
                l10n.foodStat(count),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
        FoodGrid(
          foods: _open ? widget.foods : widget.foods.take(_few).toList(),
          showType: false,
        ),
        if (count > _few)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: OutlinedButton(
              onPressed: () {
                setState(() => _open = !_open);
                updateKeepAlive();
              },
              child: Text(
                _open ? l10n.danceGroupLess : l10n.danceGroupAll(count),
              ),
            ),
          ),
      ],
    );
  }
}

/// The spice box: six cups for the six parts of the meal, and the one in
/// the middle for what the user has cooked.
class _DabboCard extends StatelessWidget {
  const _DabboCard({required this.foods, required this.diary});

  final List<Food> foods;
  final FoodDiary diary;

  /// Dishes that fill a cup.
  static const int _full = 5;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<FoodType, int> tasted = <FoodType, int>{};
    final Map<FoodType, int> all = <FoodType, int>{};
    int sum = 0;
    int cooked = 0;
    for (final Food f in foods) {
      final bool has = diary.has(FoodMark.tasted, f.id);
      if (has) sum++;
      if (diary.has(FoodMark.cooked, f.id)) cooked++;
      if (f.info.type case final FoodType t) {
        all[t] = (all[t] ?? 0) + 1;
        if (has) tasted[t] = (tasted[t] ?? 0) + 1;
      }
    }
    double level(int n, int of) =>
        of == 0 ? 0 : (n / math.min(_full, of)).clamp(0, 1).toDouble();
    final List<double> levels = <double>[
      for (final FoodType t in FoodType.values)
        level(tasted[t] ?? 0, all[t] ?? 0),
      level(cooked, foods.length),
    ];
    final bool full = levels.every((double l) => l == 1);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(l10n.foodDabboTitle, style: AppTextStyles.heritageH3),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            full
                ? l10n.foodDabboFull
                : sum == 0 && cooked == 0
                ? l10n.foodDabboBody
                : l10n.foodProgress(foods.length, sum),
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(child: GSMasalaDabbo(levels: levels, size: 190)),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              for (final (int i, String name, int n) in <(int, String, int)>[
                for (final FoodType t in FoodType.values)
                  (t.index, t.label(l10n), tasted[t] ?? 0),
                (6, l10n.foodDabboCooked, cooked),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dabboSpices[i],
                        border: Border.all(
                          color: AppColors.deepBrown.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text('$name: $n', style: AppTextStyles.caption),
                    ),
                  ],
                ),
            ],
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
            l10n.foodSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.foodSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.foodSuggestButton),
          ),
        ],
      ),
    );
  }
}
