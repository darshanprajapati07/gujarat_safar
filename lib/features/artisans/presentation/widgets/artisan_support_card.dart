import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/artisan_item.dart';
import '../../../../models/trip.dart';
import '../../../trips/presentation/add_to_trip.dart';

/// "Ways to support": workshop visits, custom orders, shipping, languages
/// and how to visit. Everything here was recorded with the artisan's
/// agreement; the card shows only what is set.
class ArtisanSupportCard extends ConsumerWidget {
  const ArtisanSupportCard({super.key, required this.item});

  final ArtisanItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? languages = item.languages?.resolve(locale);
    final String? visitNote = item.visitNote?.resolve(locale);

    final List<(IconData, String)> offers = <(IconData, String)>[
      if (item.offersVisits) (Icons.storefront_outlined, l10n.supportVisits),
      if (item.takesOrders)
        (Icons.design_services_outlined, l10n.supportOrders),
      if (item.shipsIndia) (Icons.local_shipping_outlined, l10n.supportShips),
      if (languages != null && languages.trim().isNotEmpty)
        (Icons.translate_rounded, l10n.supportLanguages(languages)),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(l10n.supportTitle, style: AppTextStyles.heritageH3),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (IconData icon, String label) in offers)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(icon, size: 20, color: AppColors.green),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(label, style: AppTextStyles.body)),
                ],
              ),
            ),
          if (visitNote != null && visitNote.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.lightGold,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.supportVisitNote,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.maroon,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(visitNote, style: AppTextStyles.body),
                ],
              ),
            ),
          ],
          if (item.offersVisits) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => showAddToTrip(
                  context,
                  ref,
                  TripStop(
                    kind: TripStopKind.artisan,
                    id: item.id,
                    title: item.name,
                    location: item.location,
                    image: item.photoUrl,
                  ),
                ),
                icon: const Icon(Icons.luggage_outlined),
                label: Text(l10n.supportPlanVisit),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.supportAgreed,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}
