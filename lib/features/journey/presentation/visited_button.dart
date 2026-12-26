import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/heritage_info.dart';
import '../../../models/place_info.dart';
import '../../../models/visited_place.dart';
import '../../passport/application/check_in.dart';
import '../../passport/presentation/stamp_sheet.dart';
import '../application/visited_places_controller.dart';
import '../application/want_to_go_controller.dart';

/// Formats a visit date in the app language, e.g. "12 Dec 2026".
String formatVisitDate(BuildContext context, DateTime date) {
  final String locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat.yMMMd(locale).format(date);
  } catch (_) {
    return DateFormat.yMMMd().format(date);
  }
}

/// "Want to go" and "I've been here" on place and heritage pages. Both lists
/// live on the Yatra tab; marking a visit takes the place off "Want to go".
class PlaceMarkButtons extends StatelessWidget {
  const PlaceMarkButtons({
    super.key,
    required this.placeId,
    required this.title,
    this.location,
    this.region,
    this.lat,
    this.lng,
    this.placeKind,
    this.heritageKind,
  });

  final String placeId;
  final LocalizedText title;
  final LocalizedText? location;
  final Region? region;
  final double? lat;
  final double? lng;
  final PlKind? placeKind;
  final HerKind? heritageKind;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: <Widget>[
      WantToGoButton(
        placeId: placeId,
        title: title,
        location: location,
        region: region,
      ),
      VisitedButton(
        placeId: placeId,
        title: title,
        location: location,
        region: region,
        lat: lat,
        lng: lng,
        placeKind: placeKind,
        heritageKind: heritageKind,
      ),
    ],
  );
}

/// "Want to go" toggle: keeps the place on the Yatra tab's list.
class WantToGoButton extends ConsumerWidget {
  const WantToGoButton({
    super.key,
    required this.placeId,
    required this.title,
    this.location,
    this.region,
  });

  final String placeId;
  final LocalizedText title;
  final LocalizedText? location;
  final Region? region;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool wanted = ref.watch(isWantedProvider(placeId));
    final bool visited = ref.watch(isPlaceVisitedProvider(placeId));
    if (visited) return const SizedBox.shrink();
    Future<void> toggle() async {
      final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
        context,
      );
      final bool ok = await ref
          .read(wantToGoProvider.notifier)
          .toggle(placeId, title: title, location: location, region: region);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              !ok
                  ? l10n.yatraWantFull(WantToGoController.maxPlaces)
                  : (wanted ? l10n.yatraWantRemoved : l10n.yatraWantAdded),
            ),
          ),
        );
    }

    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.fast),
      child: wanted
          ? FilledButton.tonalIcon(
              key: const ValueKey<bool>(true),
              onPressed: toggle,
              icon: const Icon(Icons.bookmark_rounded),
              label: Text(l10n.yatraWantOn),
            )
          : OutlinedButton.icon(
              key: const ValueKey<bool>(false),
              onPressed: toggle,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(l10n.yatraWantMark),
            ),
    );
  }
}

/// "Stamp my passport" on place and heritage pages. A stamp is either a
/// check-in, made on the spot when the phone is near the place's map point
/// (gold), or a visit added from memory (outline). A remembered stamp can
/// be turned gold later by checking in there. Stamped places become the
/// travel diary and the passport's stamps on the Yatra tab.
class VisitedButton extends ConsumerWidget {
  const VisitedButton({
    super.key,
    required this.placeId,
    required this.title,
    this.location,
    this.region,
    this.lat,
    this.lng,
    this.placeKind,
    this.heritageKind,
  });

  final String placeId;
  final LocalizedText title;
  final LocalizedText? location;
  final Region? region;
  final double? lat;
  final double? lng;
  final PlKind? placeKind;
  final HerKind? heritageKind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VisitedPlace? visit = ref
        .watch(visitedPlacesProvider)
        .where((VisitedPlace p) => p.id == placeId)
        .firstOrNull;
    final StampTarget target = StampTarget(
      id: placeId,
      title: title,
      location: location,
      region: region,
      lat: lat,
      lng: lng,
      radiusKm: checkInRadiusKm(place: placeKind, heritage: heritageKind),
    );

    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.fast),
      child: visit == null
          ? OutlinedButton.icon(
              key: const ValueKey<String>('none'),
              onPressed: () => showStampSheet(context, ref, target),
              icon: const Icon(Icons.approval_outlined),
              label: Text(l10n.stampButton),
            )
          : Semantics(
              hint: l10n.stampManageHint,
              child: FilledButton.icon(
                key: ValueKey<String>(visit.checkedIn ? 'gold' : 'memory'),
                onPressed: () => showStampSheet(context, ref, target),
                style: FilledButton.styleFrom(
                  backgroundColor: visit.checkedIn
                      ? AppColors.gold
                      : AppColors.green,
                  foregroundColor: visit.checkedIn
                      ? AppColors.deepBrown
                      : AppColors.warmWhite,
                ),
                icon: Icon(
                  visit.checkedIn ? Icons.verified_rounded : Icons.flag_rounded,
                ),
                label: Text(
                  visit.checkedIn
                      ? l10n.stampCheckedInOn(
                          formatVisitDate(context, visit.visitedOn),
                        )
                      : l10n.stampRememberedOn(
                          formatVisitDate(context, visit.visitedOn),
                        ),
                ),
              ),
            ),
    );
  }
}
