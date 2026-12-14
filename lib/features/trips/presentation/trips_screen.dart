import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../routes/presentation/route_card.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/trip.dart';
import '../application/trips_controller.dart';
import 'trip_helpers.dart';

/// "My trips": every trip, most recently changed first.
class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  static Future<void> createTrip(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String? name = await askTripName(context);
    if (name == null || !context.mounted) return;
    final String? id = await ref.read(tripsProvider.notifier).create(name);
    if (id == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.tripLimitTrips(TripsController.maxTrips))),
      );
      return;
    }
    if (context.mounted) context.push(AppRoutes.tripItem(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Trip> trips = ref.watch(tripsProvider);

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.tripsTitle)),
        floatingActionButton: trips.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => createTrip(context, ref),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.tripNew),
              ),
        body: trips.isEmpty
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      GSEmptyState(
                        icon: Icons.luggage_outlined,
                        title: l10n.tripsEmptyTitle,
                        message: l10n.tripsEmptyBody,
                        action: FilledButton.icon(
                          onPressed: () => createTrip(context, ref),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.tripNew),
                        ),
                      ),
                      // Or start from one the team has planned.
                      const RoutesShelf(
                        padding: EdgeInsets.only(top: AppSpacing.xl),
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  96,
                ),
                children: <Widget>[
                  for (final Trip t in trips) ...<Widget>[
                    TripCard(trip: t),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const RoutesShelf(
                    padding: EdgeInsets.only(top: AppSpacing.lg),
                  ),
                ],
              ),
      ),
    );
  }
}

/// A trip in a list: name, dates, length and its first stops.
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<String> firstStops = <String>[
      for (final List<TripStop> d in trip.days)
        for (final TripStop s in d) s.title.resolve(locale),
    ];
    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.tripItem(trip.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.lightMaroon,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.luggage_outlined,
                    color: AppColors.maroon,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(trip.title, style: AppTextStyles.title),
                      Text(
                        <String>[
                          if (trip.startDate != null)
                            formatTripDates(context, trip),
                          l10n.tripDays(trip.days.length),
                          l10n.tripStops(trip.stopCount),
                        ].join(' · '),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.maroon,
                        ),
                      ),
                      if (firstStops.isNotEmpty)
                        Text(
                          firstStops.take(3).join(' → '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.mutedBrown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
