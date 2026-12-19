import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/local_products.dart';
import 'lp_art.dart';
import 'lp_presentation.dart';

/// A round wax-seal badge for products with a Geographical Indication.
class GiSeal extends StatelessWidget {
  const GiSeal({super.key, required this.number, this.compact = false});

  final int number;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.lpGiNumber(localDigits(number, locale)),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 2 : 3,
        ),
        decoration: BoxDecoration(
          color: AppColors.maroon,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.gold, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.verified, size: 12, color: AppColors.gold),
            const SizedBox(width: 3),
            Text(
              compact ? 'GI' : 'GI ${localDigits(number, locale)}',
              style: AppTextStyles.overline.copyWith(
                color: AppColors.warmWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The picture for a product: its photo, else its motif on a pale ground.
Widget lpArt(LpEntry e, {double motifSize = 66}) {
  final Color ink = lpInk(e);
  final String? image = e.image;
  if (image != null) {
    return GSNetworkImage(url: image, fit: BoxFit.cover, decodeWidth: 400);
  }
  return ColoredBox(
    color: Color.lerp(ink, Colors.white, 0.84)!,
    child: Center(
      child: GSLpMotif(motif: lpMotif(e), ink: ink, size: motifSize),
    ),
  );
}

/// A card on a shelf: picture, name and where it is from.
class LpCard extends StatelessWidget {
  const LpCard({super.key, required this.entry, this.width = 160});

  final LpEntry entry;
  final double width;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final Color ink = lpInk(entry);
    final String? line = lpLine(entry, locale);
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
          onTap: () => openProduct(context, entry.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 104,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    lpArt(entry),
                    if (entry.info.giNo case final int n)
                      Positioned(top: 6, left: 6, child: GiSeal(number: n)),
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

/// A horizontal shelf of product cards.
class LpShelf extends StatelessWidget {
  const LpShelf({super.key, required this.entries, this.padding});

  final List<LpEntry> entries;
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
        itemBuilder: (BuildContext context, int i) => LpCard(entry: entries[i]),
      ),
    );
  }
}

/// A row in a list: motif, name, where from, and its kind or GI seal.
class LpTile extends StatelessWidget {
  const LpTile({super.key, required this.entry});

  final LpEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = lpInk(entry);
    final String? line = lpLine(entry, locale);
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
          onTap: () => openProduct(context, entry.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                GSLpMotif(motif: lpMotif(entry), ink: ink, size: 46),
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
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      if (entry.kind case final k?)
                        Text(
                          k.label(l10n),
                          style: AppTextStyles.caption.copyWith(color: ink),
                        ),
                    ],
                  ),
                ),
                if (entry.info.giNo case final int n) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  GiSeal(number: n, compact: true),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
