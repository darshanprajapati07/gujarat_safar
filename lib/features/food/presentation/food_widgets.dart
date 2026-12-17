import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/video/gs_youtube_player.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/food_info.dart';
import '../../crafts/application/crafts_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/food_diary.dart';
import '../domain/food.dart';
import 'food_art.dart';
import 'food_presentation.dart';

/// The dish's photo, else the dish drawn from its details. A cooking
/// video's own picture usually shows a face and a title, so the drawing
/// tells the dish better.
class FoodPicture extends StatelessWidget {
  const FoodPicture({
    super.key,
    required this.food,
    this.large = false,
    this.animate = false,
  });

  final Food food;
  final bool large;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final String? url = large
        ? food.item.imageUrl ?? food.thumbUrl
        : food.image;
    if (url == null) return GSDishScene(info: food.info, animate: animate);
    return Semantics(
      image: true,
      label: food.item.imageDescription?.resolve(
        Localizations.localeOf(context),
      ),
      child: GSNetworkImage(
        url: url,
        decodeWidth: large ? 1000 : 500,
        placeholder: GSDishScene(info: food.info),
      ),
    );
  }
}

/// One helping, drawn small: for the thali and lists.
class FoodPortion extends StatelessWidget {
  const FoodPortion({super.key, required this.info, required this.size});

  final FoodInfo info;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: _PortionPainter(info),
      ),
    ),
  );
}

class _PortionPainter extends CustomPainter {
  const _PortionPainter(this.info);

  final FoodInfo info;

  @override
  void paint(Canvas canvas, Size size) => paintPortion(
    canvas,
    size.center(Offset.zero),
    size.shortestSide / 2 * 0.94,
    info,
  );

  @override
  bool shouldRepaint(_PortionPainter old) => old.info != info;
}

/// Where a dish is from: its town or district, else its region.
String? foodOrigin(BuildContext context, Food f) =>
    f.item.location?.resolve(Localizations.localeOf(context)) ??
    f.info.region?.label(AppLocalizations.of(context));

/// Two cards per row; one per row on very narrow screens or large text.
class FoodGrid extends StatelessWidget {
  const FoodGrid({super.key, required this.foods, this.showType = true});

  final List<Food> foods;

  /// Off under a heading that already names the kind.
  final bool showType;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int cols = c.maxWidth < 320 * scale.clamp(1, 1.6) ? 1 : 2;
        final double w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
        return Column(
          children: <Widget>[
            for (int i = 0; i < foods.length; i += cols)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (int k = i; k < i + cols; k++) ...<Widget>[
                        if (k > i) const SizedBox(width: AppSpacing.sm),
                        SizedBox(
                          width: w,
                          child: k < foods.length
                              ? FoodCard(
                                  food: foods[k],
                                  width: w,
                                  showType: showType,
                                )
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class FoodCard extends ConsumerWidget {
  const FoodCard({
    super.key,
    required this.food,
    required this.width,
    this.showType = true,
  });

  final Food food;
  final double width;
  final bool showType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FoodInfo info = food.info;
    final bool tasted = ref.watch(
      foodDiaryProvider.select(
        (FoodDiary d) =>
            d.has(FoodMark.tasted, food.id) || d.has(FoodMark.cooked, food.id),
      ),
    );
    final bool want = ref.watch(
      foodDiaryProvider.select((FoodDiary d) => d.has(FoodMark.want, food.id)),
    );
    final bool seen = ref.watch(
      discoveredCultureIdsProvider.select(
        (Set<String> ids) => ids.contains(food.id),
      ),
    );
    final (IconData, Color, String)? badge = tasted
        ? (Icons.restaurant_rounded, AppColors.green, l10n.foodTasted)
        : want
        ? (Icons.favorite_rounded, AppColors.maroon, l10n.foodWantOn)
        : seen
        ? (Icons.check_rounded, AppColors.green, l10n.foodDiscovered)
        : null;
    final String? origin = foodOrigin(context, food);
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.cultureItem(food.id)),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: width / 1.2,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    FoodPicture(food: food),
                    if (food.hasVideo)
                      Positioned(
                        left: AppSpacing.xs,
                        bottom: AppSpacing.xs,
                        child: Semantics(
                          label: l10n.danceHasVideo,
                          child: const GSPlayBadge(size: 28),
                        ),
                      ),
                    if (badge != null)
                      Positioned(
                        top: AppSpacing.xs,
                        right: AppSpacing.xs,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: badge.$2,
                          ),
                          child: Icon(
                            badge.$1,
                            size: 14,
                            color: AppColors.warmWhite,
                            semanticLabel: badge.$3,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (info.type case final FoodType t when showType)
                      Text(
                        t.label(l10n),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.terracotta,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            food.title.resolve(Localizations.localeOf(context)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.title,
                          ),
                        ),
                        if (info.diet case final FoodDiet d)
                          Padding(
                            padding: const EdgeInsets.only(top: 5, left: 6),
                            child: GSDietMark(diet: d, size: 14),
                          ),
                      ],
                    ),
                    if (origin != null)
                      Text(
                        origin,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (info.tastes.isNotEmpty)
                      Text(
                        info.tastes
                            .map((FoodTaste t) => t.label(l10n))
                            .join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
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

/// A row of small dishes to swipe through.
class FoodShelf extends StatelessWidget {
  const FoodShelf({
    super.key,
    required this.foods,
    this.padding = EdgeInsets.zero,
  });

  final List<Food> foods;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 122 + 43 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: foods.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) => SizedBox(
          width: 128,
          child: Semantics(
            button: true,
            child: InkWell(
              borderRadius: AppRadius.cardBorder,
              onTap: () => context.push(AppRoutes.cultureItem(foods[i].id)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    height: 116,
                    child: ClipRRect(
                      borderRadius: AppRadius.cardBorder,
                      child: FoodPicture(food: foods[i]),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    foods[i].title.resolve(locale),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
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
