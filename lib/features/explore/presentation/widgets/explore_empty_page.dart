import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/gs_empty_state.dart';
import '../../../../l10n/app_localizations.dart';

/// A category or region page before any verified content exists.
class ExploreEmptyPage extends StatelessWidget {
  const ExploreEmptyPage({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: GSEmptyState(
            icon: icon,
            title: AppLocalizations.of(context).exploreEmptyTitle,
            message: message,
          ),
        ),
      ),
    );
  }
}
