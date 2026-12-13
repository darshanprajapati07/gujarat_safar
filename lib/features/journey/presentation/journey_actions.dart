import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../application/journey_controller.dart';

/// Asks for confirmation, then clears the journey log. Saved items are not
/// touched.
Future<void> confirmClearJourney(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialog) => AlertDialog(
      title: Text(l10n.journeyClearTitle),
      content: Text(l10n.journeyClearBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(MaterialLocalizations.of(dialog).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(l10n.journeyClearConfirm),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await ref.read(journeyProvider.notifier).clear();
  }
}
