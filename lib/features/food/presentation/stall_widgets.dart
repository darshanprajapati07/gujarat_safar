import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/video/gs_youtube_player.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/food_info.dart';
import '../../../models/food_stall.dart';
import '../application/food_providers.dart';
import '../domain/food.dart';
import 'stall_art.dart';

/// The stall's photo, else the stall drawn with its dishes on the counter.
class StallPicture extends ConsumerWidget {
  const StallPicture({
    super.key,
    required this.stall,
    this.large = false,
    this.animate = false,
  });

  final FoodStall stall;
  final bool large;
  final bool animate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale locale = Localizations.localeOf(context);
    // Only when the dishes are already loaded: not worth a download here.
    final Map<String, FoodInfo> known = <String, FoodInfo>{
      if (ref.exists(foodsProvider))
        for (final Food f in ref.watch(foodsProvider).value ?? const <Food>[])
          f.id: f.info,
    };
    final Widget drawn = GSStallScene(
      name: stall.name.resolve(locale),
      seed: stall.id.codeUnits.fold(0, (int a, int b) => a + b),
      animate: animate,
      dishes: <FoodInfo>[
        for (final FeaturedItem d in stall.dishes) ?known[d.id],
      ],
    );
    final String? url = large ? stall.imageUrl ?? stall.thumbUrl : stall.image;
    if (url == null) return drawn;
    return Semantics(
      image: true,
      label: stall.imageDescription?.resolve(locale),
      child: GSNetworkImage(
        url: url,
        width: double.infinity,
        decodeWidth: large ? 1080 : 600,
        placeholder: drawn,
      ),
    );
  }
}

/// "Ahmedabad · since 1922".
String stallLine(BuildContext context, FoodStall s) => <String>[
  ?s.city?.resolve(Localizations.localeOf(context)),
  if (s.since case final int year)
    AppLocalizations.of(context).stallSince('$year'),
].join(' · ');

class StallCard extends StatelessWidget {
  const StallCard({super.key, required this.stall, this.pictureHeight = 150});

  final FoodStall stall;
  final double pictureHeight;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final String line = stallLine(context, stall);
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.stallItem(stall.id)),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: pictureHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    StallPicture(stall: stall),
                    if (stall.watchVideos.isNotEmpty)
                      Positioned(
                        left: AppSpacing.xs,
                        bottom: AppSpacing.xs,
                        child: Semantics(
                          label: AppLocalizations.of(context).danceHasVideo,
                          child: const GSPlayBadge(size: 28),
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
                    Text(
                      stall.name.resolve(locale),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title,
                    ),
                    if (line.isNotEmpty)
                      Text(
                        line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (stall.famousFor case final famous?)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          famous.resolve(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.terracotta,
                            fontWeight: FontWeight.w600,
                          ),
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

/// Stalls to swipe through. One alone takes the full width.
class StallShelf extends StatelessWidget {
  const StallShelf({
    super.key,
    required this.stalls,
    this.padding = EdgeInsets.zero,
  });

  final List<FoodStall> stalls;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (stalls.length == 1) {
      return Padding(
        padding: padding,
        child: StallCard(stall: stalls.single, pictureHeight: 180),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < stalls.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              SizedBox(width: 248, child: StallCard(stall: stalls[i])),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Where to eat it", on a dish's page.
class WhereToEat extends StatelessWidget {
  const WhereToEat({super.key, required this.stalls});

  final List<FoodStall> stalls;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(
          title: l10n.stallWhereTitle,
          actionLabel: l10n.stallAllShort,
          onAction: () => context.push(AppRoutes.stalls),
        ),
        const SizedBox(height: AppSpacing.sm),
        StallShelf(stalls: stalls),
      ],
    );
  }
}
