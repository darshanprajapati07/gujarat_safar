import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// "Sources" list shown at the bottom of detail pages.
class GSReferences extends StatelessWidget {
  const GSReferences({super.key, required this.references});

  final List<String> references;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            AppLocalizations.of(context).cultureSectionReferences,
            style: AppTextStyles.title,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final String reference in references)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Text(
              reference,
              style:
              AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
            ),
          ),
      ],
    );
  }
}