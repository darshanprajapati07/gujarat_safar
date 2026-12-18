import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_references.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/food_info.dart';
import '../../../models/localized_text.dart';
import '../application/food_providers.dart';
import '../domain/measure.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

String unitLabel(AppLocalizations l10n, FoodUnit? unit) => switch (unit) {
  null || FoodUnit.piece => l10n.foodUnitPiece,
  FoodUnit.cup => l10n.foodUnitCup,
  FoodUnit.tbsp => l10n.foodUnitTbsp,
  FoodUnit.tsp => l10n.foodUnitTsp,
  FoodUnit.g => l10n.foodUnitG,
  FoodUnit.kg => l10n.foodUnitKg,
  FoodUnit.ml => l10n.foodUnitMl,
  FoodUnit.l => l10n.foodUnitL,
  FoodUnit.pinch => l10n.foodUnitPinch,
  FoodUnit.clove => l10n.foodUnitClove,
  FoodUnit.inch => l10n.foodUnitInch,
  FoodUnit.handful => l10n.foodUnitHandful,
  FoodUnit.sprig => l10n.foodUnitSprig,
  FoodUnit.leaf => l10n.foodUnitLeaf,
};

/// "1½ cup", "2–3", or null when the recipe gives no measure.
String? amountText(AppLocalizations l10n, Ingredient i, double factor) {
  final double? qty = i.qty;
  if (qty == null) return null;
  final (String a, FoodUnit? unit) = amountOf(qty * factor, i.unit);
  String number = a;
  if (i.qtyTo case final double to) {
    final (String b, FoodUnit? unitTo) = amountOf(to * factor, i.unit);
    number = unitTo == unit ? '$a–$b' : a;
  }
  final String label = unitLabel(l10n, unit);
  return label.isEmpty ? number : '$number $label';
}

/// How much the amounts are multiplied by, for the number of people chosen.
double cookingFactor(WidgetRef ref, CultureItem item) {
  final int? chosen = ref.watch(cookingForProvider(item.id));
  final int? serves = item.food!.serves;
  if (chosen == null) return 1;
  return serves == null ? chosen.toDouble() : chosen / serves;
}

/// Everything to gather. With measures: a list to tick, sized for the
/// number of people; without: the main ingredients as chips. The rest is
/// sent on as a shopping list.
class IngredientList extends ConsumerWidget {
  const IngredientList({super.key, required this.item, this.title = true});

  final CultureItem item;

  /// Off where the page already has a title of its own.
  final bool title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final FoodInfo info = item.food!;
    final List<Ingredient> all = info.ingredients;
    final Set<int> have = ref.watch(gatheredProvider(item.id));
    final double factor = cookingFactor(ref, item);
    String line(Ingredient i) => <String>[
      i.name.resolve(locale),
      ?amountText(l10n, i, factor),
    ].join(' – ');
    final List<String> missing = <String>[
      for (int i = 0; i < all.length; i++)
        if (!have.contains(i)) line(all[i]),
    ];
    void toggle(int i) =>
        ref.read(gatheredProvider(item.id).notifier).toggle(i);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (title) ...<Widget>[
          _heading(l10n.foodIngredientsTitle),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (title) ?_times(context, info),
        if (info.measured) ...<Widget>[
          _CookingFor(item: item),
          const SizedBox(height: AppSpacing.sm),
          _MeasuredList(
            ingredients: all,
            have: have,
            factor: factor,
            onToggle: toggle,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.foodMeasureNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ] else ...<Widget>[
          Text(
            l10n.foodIngredientsNote,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.mutedBrown,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              for (int i = 0; i < all.length; i++)
                FilterChip(
                  label: Text(all[i].name.resolve(locale)),
                  selected: have.contains(i),
                  onSelected: (_) => toggle(i),
                  checkmarkColor: AppColors.warmWhite,
                  selectedColor: AppColors.green,
                  backgroundColor: AppColors.warmWhite,
                  side: BorderSide(
                    color: have.contains(i)
                        ? AppColors.green
                        : AppColors.border,
                  ),
                  labelStyle: AppTextStyles.body.copyWith(
                    color: have.contains(i)
                        ? AppColors.warmWhite
                        : AppColors.deepBrown,
                  ),
                ),
            ],
          ),
        ],
        Wrap(
          children: <Widget>[
            if (missing.isNotEmpty)
              Builder(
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
            if (title) ?RecipeSource.maybe(info.recipeFrom),
          ],
        ),
      ],
    );
  }

  /// Minutes, soaking and what it makes, as a row of small tags.
  static Widget? _times(BuildContext context, FoodInfo f) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<(IconData, String)> tags = <(IconData, String)>[
      if (f.prepMinutes case final int m)
        (Icons.content_cut_rounded, l10n.foodPrepTime(m)),
      if (f.cookMinutes case final int m)
        (Icons.local_fire_department_outlined, l10n.foodCookTime(m)),
      if (f.makes case final LocalizedText m)
        (Icons.room_service_outlined, l10n.foodMakes(m.resolve(locale))),
      if (f.waitNote case final LocalizedText w)
        (Icons.hourglass_bottom_rounded, w.resolve(locale)),
    ];
    if (tags.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: <Widget>[
          for (final (IconData icon, String text) in tags)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.lightGold,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 18, color: AppColors.maroon),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      text,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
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

/// "For how many people?" with − and +.
class _CookingFor extends ConsumerWidget {
  const _CookingFor({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? serves = item.food!.serves;
    final int now = ref.watch(cookingForProvider(item.id)) ?? serves ?? 1;
    final CookingFor set = ref.read(cookingForProvider(item.id).notifier);
    final String value = serves == null
        ? l10n.foodTimes(now)
        : l10n.foodPeople(now);
    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.groups_2_outlined, color: AppColors.maroon),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              serves == null ? l10n.foodHowMuch : l10n.foodHowMany,
              style: AppTextStyles.bodySmall,
            ),
          ),
          IconButton(
            tooltip: l10n.foodFewer,
            onPressed: now > 1 ? () => set.set(now - 1) : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              value,
              style: AppTextStyles.title.copyWith(color: AppColors.maroon),
            ),
          ),
          IconButton(
            tooltip: l10n.foodMore,
            onPressed: now < CookingFor.max ? () => set.set(now + 1) : null,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class _MeasuredList extends StatelessWidget {
  const _MeasuredList({
    required this.ingredients,
    required this.have,
    required this.factor,
    required this.onToggle,
  });

  final List<Ingredient> ingredients;
  final Set<int> have;
  final double factor;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < ingredients.length; i++) {
      final Ingredient g = ingredients[i];
      if (g.part case final LocalizedText part) {
        rows.add(
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.sm,
              i == 0 ? AppSpacing.sm : AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.xxs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                part.resolve(locale),
                style: AppTextStyles.overline.copyWith(
                  color: AppColors.terracotta,
                ),
              ),
            ),
          ),
        );
      }
      final bool on = have.contains(i);
      final String amount = amountText(l10n, g, factor) ?? l10n.foodToTaste;
      rows.add(
        MergeSemantics(
          child: InkWell(
            onTap: () => onToggle(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 10,
              ),
              child: Row(
                children: <Widget>[
                  Semantics(
                    checked: on,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on ? AppColors.green : Colors.transparent,
                        border: Border.all(
                          color: on ? AppColors.green : AppColors.mutedBrown,
                          width: 1.6,
                        ),
                      ),
                      child: on
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.warmWhite,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      g.name.resolve(locale),
                      style: AppTextStyles.body.copyWith(
                        color: on ? AppColors.mutedBrown : AppColors.deepBrown,
                        decoration: on ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    amount,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: g.qty == null
                          ? FontWeight.w400
                          : FontWeight.w700,
                      color: g.qty == null
                          ? AppColors.mutedBrown
                          : AppColors.maroon,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      // Ruled like a recipe notebook.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                color: MotifColors.marigold.withValues(alpha: 0.25),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// Tips from the recipe, on a slip of paper.
class RecipeTips extends StatelessWidget {
  const RecipeTips({super.key, required this.tips});

  final List<LocalizedText> tips;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.maroon,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _heading(AppLocalizations.of(context).foodTipsTitle),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final LocalizedText t in tips)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('•  ', style: AppTextStyles.body),
                  Expanded(
                    child: Text(t.resolve(locale), style: AppTextStyles.body),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Measures from …", opening the recipe they came from.
class RecipeSource extends StatelessWidget {
  const RecipeSource({super.key, required this.name, this.link});

  final String name;
  final Uri? link;

  static RecipeSource? maybe(String? from) {
    final String f = from?.trim() ?? '';
    if (f.isEmpty) return null;
    final int at = f.indexOf('https://');
    final Uri? link = at < 0 ? null : referenceLink(f.substring(at).trim());
    String name = at < 0 ? f : f.substring(0, at).trim();
    if (name.endsWith('-')) name = name.substring(0, name.length - 1).trim();
    if (name.isEmpty && link != null) name = referenceSiteName(link);
    return RecipeSource(name: name, link: link);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uri? uri = link;
    return TextButton.icon(
      onPressed: uri == null
          ? null
          : () => openExternal(
              context,
              uri,
              failedMessage: l10n.artisanContactFailed,
            ),
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(l10n.foodRecipeFrom(name)),
    );
  }
}
