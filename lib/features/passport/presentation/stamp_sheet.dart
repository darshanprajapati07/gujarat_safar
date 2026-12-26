import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/visited_place.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../journey/application/want_to_go_controller.dart';
import '../application/check_in.dart';
import '../application/passport_provider.dart';
import '../domain/passport.dart';
import 'passport_card.dart';

/// A place that can be stamped, with where it is and how close the phone
/// must be to check in.
class StampTarget {
  const StampTarget({
    required this.id,
    required this.title,
    this.location,
    this.region,
    this.lat,
    this.lng,
    this.radiusKm = 1.5,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText? location;
  final Region? region;
  final double? lat;
  final double? lng;
  final double radiusKm;

  bool get hasPoint => lat != null && lng != null;
}

String formatKm(double km) =>
    km < 10 ? km.toStringAsFixed(1) : km.round().toString();

/// The sheet behind "Stamp my passport": check in on the spot, add a past
/// visit from memory, turn a remembered stamp gold, or remove the stamp.
Future<void> showStampSheet(
  BuildContext context,
  WidgetRef ref,
  StampTarget t,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final VisitedPlace? visit = ref
      .read(visitedPlacesProvider)
      .where((VisitedPlace p) => p.id == t.id)
      .firstOrNull;
  final _StampChoice? choice = await showModalBottomSheet<_StampChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              t.title.resolve(Localizations.localeOf(c)),
              style: AppTextStyles.heritageH3,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              visit == null
                  ? l10n.stampSheetIntro
                  : (visit.checkedIn
                        ? l10n.stampSheetGold
                        : l10n.stampSheetMemory),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (visit == null || !visit.checkedIn)
              _Option(
                icon: Icons.my_location_rounded,
                title: visit == null ? l10n.stampCheckIn : l10n.stampMakeGold,
                subtitle: t.hasPoint
                    ? l10n.stampCheckInSub(formatKm(t.radiusKm))
                    : l10n.stampNoPoint,
                primary: true,
                onTap: t.hasPoint
                    ? () => Navigator.of(c).pop(_StampChoice.checkIn)
                    : null,
              ),
            if (visit == null)
              _Option(
                icon: Icons.history_edu_rounded,
                title: l10n.stampFromMemory,
                subtitle: l10n.stampFromMemorySub,
                onTap: () => Navigator.of(c).pop(_StampChoice.memory),
              ),
            if (visit != null)
              _Option(
                icon: Icons.delete_outline_rounded,
                title: l10n.stampRemove,
                subtitle: l10n.stampRemoveSub,
                danger: true,
                onTap: () => Navigator.of(c).pop(_StampChoice.remove),
              ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _StampChoice.checkIn:
      await _checkIn(context, ref, t);
    case _StampChoice.memory:
      await _stamp(context, ref, t, checkedIn: false);
    case _StampChoice.remove:
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      await ref
          .read(visitedPlacesProvider.notifier)
          .toggle(t.id, title: t.title, location: t.location, region: t.region);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.visitedRemoved)));
  }
}

enum _StampChoice { checkIn, memory, remove }

Future<void> _checkIn(
  BuildContext context,
  WidgetRef ref,
  StampTarget t,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final LocationReader reader = ref.read(locationReaderProvider);
  final NavigatorState nav = Navigator.of(context);
  bool waiting = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext c) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: <Widget>[
            const GSGarbaLoader(size: 48),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(l10n.stampLocating)),
          ],
        ),
      ),
    ),
  ).whenComplete(() => waiting = false);
  final LocationFix fix = await reader.read();
  if (waiting) nav.pop();
  if (!context.mounted) return;
  final CheckIn r = judgeCheckIn(
    fix,
    lat: t.lat!,
    lng: t.lng!,
    radiusKm: t.radiusKm,
  );
  switch (r) {
    case CheckedIn():
      await _stamp(context, ref, t, checkedIn: true);
    case TooFar(:final double km):
      final bool? memory = await showDialog<bool>(
        context: context,
        builder: (BuildContext c) => AlertDialog(
          title: Text(l10n.stampTooFarTitle),
          content: Text(l10n.stampTooFar(formatKm(km), formatKm(t.radiusKm))),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: Text(l10n.stampOk),
            ),
            if (!ref.read(isPlaceVisitedProvider(t.id)))
              FilledButton(
                onPressed: () => Navigator.of(c).pop(true),
                child: Text(l10n.stampFromMemory),
              ),
          ],
        ),
      );
      if (memory == true && context.mounted) {
        await _stamp(context, ref, t, checkedIn: false);
      }
    case NoLocation(:final LocationProblem problem):
      final String text = switch (problem) {
        LocationProblem.serviceOff => l10n.stampServiceOff,
        LocationProblem.denied => l10n.stampDenied,
        LocationProblem.deniedForever => l10n.stampDeniedForever,
        LocationProblem.failed => l10n.stampFailed,
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(text),
            action: problem == LocationProblem.deniedForever
                ? SnackBarAction(
                    label: l10n.stampOpenSettings,
                    onPressed: reader.openSettings,
                  )
                : null,
          ),
        );
  }
}

/// Saves the stamp, says so, and celebrates any collection or region the
/// stamp completed.
Future<void> _stamp(
  BuildContext context,
  WidgetRef ref,
  StampTarget t, {
  required bool checkedIn,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final Passport before = ref.read(passportProvider);
  await ref
      .read(visitedPlacesProvider.notifier)
      .stamp(
        t.id,
        title: t.title,
        location: t.location,
        region: t.region,
        checkedIn: checkedIn,
      );
  await ref.read(wantToGoProvider.notifier).remove(t.id);
  if (!context.mounted) return;
  final Passport after = ref.read(passportProvider);
  final Locale locale = Localizations.localeOf(context);
  final Set<String> wasDone = <String>{
    for (final CollectionProgress c in before.completed) c.collection.id,
  };
  final List<String> done = <String>[
    for (final CollectionProgress c in after.completed)
      if (!wasDone.contains(c.collection.id))
        collectionName(l10n, c.collection, locale),
    for (final RegionVisa v in after.visas)
      if (v.complete &&
          !before.visas.any(
            (RegionVisa b) => b.region == v.region && b.complete,
          ))
        v.region.label(l10n),
  ];
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          checkedIn
              ? l10n.stampGoldDone(t.title.resolve(locale))
              : l10n.stampMemoryDone(t.title.resolve(locale)),
        ),
      ),
    );
  for (final String name in done) {
    if (!context.mounted) return;
    await showPassportCard(context, achievement: name);
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool primary;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color fg = danger
        ? AppColors.maroon
        : (primary ? AppColors.warmWhite : AppColors.deepBrown);
    final Color bg = primary ? AppColors.maroon : AppColors.cream;
    final bool off = onTap == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: off ? AppColors.cream : bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Icon(icon, color: off ? AppColors.mutedBrown : fg, size: 28),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: off ? AppColors.mutedBrown : fg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: off
                              ? AppColors.mutedBrown
                              : (primary
                                    ? AppColors.lightGold
                                    : AppColors.mutedBrown),
                        ),
                      ),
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
