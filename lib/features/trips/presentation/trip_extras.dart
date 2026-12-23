import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../models/trip.dart';
import '../../../models/visited_place.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../journey/application/want_to_go_controller.dart';
import '../../journey/presentation/yatra_diary_sheet.dart';
import '../application/stop_facts_provider.dart';
import '../application/trip_kit_controller.dart';
import '../application/trips_controller.dart';
import '../domain/trip_checks.dart';
import '../domain/trip_kit.dart';
import 'trip_kit_screen.dart';

/// Ticks [stop] off (or back on). A place or heritage site ticked off is
/// also marked "I've been there", leaves "Want to go", and offers a diary
/// note.
Future<void> setStopSeen(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
  TripStop stop,
  bool seen,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
  await ref.read(tripsProvider.notifier).setDone(trip.id, stop, seen);
  if (!seen || !stop.isPlace || stop.kind != TripStopKind.culture) return;
  final bool visited = ref.read(isPlaceVisitedProvider(stop.id));
  if (!visited) {
    final Map<String, StopFacts>? facts = ref.read(stopFactsProvider).value;
    await ref
        .read(visitedPlacesProvider.notifier)
        .toggle(
          stop.id,
          title: stop.title,
          location: stop.location,
          region: facts?[stop.id]?.region,
        );
    await ref.read(wantToGoProvider.notifier).remove(stop.id);
  }
  VisitedPlace? place;
  for (final VisitedPlace p in ref.read(visitedPlacesProvider)) {
    if (p.id == stop.id) place = p;
  }
  if (place == null || !context.mounted) return;
  final VisitedPlace found = place;
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.todaySeenSnack),
        action: SnackBarAction(
          label: l10n.todayAddNote,
          onPressed: () {
            if (context.mounted) showDiarySheet(context, found);
          },
        ),
      ),
    );
}

/// "about 120 km" for a day, from its stops' map points; null when too
/// few stops have one.
String? dayKmText(
  AppLocalizations l10n,
  List<TripStop> stops,
  Map<String, StopFacts>? facts,
) {
  if (facts == null || stops.length < 2) return null;
  final double km = dayKm(stops, facts);
  if (km < 1) return null;
  return l10n.tripDayKm((km / 5).round() * 5 < 5 ? 5 : (km / 5).round() * 5);
}

String _months(AppLocalizations l10n, List<int> months) {
  final DateFormat f = DateFormat.MMM(l10n.localeName);
  return <String>[for (final int m in months) f.format(DateTime(2000, m))]
      .join(', ');
}

String _dayMonth(AppLocalizations l10n, int month, int day) =>
    DateFormat.MMMMd(l10n.localeName).format(DateTime(2000, month, day));

/// The words for one check.
String checkText(AppLocalizations l10n, Locale locale, TripCheck c) {
  final String stop = c.stop?.resolve(locale) ?? '';
  final int day = (c.day ?? 0) + 1;
  return switch (c.kind) {
    CheckKind.noDates => l10n.checkNoDates,
    CheckKind.closed => l10n.checkClosed(
      stop,
      day,
      _dayMonth(l10n, c.permit!.closed!.fromMonth, c.permit!.closed!.fromDay),
      _dayMonth(l10n, c.permit!.closed!.toMonth, c.permit!.closed!.toDay),
    ),
    CheckKind.offSeason => l10n.checkOffSeason(
      stop,
      _months(l10n, c.months),
      day,
    ),
    CheckKind.longDay => l10n.checkLongDay(day, c.km ?? 0),
    CheckKind.longHop => l10n.checkLongHop(day, day + 1, c.km ?? 0),
    CheckKind.permit => switch (c.permit!.kind) {
      PermitKind.girSafari => l10n.checkPermitGir,
      PermitKind.velavadar => l10n.checkPermitVelavadar,
      PermitKind.whiteRann => l10n.checkPermitRann,
    },
    CheckKind.heat => l10n.checkHeat,
    CheckKind.monsoon => l10n.checkMonsoon,
    CheckKind.festival => l10n.checkFestival(c.festival!.title.resolve(locale)),
    CheckKind.temples => l10n.checkTemples,
  };
}

IconData _checkIcon(CheckKind k) => switch (k) {
  CheckKind.noDates => Icons.event_outlined,
  CheckKind.closed => Icons.block_rounded,
  CheckKind.offSeason => Icons.wb_sunny_outlined,
  CheckKind.longDay || CheckKind.longHop => Icons.route_outlined,
  CheckKind.permit => Icons.badge_outlined,
  CheckKind.heat => Icons.thermostat_rounded,
  CheckKind.monsoon => Icons.umbrella_outlined,
  CheckKind.festival => Icons.celebration_outlined,
  CheckKind.temples => Icons.temple_hindu_outlined,
};

/// "Before you go": what the app noticed about the trip's places, dates
/// and distances, warnings first.
class TripChecksCard extends ConsumerWidget {
  const TripChecksCard({super.key, required this.trip, this.during = const []});

  final Trip trip;
  final List<FestivalEvent> during;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    if (trip.stopCount == 0) return const SizedBox.shrink();
    final Map<String, StopFacts> facts =
        ref.watch(stopFactsProvider).value ?? const <String, StopFacts>{};
    final List<TripCheck> checks = tripChecks(trip, facts, during: during);
    final int warnings = checks
        .where((TripCheck c) => c.level == CheckLevel.warn)
        .length;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(
          color: warnings > 0 ? AppColors.terracotta : AppColors.border,
          width: warnings > 0 ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.fact_check_outlined, color: AppColors.maroon),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.checksTitle,
                    style: AppTextStyles.heritageH3.copyWith(
                      color: AppColors.maroon,
                    ),
                  ),
                ),
              ),
              if (warnings > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.terracotta,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    l10n.checksWarnings(warnings),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.warmWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (checks.isEmpty)
            Text(
              l10n.checksAllFine,
              style: AppTextStyles.body.copyWith(color: AppColors.green),
            ),
          for (final TripCheck c in checks)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    _checkIcon(c.kind),
                    size: 20,
                    color: c.level == CheckLevel.warn
                        ? AppColors.terracotta
                        : AppColors.mutedBrown,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          checkText(l10n, locale, c),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.deepBrown,
                          ),
                        ),
                        if (c.permit != null && c.kind == CheckKind.permit)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () => openExternal(
                              context,
                              Uri.parse(c.permit!.url),
                              failedMessage: l10n.checkLinkFailed,
                            ),
                            icon: const Icon(
                              Icons.open_in_new_rounded,
                              size: 18,
                            ),
                            label: Text(l10n.checkOfficialSite),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.checksNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

/// Packing, money and bookings for the trip, as three tiles.
class TripToolkitRow extends ConsumerWidget {
  const TripToolkitRow({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TripKit kit = ref.watch(tripKitProvider(trip.id));
    final int bookings =
        (ref.watch(tripBookingsProvider)[trip.id] ?? const <Booking>[]).length;
    final NumberFormat money = NumberFormat.decimalPattern('en_IN');
    void open(int tab) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripKitScreen(tripId: trip.id, initialTab: tab),
      ),
    );
    Widget tile(int tab, IconData icon, String title, String value) => Expanded(
      child: Material(
        color: AppColors.warmWhite,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => open(tab),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.xs,
            ),
            child: Column(
              children: <Widget>[
                Icon(icon, color: AppColors.maroon),
                const SizedBox(height: 2),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.deepBrown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  value,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    return Row(
      children: <Widget>[
        tile(
          0,
          Icons.backpack_outlined,
          l10n.kitPacking,
          kit.packing.isEmpty
              ? l10n.kitPackingStart
              : l10n.kitPackedOf(kit.packedCount, kit.packing.length),
        ),
        const SizedBox(width: AppSpacing.xs),
        tile(
          1,
          Icons.currency_rupee_rounded,
          l10n.kitBudget,
          kit.expenses.isEmpty
              ? l10n.kitBudgetStart
              : '₹${money.format(kit.total)}',
        ),
        const SizedBox(width: AppSpacing.xs),
        tile(
          2,
          Icons.confirmation_number_outlined,
          l10n.kitBookings,
          bookings == 0
              ? l10n.kitBookingsStart
              : l10n.kitBookingsCount(bookings),
        ),
      ],
    );
  }
}
