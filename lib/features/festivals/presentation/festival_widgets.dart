import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../models/festival_info.dart';
import '../domain/festival.dart';
import 'festival_art.dart';
import 'festival_presentation.dart';

void openFestival(BuildContext context, String id) =>
    context.push(AppRoutes.cultureItem(id));

/// The line under a festival's name: its tithi, else when in words, else
/// its English months.
String? whenLine(FestEntry e, AppLocalizations l10n, Locale locale) =>
    tithiText(e.info, l10n, locale) ??
    e.info.whenNote?.resolve(locale) ??
    (e.info.gregMonths.isEmpty
        ? null
        : gregMonthsText(e.info.gregMonths, locale));

/// A card on a shelf: the festival's picture, its name and its tithi.
class FestCard extends StatelessWidget {
  const FestCard({super.key, required this.entry, this.width = 156});

  final FestEntry entry;
  final double width;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = festInk(entry);
    final String? when = whenLine(entry, l10n, locale);
    final String? image = entry.image;
    final Widget art = image == null
        ? ColoredBox(
            color: Color.lerp(ink, Colors.white, 0.82)!,
            child: Center(
              child: GSFestMotif(motif: entry.info.motif, ink: ink, size: 74),
            ),
          )
        : GSNetworkImage(url: image, fit: BoxFit.cover, decodeWidth: 400);
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.warmWhite,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: ink.withValues(alpha: 0.35)),
        ),
        child: InkWell(
          onTap: () => openFestival(context, entry.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(height: 104, child: art),
              Container(height: 4, color: ink),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      entry.title.resolve(locale),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    if (when != null)
                      Text(
                        when,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(color: ink),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A horizontal shelf of festival cards.
class FestShelf extends StatelessWidget {
  const FestShelf({super.key, required this.entries, this.padding});

  final List<FestEntry> entries;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 104 + 4 + 16 + 72 * scale.clamp(1.0, 2.0),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) =>
            FestCard(entry: entries[i]),
      ),
    );
  }
}

/// A row in a list: picture, name, tithi, kind and place.
class FestTile extends StatelessWidget {
  const FestTile({super.key, required this.entry, this.next});

  final FestEntry entry;

  /// Its next official date, when the calendar has one.
  final FestivalEvent? next;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = festInk(entry);
    final String? when = whenLine(entry, l10n, locale);
    final String? place =
        entry.item.location?.resolve(locale) ??
        entry.info.people?.resolve(locale);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: AppColors.warmWhite,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => openFestival(context, entry.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                GSFestMotif(motif: entry.info.motif, ink: ink, size: 52),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.title.resolve(locale),
                        style: AppTextStyles.title,
                      ),
                      if (when != null)
                        Text(
                          when,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (place != null)
                        Text(
                          place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      if (next != null)
                        Text(
                          MaterialLocalizations.of(context)
                              .formatMediumDate(next!.startDate),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
                if (entry.kind case final FestKind k)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.xs),
                    child: Tooltip(
                      message: k.label(l10n),
                      child: Icon(k.icon, color: ink),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
