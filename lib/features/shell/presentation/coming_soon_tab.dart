import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../l10n/app_localizations.dart';

/// Clearly labelled placeholder for tabs whose phase hasn't been built yet.
class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: GSEmptyState(
            icon: icon,
            title: title,
            message: AppLocalizations.of(context).comingSoonBody,
          ),
        ),
      ),
    );
  }
}
