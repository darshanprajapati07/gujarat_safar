import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_medallion.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/region.dart';
import '../../../models/trip.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/trips_controller.dart';

/// How many places go into one day of a region trip.
const int regionTripPerDay = 3;

/// The region's places as trip days, in the order the region lists them.
List<List<TripStop>> regionTripDays(
  List<FeaturedItem> places, {
  int perDay = regionTripPerDay,
}) {
  final List<TripStop> stops = <TripStop>[
    for (final FeaturedItem p in places.take(Trip.maxStops))
      TripStop(
        kind: TripStopKind.culture,
        id: p.id,
        title: p.title,
        location: p.subtitle,
        isPlace: true,
        image: p.imageUrl,
      ),
  ];
  return <List<TripStop>>[
    for (int i = 0; i < stops.length; i += perDay)
      stops.sublist(i, (i + perDay).clamp(0, stops.length)),
  ];
}

/// On a region page: makes a ready trip from the region's published places,
/// which the user can then change.
class RegionTripCard extends ConsumerStatefulWidget {
  const RegionTripCard({super.key, required this.region, required this.places});

  final Region region;
  final List<FeaturedItem> places;

  @override
  ConsumerState<RegionTripCard> createState() => _RegionTripCardState();
}

class _RegionTripCardState extends ConsumerState<RegionTripCard> {
  bool _busy = false;

  Future<void> _make() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final String? id = await ref
        .read(tripsProvider.notifier)
        .createWithDays(
          l10n.regionTripName(widget.region.label(l10n)),
          regionTripDays(widget.places),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (id == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.tripLimitTrips(TripsController.maxTrips))),
      );
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.regionTripCreated)));
    context.push(AppRoutes.tripItem(id));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int places = widget.places.length.clamp(0, Trip.maxStops);
    final int days = (places / regionTripPerDay).ceil();
    final String region = widget.region.label(l10n);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const GSMedallion(
                icon: Icons.luggage_outlined,
                size: 52,
                inset: 5,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.regionTripTitle(region),
                  style: AppTextStyles.heritageH3,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.regionTripBody(places, days),
            style: AppTextStyles.body.copyWith(color: AppColors.deepBrown),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _busy ? null : _make,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              backgroundColor: AppColors.maroon,
              foregroundColor: AppColors.warmWhite,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.buttonBorder,
              ),
            ),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: Text(l10n.regionTripButton),
          ),
        ],
      ),
    );
  }
}
