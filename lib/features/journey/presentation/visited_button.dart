import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/visited_place.dart';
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
  });

  final String placeId;
  final LocalizedText title;
  final LocalizedText? location;
  final Region? region;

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

/// "I've been here" toggle. Marked places become the travel diary and the
/// passport's stamps on the Yatra tab.
class VisitedButton extends ConsumerWidget {
  const VisitedButton({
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
    final VisitedPlace? visit = ref
        .watch(visitedPlacesProvider)
        .where((VisitedPlace p) => p.id == placeId)
        .firstOrNull;

    Future<void> toggle() async {
      await ref
          .read(visitedPlacesProvider.notifier)
          .toggle(placeId, title: title, location: location, region: region);
      await ref.read(wantToGoProvider.notifier).remove(placeId);
    }

    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.fast),
      child: visit == null
          ? OutlinedButton.icon(
              key: const ValueKey<bool>(false),
              onPressed: toggle,
              icon: const Icon(Icons.flag_outlined),
              label: Text(l10n.visitedMark),
            )
          : Semantics(
              hint: l10n.visitedRemoveHint,
              child: FilledButton.icon(
                key: const ValueKey<bool>(true),
                onPressed: () async {
                  final ScaffoldMessengerState? messenger =
                      ScaffoldMessenger.maybeOf(context);
                  await toggle();
                  messenger
                    ?..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text(l10n.visitedRemoved)),
                    );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: AppColors.warmWhite,
                ),
                icon: const Icon(Icons.flag_rounded),
                label: Text(
                  l10n.visitedOn(formatVisitDate(context, visit.visitedOn)),
                ),
              ),
            ),
    );
  }
}
