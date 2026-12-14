import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/trip.dart';
import '../application/trips_controller.dart';
import 'trip_helpers.dart';

/// "Add to trip": pick a trip (and a day, when it has several) or make a
/// new one, then confirm with a message that links to the trip.
Future<void> showAddToTrip(
  BuildContext context,
  WidgetRef ref,
  TripStop stop,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final GoRouter? router = GoRouter.maybeOf(context);
  final TripsController trips = ref.read(tripsProvider.notifier);

  final _Choice? choice = await showModalBottomSheet<_Choice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext context) => _AddSheet(stop: stop),
  );
  if (choice == null || !context.mounted) return;

  String? tripId = choice.tripId;
  if (tripId == null) {
    final String? name = await askTripName(context);
    if (name == null) return;
    tripId = await trips.create(name);
    if (tripId == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.tripLimitTrips(TripsController.maxTrips))),
      );
      return;
    }
  }
  final AddStopResult result = await trips.addStop(
    tripId,
    stop,
    day: choice.day,
  );
  final Trip? trip = ref.read(tripProvider(tripId));
  if (trip == null) return;
  final String message = switch (result) {
    AddStopResult.added => l10n.tripAdded(trip.title),
    AddStopResult.alreadyThere => l10n.tripAlready(trip.title),
    AddStopResult.full => l10n.tripFull(Trip.maxStops),
    AddStopResult.noTrip => l10n.tripNotFound,
  };
  final String id = tripId;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: router == null
            ? null
            : SnackBarAction(
                label: l10n.tripView,
                onPressed: () => router.push(AppRoutes.tripItem(id)),
              ),
      ),
    );
}

class _Choice {
  const _Choice(this.tripId, this.day);

  /// Null: make a new trip.
  final String? tripId;
  final int day;
}

class _AddSheet extends ConsumerStatefulWidget {
  const _AddSheet({required this.stop});

  final TripStop stop;

  @override
  ConsumerState<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<_AddSheet> {
  /// A trip with several days, waiting for the day to be picked.
  Trip? _pickingDay;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Trip> trips = ref.watch(tripsProvider);
    final Trip? picking = _pickingDay;

    final List<Widget> rows = picking != null
        ? <Widget>[
            for (int d = 0; d < picking.days.length; d++)
              ListTile(
                leading: const Icon(Icons.today_outlined),
                title: Text(l10n.tripDay(d + 1)),
                subtitle: Text(
                  <String>[
                    if (picking.dateOfDay(d) != null)
                      formatTripDay(context, picking.dateOfDay(d)!),
                    l10n.tripStops(picking.days[d].length),
                  ].join(' · '),
                ),
                onTap: () => Navigator.of(context).pop(_Choice(picking.id, d)),
              ),
          ]
        : <Widget>[
            for (final Trip t in trips)
              ListTile(
                leading: Icon(
                  t.contains(widget.stop)
                      ? Icons.check_circle_rounded
                      : Icons.luggage_outlined,
                  color: t.contains(widget.stop)
                      ? AppColors.green
                      : AppColors.maroon,
                ),
                title: Text(t.title),
                subtitle: Text(
                  <String>[
                    l10n.tripDays(t.days.length),
                    l10n.tripStops(t.stopCount),
                  ].join(' · '),
                ),
                trailing: t.days.length > 1 && !t.contains(widget.stop)
                    ? const Icon(Icons.chevron_right_rounded)
                    : null,
                onTap: () {
                  if (t.days.length > 1 && !t.contains(widget.stop)) {
                    setState(() => _pickingDay = t);
                  } else {
                    Navigator.of(context).pop(_Choice(t.id, 0));
                  }
                },
              ),
            ListTile(
              leading: const Icon(Icons.add_rounded, color: AppColors.maroon),
              title: Text(
                l10n.tripNew,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.maroon,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => Navigator.of(context).pop(const _Choice(null, 0)),
            ),
          ];

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  if (picking != null)
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => setState(() => _pickingDay = null),
                    ),
                  Expanded(
                    child: Text(
                      picking == null ? l10n.tripAddTitle : l10n.tripChooseDay,
                      style: AppTextStyles.heritageH3,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(child: ListView(shrinkWrap: true, children: rows)),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
