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
import '../../../core/widgets/motifs/abhla.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../../models/trip_route.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/routes_providers.dart';

/// A ready-made route: its photo, name, length and the team's short note.
class RouteCard extends StatelessWidget {
  const RouteCard({super.key, required this.route, this.width});

  final TripRoute route;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? image = route.thumbUrl ?? route.coverImage;
    final String meta = l10n.routeMeta(route.days.length, route.stopCount);
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.routeItem(route.id)),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  height: 116,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      if (image != null)
                        GSNetworkImage(url: image, decodeWidth: 700)
                      else
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[
                                AppColors.maroon,
                                AppColors.darkMaroon,
                              ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.route_rounded,
                              size: 48,
                              color: Color(0x55FFD27A),
                            ),
                          ),
                        ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Color(0x00000000),
                              Color(0xB0000000),
                            ],
                            stops: <double>[0.35, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.sm,
                        top: AppSpacing.sm,
                        child: _Pill(
                          icon: Icons.verified_outlined,
                          text: l10n.routeByTeam,
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.sm,
                        right: AppSpacing.sm,
                        bottom: AppSpacing.xs,
                        child: Text(
                          route.title.resolve(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.warmWhite,
                            fontWeight: FontWeight.w700,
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
                      Row(
                        children: <Widget>[
                          const GSAbhla(size: 12),
                          const SizedBox(width: AppSpacing.xxs),
                          Expanded(
                            child: Text(
                              '${route.region.label(l10n)} · $meta',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.maroon,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (route.summary != null) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          route.summary!.resolve(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.darkMaroon.withValues(alpha: 0.85),
        borderRadius: AppRadius.pillBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: AppColors.gold),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.warmWhite,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ready-made routes: a sideways row of cards. Hidden while there are none,
/// so screens never show an empty shelf. With [region], only that region's.
class RoutesShelf extends ConsumerWidget {
  const RoutesShelf({super.key, this.region, this.padding = EdgeInsets.zero});

  final Region? region;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Region? r = region;
    final List<TripRoute> routes =
        (r == null
                ? ref.watch(allRoutesProvider)
                : ref.watch(regionRoutesProvider(r)))
            .value ??
        const <TripRoute>[];
    if (routes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSSectionHeader(
            title: r == null
                ? l10n.routesTitle
                : l10n.routesForRegion(r.label(l10n)),
          ),
          Text(
            l10n.routesSubtitle,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 212,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: routes.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (BuildContext context, int i) =>
                  RouteCard(route: routes[i], width: 268),
            ),
          ),
        ],
      ),
    );
  }
}
