import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/visited_place.dart';
import '../application/visited_places_controller.dart';

/// Formats a visit date in the app language, e.g. "12 Dec 2026".
String formatVisitDate(BuildContext context, DateTime date) {
  final String locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat.yMMMd(locale).format(date);
  } catch (_) {
    return DateFormat.yMMMd().format(date);
  }
}

/// "I've been here" toggle shown on place pages. Marked places become the
/// travel diary on the Journey tab.
class VisitedButton extends ConsumerWidget {
  const VisitedButton({
    super.key,
    required this.placeId,
    required this.title,
    this.location,
  });

  final String placeId;
  final LocalizedText title;
  final LocalizedText? location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VisitedPlace? visit = ref
        .watch(visitedPlacesProvider)
        .where((VisitedPlace p) => p.id == placeId)
        .firstOrNull;

    Future<void> toggle() => ref
        .read(visitedPlacesProvider.notifier)
        .toggle(placeId, title: title, location: location);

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
