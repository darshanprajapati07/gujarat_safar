import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/trip.dart';
import '../../trips/application/trips_controller.dart';
import '../../trips/presentation/trip_extras.dart';
import '../../trips/presentation/trip_helpers.dart';
import '../../trips/presentation/trip_place_picker.dart';
import '../../trips/presentation/trip_qr.dart';
import '../application/reminders.dart';
import 'yatra_finder_screen.dart';

/// The trip happening today and its day number, if any.
(Trip, int)? ongoingTrip(List<Trip> trips, DateTime today) {
  for (final Trip t in trips) {
    final (TripPhase phase, int day) = tripPhase(t, today);
    if (phase == TripPhase.ongoing && day < t.days.length) return (t, day);
  }
  return null;
}

/// Travel-day mode: while a trip is on, today's stops in order, each
/// ticked off when seen, with directions to the next one.
class YatraToday extends ConsumerWidget {
  const YatraToday({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final (Trip, int)? now = ongoingTrip(
      ref.watch(tripsProvider),
      DateTime.now(),
    );
    if (now == null) return const SizedBox.shrink();
    final (Trip trip, int day) = now;
    final List<TripStop> stops = trip.days[day];
    final int seen = stops.where(trip.isDone).length;
    TripStop? next;
    for (final TripStop s in stops) {
      if (!trip.isDone(s)) {
        next = s;
        break;
      }
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: AppColors.gold, width: 2),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    l10n.todayBadge(day + 1),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.deepBrown,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: TextButton(
                    onPressed: () => context.push(AppRoutes.tripItem(trip.id)),
                    child: Text(
                      l10n.todayOpenTrip,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            Semantics(
              header: true,
              child: Text(
                trip.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title.copyWith(color: AppColors.maroon),
              ),
            ),
            if (stops.isEmpty) ...<Widget>[
              Text(l10n.todayNothing, style: AppTextStyles.body),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () =>
                      showTripPlacePicker(context, tripId: trip.id, day: day),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: Text(l10n.tripAddPlaces),
                ),
              ),
            ] else ...<Widget>[
              Text(
                seen == stops.length
                    ? l10n.todayAllSeen
                    : l10n.todaySeenOf(seen, stops.length),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              for (int i = 0; i < stops.length; i++)
                _TodayStop(
                  trip: trip,
                  stop: stops[i],
                  number: i + 1,
                  isNext: identical(stops[i], next),
                  label: stops[i].title.resolve(locale),
                ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  if (next != null)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.maroon,
                        foregroundColor: AppColors.warmWhite,
                      ),
                      onPressed: () => openExternal(
                        context,
                        mapsSearchUri(next!.mapsText),
                        failedMessage: l10n.placeMapsFailed,
                      ),
                      icon: const Icon(Icons.navigation_outlined),
                      label: Text(l10n.todayGoNext),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => openDayRoute(context, stops),
                    icon: const Icon(Icons.directions_outlined),
                    label: Text(l10n.todayRoute),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TodayStop extends ConsumerWidget {
  const _TodayStop({
    required this.trip,
    required this.stop,
    required this.number,
    required this.isNext,
    required this.label,
  });

  final Trip trip;
  final TripStop stop;
  final int number;
  final bool isNext;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool done = trip.isDone(stop);
    return Semantics(
      checked: done,
      label: label,
      child: InkWell(
        borderRadius: AppRadius.smallBorder,
        onTap: () => setStopSeen(context, ref, trip, stop, !done),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? AppColors.green : AppColors.warmWhite,
                  border: Border.all(
                    color: done
                        ? AppColors.green
                        : (isNext ? AppColors.gold : AppColors.border),
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.warmWhite,
                      )
                    : Text(
                        '$number',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.deepBrown,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    color: done ? AppColors.mutedBrown : AppColors.deepBrown,
                    decoration: done ? TextDecoration.lineThrough : null,
                    fontWeight: isNext ? FontWeight.w700 : null,
                  ),
                ),
              ),
              if (isNext)
                Text(
                  l10n.todayNext,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.terracotta,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Find a yatra for me" and "Scan a trip".
class YatraToolsRow extends StatelessWidget {
  const YatraToolsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget tile(IconData icon, String title, String body, VoidCallback onTap) =>
        Expanded(
          child: Material(
            color: AppColors.lightGold.withValues(alpha: 0.6),
            borderRadius: AppRadius.cardBorder,
            child: InkWell(
              borderRadius: AppRadius.cardBorder,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(icon, color: AppColors.maroon),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.deepBrown,
                      ),
                    ),
                    Text(
                      body,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          tile(
            Icons.travel_explore_rounded,
            l10n.finderTitle,
            l10n.finderTile,
            () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const YatraFinderScreen(),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          tile(
            Icons.qr_code_scanner_rounded,
            l10n.qrScanTitle,
            l10n.qrScanTile,
            () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TripScanScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

/// The switch for reminders before trips and saved fairs.
class RemindersTile extends ConsumerWidget {
  const RemindersTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool on = ref.watch(remindersOnProvider);
    return Material(
      color: AppColors.warmWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        value: on,
        activeThumbColor: AppColors.maroon,
        secondary: Icon(
          on ? Icons.notifications_active_outlined : Icons.notifications_none,
          color: AppColors.maroon,
        ),
        title: Text(l10n.remindTitle, style: AppTextStyles.title),
        subtitle: Text(
          l10n.remindBody,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        onChanged: (bool v) async {
          final ScaffoldMessengerState messenger = ScaffoldMessenger.of(
            context,
          );
          final bool now = await ref.read(remindersOnProvider.notifier).set(v);
          if (v && !now) {
            messenger.showSnackBar(SnackBar(content: Text(l10n.remindRefused)));
          }
        },
      ),
    );
  }
}
