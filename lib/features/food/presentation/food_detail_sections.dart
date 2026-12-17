import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/festival_event.dart';
import '../../../models/food_info.dart';
import '../../../models/localized_text.dart';
import '../../dance/presentation/dance_widgets.dart' show DanceEventTile;
import '../../explore/presentation/region_presentation.dart';
import '../application/food_diary.dart';
import '../application/food_providers.dart';
import '../domain/food.dart';
import 'food_presentation.dart';
import 'food_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

/// The dish at a glance; null when nothing is filled in.
Widget? foodFacts(BuildContext context, CultureItem item) {
  final FoodInfo f = item.food!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<(Widget, String, String)> facts = <(Widget, String, String)>[
    if (f.type case final FoodType v)
      (_icon(Icons.restaurant_menu_rounded), l10n.foodFactPart, v.label(l10n)),
    if (f.tastes.isNotEmpty)
      (
        _icon(Icons.local_fire_department_outlined),
        l10n.foodFactTaste,
        f.tastes.map((FoodTaste t) => t.label(l10n)).join(', '),
      ),
    if (f.method case final FoodMethod v)
      (_icon(Icons.soup_kitchen_outlined), l10n.foodFactMethod, v.label(l10n)),
    if (f.region case final v?)
      (_icon(Icons.map_outlined), l10n.foodFactRegion, v.label(l10n)),
    if (f.season case final FoodSeason v)
      (_icon(v.icon), l10n.foodFactSeason, v.label(l10n)),
    if (f.diet case final FoodDiet v)
      (
        ExcludeSemantics(child: GSDietMark(diet: v, size: 20)),
        l10n.foodFactDiet,
        v == FoodDiet.veg ? l10n.foodVeg : l10n.foodNonVeg,
      ),
    if (f.whenEaten case final LocalizedText v)
      (_icon(Icons.event_outlined), l10n.foodFactWhen, v.resolve(locale)),
    if (f.otherNames case final LocalizedText v)
      (_icon(Icons.translate_rounded), l10n.foodFactOther, v.resolve(locale)),
  ];
  return facts.isEmpty ? null : _Facts(facts: facts);
}

Widget _icon(IconData icon) => Icon(icon, size: 22, color: AppColors.maroon);

/// What goes in, how it is made and what to eat it with. Anything the team
/// hasn't filled in is left out.
List<Widget> foodSections(CultureItem item) {
  final FoodInfo f = item.food!;
  return <Widget>[
    if (f.ingredients.isNotEmpty) IngredientList(item: item),
    if (f.cookSteps.isNotEmpty) _Steps(item: item),
    if (f.servedWith.isNotEmpty) _ServedWith(names: f.servedWith),
  ];
}

class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<(Widget, String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(AppLocalizations.of(context).danceFactsTitle),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final int cols = c.maxWidth < 300 * scale ? 1 : 2;
            final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final (Widget icon, String name, String value) in facts)
                  Container(
                    // Long answers get the full width.
                    width: value.length > 26 ? c.maxWidth : w,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.warmWhite,
                      borderRadius: AppRadius.cardBorder,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: MergeSemantics(
                      child: Row(
                        children: <Widget>[
                          icon,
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
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Tick off what is in the house, send the rest as a shopping list.
class IngredientList extends ConsumerWidget {
  const IngredientList({super.key, required this.item, this.title = true});

  final CultureItem item;

  /// Off where the page already has a title of its own.
  final bool title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<LocalizedText> all = item.food!.ingredients;
    final Set<int> have = ref.watch(gatheredProvider(item.id));
    final List<String> missing = <String>[
      for (int i = 0; i < all.length; i++)
        if (!have.contains(i)) all[i].resolve(locale),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (title) ...<Widget>[
          _heading(l10n.foodIngredientsTitle),
          const SizedBox(height: AppSpacing.xxs),
        ],
        Text(
          l10n.foodIngredientsNote,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: <Widget>[
            for (int i = 0; i < all.length; i++)
              FilterChip(
                label: Text(all[i].resolve(locale)),
                selected: have.contains(i),
                onSelected: (_) =>
                    ref.read(gatheredProvider(item.id).notifier).toggle(i),
                checkmarkColor: AppColors.warmWhite,
                selectedColor: AppColors.green,
                backgroundColor: AppColors.warmWhite,
                side: BorderSide(
                  color: have.contains(i) ? AppColors.green : AppColors.border,
                ),
                labelStyle: AppTextStyles.body.copyWith(
                  color: have.contains(i)
                      ? AppColors.warmWhite
                      : AppColors.deepBrown,
                ),
              ),
          ],
        ),
        if (missing.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Builder(
              builder: (BuildContext anchor) => TextButton.icon(
                onPressed: () => shareContent(
                  anchor,
                  subject: item.title.resolve(locale),
                  text:
                      '${item.title.resolve(locale)}\n'
                      '${missing.map((String m) => '▢ $m').join('\n')}',
                ),
                icon: const Icon(Icons.shopping_basket_outlined),
                label: Text(l10n.foodShopShare),
              ),
            ),
          ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<LocalizedText> steps = item.food!.cookSteps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.foodStepsTitle),
        const SizedBox(height: AppSpacing.sm),
        for (int i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 34,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.terracotta,
                        ),
                        child: Text(
                          '${i + 1}',
                          textScaler: TextScaler.noScaling,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.warmWhite,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: AppColors.gold.withValues(alpha: 0.6),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 3,
                      bottom: AppSpacing.md,
                    ),
                    child: Text(
                      steps[i].resolve(locale),
                      style: AppTextStyles.bodyLarge,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: () => context.push(AppRoutes.foodCook(item.id)),
            icon: const Icon(Icons.soup_kitchen_outlined),
            label: Text(l10n.foodCookAlong),
          ),
        ),
      ],
    );
  }
}

class _ServedWith extends StatelessWidget {
  const _ServedWith({required this.names});

  final List<LocalizedText> names;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(AppLocalizations.of(context).foodServedTitle),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final LocalizedText n in names)
              Chip(
                avatar: const Icon(
                  Icons.add_circle_outline_rounded,
                  size: 18,
                  color: MotifColors.marigold,
                ),
                label: Text(n.resolve(locale)),
                backgroundColor: AppColors.lightGold,
                side: const BorderSide(color: AppColors.border),
              ),
          ],
        ),
      ],
    );
  }
}

/// "I've tasted it" and "Want to taste".
class FoodMarkButtons extends ConsumerWidget {
  const FoodMarkButtons({super.key, required this.foodId});

  final String foodId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FoodDiary diary = ref.watch(foodDiaryProvider);
    final bool tasted = diary.has(FoodMark.tasted, foodId);
    Widget button(
      FoodMark mark,
      bool on,
      IconData icon,
      String label,
      Color colour,
    ) {
      Future<bool> press() =>
          ref.read(foodDiaryProvider.notifier).toggle(mark, foodId);
      return AnimatedSwitcher(
        duration: AppMotion.resolve(context, AppMotion.fast),
        child: on
            ? FilledButton.icon(
                key: const ValueKey<bool>(true),
                style: FilledButton.styleFrom(backgroundColor: colour),
                onPressed: press,
                icon: Icon(icon),
                label: Text(label),
              )
            : OutlinedButton.icon(
                key: const ValueKey<bool>(false),
                onPressed: press,
                icon: Icon(icon),
                label: Text(label),
              ),
      );
    }

    final bool want = diary.has(FoodMark.want, foodId);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: <Widget>[
        button(
          FoodMark.tasted,
          tasted,
          Icons.restaurant_rounded,
          tasted ? l10n.foodTasted : l10n.foodTastedMark,
          AppColors.green,
        ),
        if (!tasted)
          button(
            FoodMark.want,
            want,
            want ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            want ? l10n.foodWantOn : l10n.foodWant,
            AppColors.maroon,
          ),
      ],
    );
  }
}

/// Festivals the team linked to this dish, and other dishes of its kind.
class FoodLinks extends ConsumerWidget {
  const FoodLinks({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FestivalEvent> events =
        ref.watch(eventsOfFoodProvider(item.id)).value ??
        const <FestivalEvent>[];
    // Only when the list is already loaded: not worth a download of its own.
    final List<Food> all = ref.exists(foodsProvider)
        ? ref.watch(foodsProvider).value ?? const <Food>[]
        : const <Food>[];
    final FoodInfo info = item.food!;
    final List<Food> same = <Food>[
      for (final Food f in all)
        if (f.id != item.id && f.info.type != null && f.info.type == info.type)
          f,
    ];
    // Neighbours from the same region first.
    final List<Food> more = <Food>[
      for (final Food f in same)
        if (f.info.region == info.region) f,
      for (final Food f in same)
        if (f.info.region != info.region) f,
    ].take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (events.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          _heading(l10n.foodEventsTitle),
          for (final FestivalEvent e in events.take(4))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: DanceEventTile(event: e),
            ),
        ],
        if (more.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          _heading(l10n.foodMoreLike),
          const SizedBox(height: AppSpacing.sm),
          FoodShelf(foods: more),
        ],
      ],
    );
  }
}
