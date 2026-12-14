import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_kind.dart';
import '../../../models/trip.dart';
import '../../../models/trip_route.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../trips/application/trips_controller.dart';
import '../application/routes_providers.dart';

/// The stops of [route], ready to become a trip of the user's own.
List<List<TripStop>> routeTripDays(TripRoute route) => <List<TripStop>>[
  for (final List<RouteStop> d in route.days)
    <TripStop>[
      for (final RouteStop s in d)
        TripStop(
          kind: s.item.kind == FeaturedKind.artisan
              ? TripStopKind.artisan
              : TripStopKind.culture,
          id: s.item.id,
          title: s.item.title,
          location: s.item.subtitle,
          isPlace: s.isPlace,
          image: s.item.imageUrl,
        ),
    ],
];

/// One ready-made route: its days and stops, and a button to copy it into
/// My trips, where the user can change it freely.
class RouteScreen extends ConsumerWidget {
  const RouteScreen({super.key, required this.id});

  final String id;

  Future<void> _copy(
    BuildContext context,
    WidgetRef ref,
    TripRoute route,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = route.title.resolve(Localizations.localeOf(context));
    final String? tripId = await ref
        .read(tripsProvider.notifier)
        .createWithDays(title, routeTripDays(route));
    if (!context.mounted) return;
    final ScaffoldMessengerState m = ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar();
    if (tripId == null) {
      m.showSnackBar(SnackBar(content: Text(l10n.routeCopyFull)));
      return;
    }
    m.showSnackBar(
      SnackBar(
        content: Text(l10n.routeCopied(title)),
        action: SnackBarAction(
          label: l10n.routeView,
          onPressed: () => context.push(AppRoutes.tripItem(tripId)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<TripRoute?> async = ref.watch(routeProvider(id));
    final TripRoute? route = async.value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.routesTitle)),
      bottomNavigationBar: route == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: () => _copy(context, ref, route),
                        icon: const Icon(Icons.luggage_outlined),
                        label: Text(l10n.routeCopy),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.routeCopyNote,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: async.isLoading && route == null
          ? Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading))
          : route == null
          ? GSEmptyState(icon: Icons.route_outlined, title: l10n.routeNotFound)
          : _RouteBody(route: route),
    );
  }
}

class _RouteBody extends StatelessWidget {
  const _RouteBody({required this.route});

  final TripRoute route;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? image = route.coverImage;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: <Widget>[
        // Cover: photo, toran, name and length.
        SizedBox(
          height: 230,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (image != null)
                Semantics(
                  image: true,
                  label: route.imageDescription?.resolve(locale),
                  child: GSNetworkImage(url: image, decodeWidth: 1000),
                )
              else
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[AppColors.maroon, AppColors.darkMaroon],
                    ),
                  ),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Color(0x22000000), Color(0xC0000000)],
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.topCenter,
                child: GSToran(height: 26),
              ),
              Positioned(
                left: AppSpacing.screenHorizontal,
                right: AppSpacing.screenHorizontal,
                bottom: AppSpacing.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${route.region.label(l10n)} · '
                              '${l10n.routeMeta(route.days.length, route.stopCount)}'
                          .toUpperCase(),
                      style: AppTextStyles.overline.copyWith(
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(
                        route.title.resolve(locale),
                        style: AppTextStyles.heritageH1.copyWith(
                          color: AppColors.warmWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.md,
            AppSpacing.screenHorizontal,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.verified_outlined,
                    size: 16,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    l10n.routeByTeam,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (route.summary != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  route.summary!.resolve(locale),
                  style: AppTextStyles.bodyLarge,
                ),
              ],
              if (route.bestTime != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                _InfoCard(
                  icon: Icons.wb_sunny_outlined,
                  title: l10n.routeBestTime,
                  text: route.bestTime!.resolve(locale),
                ),
              ],
              for (int d = 0; d < route.days.length; d++) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                _Day(number: d + 1, stops: route.days[d]),
              ],
              if (route.tips != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                _InfoCard(
                  icon: Icons.tips_and_updates_outlined,
                  title: l10n.routeTips,
                  text: route.tips!.resolve(locale),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.schedule_outlined,
                    size: 16,
                    color: AppColors.mutedBrown,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.routeCheckTimes,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: AppColors.terracotta),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(text, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One day: a gold marker, then its stops joined by a stitched thread.
class _Day extends StatelessWidget {
  const _Day({required this.number, required this.stops});

  final int number;
  final List<RouteStop> stops;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.maroon,
                borderRadius: AppRadius.pillBorder,
                border: Border.all(color: AppColors.gold),
              ),
              child: Text(
                l10n.routeDay(number),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.warmWhite,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            const Expanded(
              child: GSCraftBand(pattern: CraftPattern.kairi, height: 12),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (int i = 0; i < stops.length; i++)
          _Stop(
            index: i + 1,
            stop: stops[i],
            last: i == stops.length - 1,
            locale: locale,
          ),
      ],
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.index,
    required this.stop,
    required this.last,
    required this.locale,
  });

  final int index;
  final RouteStop stop;
  final bool last;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? to = AppRoutes.featuredItem(stop.item);
    final String? image = stop.item.imageUrl;
    final String kind = stop.item.kind == FeaturedKind.artisan
        ? l10n.artisanOverline
        : stop.isPlace
        ? l10n.journeyKindPlace
        : l10n.journeyKindCulture;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // The thread down the left, with a numbered knot per stop.
          SizedBox(
            width: 32,
            child: Column(
              children: <Widget>[
                Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(top: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.warmWhite,
                    border: Border.all(color: AppColors.maroon, width: 1.6),
                  ),
                  child: Text(
                    '$index',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.maroon,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: AppColors.gold.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Material(
                color: AppColors.warmWhite,
                borderRadius: AppRadius.cardBorder,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: to == null ? null : () => context.push(to),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.cardBorder,
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: Row(
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: AppRadius.buttonBorder,
                          child: SizedBox.square(
                            dimension: 56,
                            child: image == null
                                ? ColoredBox(
                                    color: AppColors.lightMaroon,
                                    child: Icon(
                                      stop.item.kind == FeaturedKind.artisan
                                          ? Icons.back_hand_outlined
                                          : Icons.temple_hindu_outlined,
                                      color: AppColors.maroon,
                                    ),
                                  )
                                : GSNetworkImage(url: image, decodeWidth: 200),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                kind,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.terracotta,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                stop.item.title.resolve(locale),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (stop.item.subtitle != null)
                                Text(
                                  stop.item.subtitle!.resolve(locale),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.mutedBrown,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (to != null)
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.mutedBrown,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
