import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/analytics/analytics_consent_controller.dart';
import '../../../services/firebase/firebase_providers.dart';

/// Asks once, with two equally weighted choices, whether usage statistics and
/// crash reports may be collected. Does nothing when Firebase is unavailable
/// or the user has already chosen.
class ConsentPromptGate extends ConsumerStatefulWidget {
  const ConsentPromptGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConsentPromptGate> createState() => _ConsentPromptGateState();
}

class _ConsentPromptGateState extends ConsumerState<ConsentPromptGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bool available = ref.read(firebaseAvailableProvider);
      final bool? consent = ref.read(analyticsConsentProvider);
      if (available && consent == null) _ask();
    });
  }

  Future<void> _ask() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? choice = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialog) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(l10n.analyticsPromptTitle),
          content: Text(l10n.analyticsPromptBody),
          actions: <Widget>[
            OutlinedButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(l10n.analyticsDeny),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(l10n.analyticsAllow),
            ),
          ],
        ),
      ),
    );
    if (choice != null && mounted) {
      await ref.read(analyticsConsentProvider.notifier).set(choice);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
