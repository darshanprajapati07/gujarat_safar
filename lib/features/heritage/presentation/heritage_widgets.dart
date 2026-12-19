import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/heritage_info.dart';
import '../domain/heritage.dart';
import 'heritage_art.dart';
import 'heritage_presentation.dart';

void openHeritage(BuildContext context, String id) =>
    context.push(AppRoutes.cultureItem(id));

/// The line under a site's name: its town and when it was built.
String? herLine(HerEntry e, Locale locale) {
  final List<String> parts = <String>[
    if ((e.info.city ?? e.item.location) case final c?) c.resolve(locale),
    if (e.info.built case final b?) b.resolve(locale),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// A small badge for World Heritage sites.
class UnescoBadge extends StatelessWidget {
  const UnescoBadge({super.key, this.year});

  final int? year;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.blue,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.gold),
      ),
      child: Text(
        year == null ? 'UNESCO' : 'UNESCO ${localDigits(year!, locale)}',
        style: AppTextStyles.overline.copyWith(color: AppColors.warmWhite),
      ),
    );
  }
}

/// A card on a shelf: picture, name, town and age.
class HerCard extends StatelessWidget {
  const HerCard({super.key, required this.entry, this.width = 160});

  final HerEntry entry;
  final double width;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final Color ink = herInk(entry);
    final String? line = herLine(entry, locale);
    final String? image = entry.image;
    final Widget art = image == null
        ? ColoredBox(
            color: Color.lerp(ink, Colors.white, 0.84)!,
            child: Center(
              child: GSHerMotif(motif: herMotif(entry), ink: ink, size: 66),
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
          onTap: () => openHeritage(context, entry.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 104,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    art,
                    if (entry.isUnesco)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: UnescoBadge(year: entry.info.statusYear),
                      ),
                  ],
                ),
              ),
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
                    if (line != null)
                      Text(
                        line,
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

/// A horizontal shelf of site cards.
class HerShelf extends StatelessWidget {
  const HerShelf({super.key, required this.entries, this.padding});

  final List<HerEntry> entries;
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
            HerCard(entry: entries[i]),
      ),
    );
  }
}

/// A row in a list: picture, name, town, age and kind.
class HerTile extends StatelessWidget {
  const HerTile({super.key, required this.entry, this.trailing});

  final HerEntry entry;

  /// Shown at the end instead of the kind, e.g. a distance.
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = herInk(entry);
    final String? line = herLine(entry, locale);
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
          onTap: () => openHeritage(context, entry.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                GSHerMotif(motif: herMotif(entry), ink: ink, size: 46),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.title.resolve(locale),
                        style: AppTextStyles.title,
                      ),
                      if (line != null)
                        Text(
                          line,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      Wrap(
                        spacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (entry.kind case final HerKind k)
                            Text(
                              k.label(l10n),
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          if (entry.isUnesco)
                            UnescoBadge(year: entry.info.statusYear),
                        ],
                      ),
                    ],
                  ),
                ),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.xs),
                    child: Text(
                      trailing!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.green,
                        fontWeight: FontWeight.w700,
                      ),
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
