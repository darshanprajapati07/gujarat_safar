import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_filter_chips.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/food_stall.dart';
import '../../../models/localized_text.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/stall_providers.dart';
import '../domain/stall.dart';
import 'stall_widgets.dart';

/// Every famous stall, city by city.
class StallsScreen extends ConsumerStatefulWidget {
  const StallsScreen({super.key});

  @override
  ConsumerState<StallsScreen> createState() => _StallsScreenState();
}

class _StallsScreenState extends ConsumerState<StallsScreen> {
  final TextEditingController _words = TextEditingController();
  StallFilter _filter = const StallFilter();

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  void _set(StallFilter f) {
    if (f.words != _words.text) _words.text = f.words;
    setState(() => _filter = f);
  }

  Future<void> _refresh() async {
    ref.invalidate(stallsProvider);
    await ref.read(stallsProvider.future).catchError((_) => <FoodStall>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<FoodStall>> async = ref.watch(stallsProvider);
    final List<FoodStall>? stalls = async.value;
    final Widget body = stalls != null
        ? GSKiteRefresh(onRefresh: _refresh, child: _list(stalls))
        : Center(
            child: async.hasError
                ? GSEmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: l10n.homeLoadError,
                    action: OutlinedButton(
                      onPressed: () => ref.invalidate(stallsProvider),
                      child: Text(l10n.homeRetry),
                    ),
                  )
                : GSGarbaLoader(semanticsLabel: l10n.commonLoading),
          );
    return GSTextileBackground(
      showPattern: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.stallsTitle)),
        body: body,
      ),
    );
  }

  Widget _list(List<FoodStall> stalls) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<FoodStall> shown = stalls.where(_filter.matches).toList();
    final Map<String?, List<FoodStall>> groups = stallsByCity(shown);
    final List<LocalizedText> cities = <LocalizedText>[
      for (final List<FoodStall> g in stallsByCity(stalls).values)
        ?g.first.city,
    ];
    final Map<String, LocalizedText> dishes = <String, LocalizedText>{
      for (final FoodStall s in stalls)
        for (final FeaturedItem d in s.dishes) d.id: d.title,
    };
    final List<String> dishIds = dishes.keys.toList()
      ..sort(
        (String a, String b) =>
            dishes[a]!.resolve(locale).compareTo(dishes[b]!.resolve(locale)),
      );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        0,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        const GSToran(height: 26),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.stallsBody, style: AppTextStyles.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        if (stalls.isEmpty)
          GSEmptyState(
            icon: Icons.storefront_outlined,
            title: l10n.stallsEmptyTitle,
            message: l10n.foodEmptyBody,
          )
        else ...<Widget>[
          TextField(
            controller: _words,
            textInputAction: TextInputAction.search,
            onChanged: (String v) =>
                setState(() => _filter = _filter.copyWith(words: v)),
            decoration: InputDecoration(
              hintText: l10n.stallsSearchHint,
              hintMaxLines: 2,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _filter.words.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.foodSearchClear,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => _set(_filter.copyWith(words: '')),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                if (dishIds.length > 1)
                  GSMenuChip<String>(
                    icon: Icons.restaurant_menu_rounded,
                    title: l10n.stallDishFilter,
                    value: _filter.dishId,
                    options: dishIds,
                    labelOf: (String id) => dishes[id]!.resolve(locale),
                    onChanged: (String? id) =>
                        _set(_filter.copyWith(dishId: () => id)),
                  ),
                if (cities.length > 1)
                  for (final LocalizedText c in cities)
                    GSChoice(
                      label: c.resolve(locale),
                      on: _filter.city == c.gu,
                      onTap: () => _set(
                        _filter.copyWith(
                          city: () => _filter.city == c.gu ? null : c.gu,
                        ),
                      ),
                    ),
              ],
            ),
          ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.lg),
              child: Column(
                children: <Widget>[
                  Text(
                    l10n.stallsNoMatch,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _set(const StallFilter()),
                    child: Text(l10n.danceClearFilters),
                  ),
                ],
              ),
            ),
          for (final MapEntry<String?, List<FoodStall>> g
              in groups.entries) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            if (g.value.first.city case final LocalizedText city)
              GSSectionHeader(
                title: '${city.resolve(locale)} (${g.value.length})',
              ),
            for (final FoodStall s in g.value)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: StallCard(stall: s, pictureHeight: 180),
              ),
          ],
        ],
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.place)),
            icon: const Icon(Icons.add_business_outlined),
            label: Text(l10n.stallSuggest),
          ),
        ),
      ],
    );
  }
}
