import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';

/// The Maps link for a place: a plain search, so it opens the Maps app when
/// installed and the browser otherwise. Uses [CultureItem.mapQuery] when the
/// content team set one, else the English (or Gujarati) title and location.
Uri placeMapsUri(CultureItem item) {
  String pick(LocalizedText t) =>
      (t.en != null && t.en!.trim().isNotEmpty) ? t.en! : t.gu;
  final String query = item.mapQuery?.trim().isNotEmpty == true
      ? item.mapQuery!.trim()
      : <String>[
          pick(item.title),
          if (item.location != null) pick(item.location!),
        ].join(', ');
  return Uri.https('www.google.com', '/maps/search/', <String, String>{
    'api': '1',
    'query': query,
  });
}

/// "Plan your visit": best time, timings, entry and how to reach (each only
/// if known), and an Open in Maps button.
class PlaceVisitCard extends StatelessWidget {
  const PlaceVisitCard({super.key, required this.item});

  final CultureItem item;

  Future<void> _openMaps(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String failed = AppLocalizations.of(context).placeMapsFailed;
    bool ok = false;
    try {
      ok = await launchUrl(
        placeMapsUri(item),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<(IconData, String, LocalizedText?)> rows =
        <(IconData, String, LocalizedText?)>[
      (Icons.wb_sunny_outlined, l10n.placeBestTime, item.bestTime),
      (Icons.schedule_rounded, l10n.placeTimings, item.timings),
      (Icons.confirmation_number_outlined, l10n.placeEntry, item.entry),
      (Icons.directions_outlined, l10n.placeHowToReach, item.howToReach),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(l10n.placeVisitTitle, style: AppTextStyles.title),
          ),
          for (final (IconData icon, String label, LocalizedText? value)
              in rows)
            if (value != null && value.resolve(locale).trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(icon, size: 20, color: AppColors.maroon),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            label,
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.mutedBrown),
                          ),
                          Text(
                            value.resolve(locale),
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.deepBrown),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => _openMaps(context),
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.placeOpenMaps),
            ),
          ),
        ],
      ),
    );
  }
}
