import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_filter_chips.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/food_providers.dart';
import '../domain/food.dart';
import '../domain/thali.dart';
import 'food_art.dart';
import 'food_presentation.dart';
import 'food_widgets.dart';

/// Lay a thali dish by dish, or have one served. The app says what an elder
/// at the table would: which sweet goes with kadhi, what is out of season.
class ThaliBuilder extends ConsumerStatefulWidget {
  const ThaliBuilder({super.key, required this.foods});

  final List<Food> foods;

  @override
  ConsumerState<ThaliBuilder> createState() => _ThaliBuilderState();
}

class _ThaliBuilderState extends ConsumerState<ThaliBuilder> {
  Region? _region;

  Future<void> _pick(ThaliSlot slot) async {
    final Food? current = ref.read(thaliProvider).dishes[slot];
    final (Food?,)? choice = await showModalBottomSheet<(Food?,)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      showDragHandle: true,
      builder: (_) => _PickSheet(
        slot: slot,
        current: current,
        foods: <Food>[
          for (final Food f in widget.foods)
            if (f.info.type == slot.type) f,
        ],
      ),
    );
    if (choice == null || !mounted) return;
    ref.read(thaliProvider.notifier).put(slot, choice.$1);
    if (choice.$1 != null) unawaited(HapticFeedback.lightImpact());
  }

  void _serve() {
    unawaited(HapticFeedback.mediumImpact());
    ref.read(thaliProvider.notifier).surprise(widget.foods, region: _region);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Thali thali = ref.watch(thaliProvider);
    final ThaliTip? tip = thali.tip(ref.watch(foodSeasonProvider));
    final List<Region> regions = <Region>[
      for (final Region r in Region.values)
        if (widget.foods.any((Food f) => f.info.region == r)) r,
    ];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF7E1F2B), Color(0xFF4A1119)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.patola, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.foodThaliTitle,
                          style: AppTextStyles.heritageH2.copyWith(
                            color: AppColors.warmWhite,
                          ),
                        ),
                      ),
                    ),
                    if (!thali.isEmpty) ...<Widget>[
                      Builder(
                        builder: (BuildContext anchor) => IconButton(
                          tooltip: l10n.foodThaliShare,
                          color: AppColors.warmWhite,
                          icon: const Icon(Icons.share_outlined),
                          onPressed: () => shareContent(
                            anchor,
                            subject: l10n.foodThaliTitle,
                            text:
                                '${l10n.foodThaliShareText(<String>[for (final ThaliSlot s in ThaliSlot.values)
                                  if (thali.dishes[s] case final Food f) '• ${f.title.resolve(locale)}'].join('\n'))}'
                                '\n\n${l10n.shareInvite}',
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.foodThaliClear,
                        color: AppColors.warmWhite,
                        icon: const Icon(Icons.restart_alt_rounded),
                        onPressed: ref.read(thaliProvider.notifier).clear,
                      ),
                    ],
                  ],
                ),
                Text(
                  thali.isEmpty
                      ? l10n.foodThaliIntro
                      : l10n.foodThaliCount(
                          ThaliSlot.values.length,
                          thali.dishes.length,
                        ),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.lightGold,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: GSMirrorShine(
                      active: thali.isFull,
                      child: GSThali(thali: thali, onSlot: _pick),
                    ),
                  ),
                ),
                if (tip != null) _Tip(text: tip.text(l10n)),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: MotifColors.haldi,
                        foregroundColor: AppColors.deepBrown,
                      ),
                      onPressed: _serve,
                      icon: const Icon(Icons.room_service_outlined),
                      label: Text(l10n.foodThaliSurprise),
                    ),
                    if (regions.length > 1)
                      GSMenuChip<Region>(
                        icon: Icons.map_outlined,
                        title: l10n.danceFilterRegion,
                        value: _region,
                        options: regions,
                        labelOf: (Region r) => r.label(l10n),
                        onChanged: (Region? r) => setState(() => _region = r),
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

class _Tip extends StatelessWidget {
  const _Tip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Row(
        children: <Widget>[
          const GSAbhla(size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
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
  );
}

/// The brass thali: bread in front, bowls in an arc behind it.
class GSThali extends StatelessWidget {
  const GSThali({super.key, required this.thali, required this.onSlot});

  final Thali thali;
  final ValueChanged<ThaliSlot> onSlot;

  /// Centre and diameter of each place, as parts of the thali's width.
  static const Map<ThaliSlot, (double, double, double)> _places =
      <ThaliSlot, (double, double, double)>{
        ThaliSlot.side: (0.185, 0.5, 0.2),
        ThaliSlot.shaak: (0.3, 0.265, 0.24),
        ThaliSlot.dalRice: (0.555, 0.195, 0.24),
        ThaliSlot.mithai: (0.775, 0.335, 0.22),
        ThaliSlot.farsan: (0.765, 0.6, 0.25),
        ThaliSlot.bread: (0.425, 0.665, 0.4),
      };

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double side = c.maxWidth;
        return Stack(
          children: <Widget>[
            const Positioned.fill(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _ThaliPainter()),
                ),
              ),
            ),
            for (final MapEntry<ThaliSlot, (double, double, double)> p
                in _places.entries)
              Positioned(
                left: (p.value.$1 - p.value.$3 / 2) * side,
                top: (p.value.$2 - p.value.$3 / 2) * side,
                width: p.value.$3 * side,
                height: p.value.$3 * side,
                child: _Place(
                  slot: p.key,
                  dish: thali.dishes[p.key],
                  size: p.value.$3 * side,
                  onTap: () => onSlot(p.key),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _ThaliPainter extends CustomPainter {
  const _ThaliPainter();

  @override
  void paint(Canvas canvas, Size size) => paintThali(
    canvas,
    size.center(Offset.zero),
    size.shortestSide / 2 * 0.95,
  );

  @override
  bool shouldRepaint(_ThaliPainter old) => false;
}

class _Place extends StatelessWidget {
  const _Place({
    required this.slot,
    required this.dish,
    required this.size,
    required this.onTap,
  });

  final ThaliSlot slot;
  final Food? dish;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String place = slot.label(l10n);
    final Food? d = dish;
    return Semantics(
      button: true,
      label: d == null
          ? l10n.foodThaliPlace(place)
          : '$place: ${d.title.resolve(Localizations.localeOf(context))}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedSwitcher(
          duration: AppMotion.resolve(
            context,
            const Duration(milliseconds: 520),
          ),
          switchInCurve: Curves.elasticOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (Widget child, Animation<double> a) =>
              ScaleTransition(scale: a, child: child),
          child: d == null
              ? _Empty(
                  key: const ValueKey<String>(''),
                  size: size,
                  label: place,
                )
              : FoodPortion(
                  key: ValueKey<String>(d.id),
                  info: d.info,
                  size: size,
                ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({super.key, required this.size, required this.label});

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.1),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: const Color(0xFF8A5E1C).withValues(alpha: 0.16),
      border: Border.all(
        color: const Color(0xFF7A5218).withValues(alpha: 0.55),
        width: 1.5,
      ),
    ),
    child: FittedBox(
      child: SizedBox(
        width: 62,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.add_rounded,
              size: 26,
              color: AppColors.darkMaroon,
            ),
            Text(
              label,
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.deepBrown,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// What to put in one place. Pops a one-field record: a dish, or null to
/// take the present one off. Closing the sheet pops nothing.
class _PickSheet extends StatelessWidget {
  const _PickSheet({
    required this.slot,
    required this.foods,
    required this.current,
  });

  final ThaliSlot slot;
  final List<Food> foods;
  final Food? current;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Food? now = current;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (BuildContext context, ScrollController scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.foodThaliPick,
                    style: AppTextStyles.heritageH3,
                  ),
                ),
                Text(
                  slot.type.label(l10n),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                if (now != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () {
                          final GoRouter router = GoRouter.of(context);
                          Navigator.pop(context);
                          router.push(AppRoutes.cultureItem(now.id));
                        },
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(l10n.foodThaliOpen),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            Navigator.pop<(Food?,)>(context, (null,)),
                        child: Text(l10n.foodThaliRemove),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                if (foods.isEmpty)
                  Text(l10n.foodThaliNone, style: AppTextStyles.body),
              ],
            ),
          ),
          for (final Food f in foods)
            ListTile(
              selected: f.id == now?.id,
              selectedTileColor: AppColors.lightGold,
              selectedColor: AppColors.deepBrown,
              leading: FoodPortion(info: f.info, size: 48),
              title: Text(
                f.title.resolve(locale),
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: foodOrigin(context, f) == null
                  ? null
                  : Text(
                      foodOrigin(context, f)!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
              trailing: f.info.diet == null
                  ? null
                  : GSDietMark(diet: f.info.diet!),
              onTap: () => Navigator.pop<(Food?,)>(context, (f,)),
            ),
        ],
      ),
    );
  }
}
