import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/place_info.dart';
import '../domain/places.dart';
import 'places_art.dart';
import 'places_presentation.dart';

void openPlace(BuildContext context, String id) =>
    context.push(AppRoutes.cultureItem(id));

/// The line under a place's name: its town and district.
String? plLine(PlEntry e, Locale locale) {
  final List<String> parts = <String>[
    if ((e.info.city ?? e.item.location) case final c?) c.resolve(locale),
    if (e.info.district case final d?)
      if (d.resolve(locale) !=
          (e.info.city ?? e.item.location)?.resolve(locale))
        d.resolve(locale),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// A small coloured badge: national park, Ramsar, Jyotirlinga.
class PlBadgePill extends StatelessWidget {
  const PlBadgePill({super.key, required this.badge, this.dark = false});

  final PlBadge badge;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1F5E78) : AppColors.lightGold,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            badge.icon,
            size: 12,
            color: dark ? AppColors.warmWhite : AppColors.deepBrown,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              badge.label(l10n),
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.overline.copyWith(
                color: dark ? AppColors.warmWhite : AppColors.deepBrown,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Twelve beads for the months; the good ones filled in the place's
/// colour, this month ringed.
class PlMonthStrip extends StatelessWidget {
  const PlMonthStrip({
    super.key,
    required this.months,
    required this.ink,
    this.now,
  });

  final List<int> months;
  final Color ink;
  final int? now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String good = <String>[
      for (final int m in months) monthShort(l10n, m),
    ].join(', ');
    return Semantics(
      label: l10n.plBestMonthsSaid(good),
      child: ExcludeSemantics(
        child: Row(
          children: <Widget>[
            for (int m = 1; m <= 12; m++)
              Expanded(
                child: Column(
                  children: <Widget>[
                    Container(
                      height: 22,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: months.contains(m)
                            ? ink
                            : ink.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(5),
                        border: m == now
                            ? Border.all(color: AppColors.gold, width: 2.5)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      child: Text(
                        monthShort(l10n, m),
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          color: months.contains(m)
                              ? AppColors.deepBrown
                              : AppColors.mutedBrown,
                          fontWeight: months.contains(m)
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A card on a shelf: picture, name, town and its first badge.
class PlCard extends StatelessWidget {
  const PlCard({super.key, required this.entry, this.width = 160, this.note});

  final PlEntry entry;
  final double width;

  /// Shown under the town, e.g. a distance.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = plInk(entry);
    final String? line = plLine(entry, locale);
    final String? image = entry.image;
    final Widget art = image == null
        ? DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color.lerp(ink, Colors.white, 0.9)!,
                  Color.lerp(ink, Colors.white, 0.72)!,
                ],
              ),
            ),
            child: Center(
              child: GSPlMotif(motif: plMotif(entry), ink: ink, size: 64),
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
          onTap: () => openPlace(context, entry.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 104,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    art,
                    if (entry.info.badges.firstOrNull case final PlBadge b)
                      Positioned(
                        top: 6,
                        left: 6,
                        right: 6,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: PlBadgePill(badge: b, dark: true),
                        ),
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
                    Text(
                      note ?? line ?? entry.kind?.label(l10n) ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: ink,
                        fontWeight: note == null
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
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

/// A horizontal shelf of place cards, with optional notes.
class PlShelf extends StatelessWidget {
  const PlShelf({super.key, required this.entries, this.padding, this.notes});

  final List<PlEntry> entries;
  final EdgeInsets? padding;

  /// One note per entry, e.g. distances; or null.
  final List<String>? notes;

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
            PlCard(entry: entries[i], note: notes?[i]),
      ),
    );
  }
}

/// A row in a list: picture, name, town, kind and badges.
class PlTile extends StatelessWidget {
  const PlTile({super.key, required this.entry, this.trailing});

  final PlEntry entry;

  /// Shown at the end, e.g. a distance.
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = plInk(entry);
    final String? line = plLine(entry, locale);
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
          onTap: () => openPlace(context, entry.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Color.lerp(ink, Colors.white, 0.88),
                    shape: BoxShape.circle,
                  ),
                  child: GSPlMotif(motif: plMotif(entry), ink: ink, size: 40),
                ),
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
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (entry.kind case final PlKind k)
                            Text(
                              k.label(l10n),
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          for (final PlBadge b in entry.info.badges)
                            PlBadgePill(badge: b),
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
