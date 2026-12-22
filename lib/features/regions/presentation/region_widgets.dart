import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../../heritage/presentation/heritage_art.dart'
    show GSHeritageMap, MapDot;
import '../application/region_content.dart';

/// Each region's own ink and textile border, for its page.
Color regionInk(Region r) => switch (r) {
  Region.kutch => AppColors.maroon,
  Region.northGujarat => AppColors.darkMaroon,
  Region.centralGujarat => AppColors.deepBrown,
  Region.eastGujarat => AppColors.terracotta,
  Region.saurashtra => AppColors.green,
  Region.southGujarat => AppColors.blue,
};

CraftPattern regionBand(Region r) => switch (r) {
  Region.kutch => CraftPattern.ajrakh,
  Region.northGujarat => CraftPattern.patola,
  Region.centralGujarat => CraftPattern.kairi,
  Region.eastGujarat => CraftPattern.lippan,
  Region.saurashtra => CraftPattern.bandhani,
  Region.southGujarat => CraftPattern.sankheda,
};

/// Numbers in the Indian way: 20,90,313.
String regionNumber(int n) => NumberFormat.decimalPattern('en_IN').format(n);

String regionDate(DateTime d, Locale locale) =>
    DateFormat.yMMMd(locale.toLanguageTag()).format(d);

String shelfLabel(RegionShelf s, AppLocalizations l10n) => switch (s) {
  RegionShelf.places => l10n.catPlaces,
  RegionShelf.heritage => l10n.catHeritage,
  RegionShelf.festivals => l10n.catFestivals,
  RegionShelf.food => l10n.catFood,
  RegionShelf.stalls => l10n.stallsTitle,
  RegionShelf.crafts => l10n.catLocalProducts,
  RegionShelf.dances => l10n.catFolkDance,
  RegionShelf.people => l10n.regionShelfPeople,
  RegionShelf.makers => l10n.regionSectionArtisans,
};

/// A section title with a small diya-like dot in the region's ink.
class RegionHeading extends StatelessWidget {
  const RegionHeading({super.key, required this.title, required this.ink});

  final String title;
  final Color ink;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.gold,
            shape: BoxShape.circle,
            border: Border.all(color: ink, width: 2),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppTextStyles.heritageH3.copyWith(color: ink),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The region's key figures: districts, area and people.
class RegionFigures extends StatelessWidget {
  const RegionFigures({super.key, required this.info, required this.ink});

  final RegionInfo info;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(String, String)> figs = <(String, String)>[
      if (info.districts.isNotEmpty)
        ('${info.districts.length}', l10n.regionFigDistricts),
      if (info.areaKm2 case final int a) (regionNumber(a), l10n.regionFigArea),
      if (info.people2011 case final int p)
        (regionNumber(p), l10n.regionFigPeople),
    ];
    if (figs.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: AppDecorations.card(color: AppColors.lightGold),
      child: Row(
        children: <Widget>[
          for (final (String n, String label) in figs)
            Expanded(
              child: Semantics(
                label: '$n $label',
                excludeSemantics: true,
                child: Column(
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        n,
                        style: AppTextStyles.h3.copyWith(color: ink),
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Paragraphs, one after another.
class RegionParas extends StatelessWidget {
  const RegionParas({super.key, required this.paras});

  final List<LocalizedText> paras;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final LocalizedText p in paras)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(p.resolve(locale), style: AppTextStyles.bodyLarge),
          ),
      ],
    );
  }
}

/// A short list with a small mark before each line.
class RegionBullets extends StatelessWidget {
  const RegionBullets({
    super.key,
    required this.items,
    required this.icon,
    required this.ink,
  });

  final List<LocalizedText> items;
  final IconData icon;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final LocalizedText t in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 18, color: ink),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(t.resolve(locale), style: AppTextStyles.body),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The timeline, oldest first, on a thread with a gold bead at each step.
class RegionTimeline extends StatelessWidget {
  const RegionTimeline({super.key, required this.steps, required this.ink});

  final List<RegionStep> steps;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 24,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 2,
                        height: 6,
                        color: i == 0 ? Colors.transparent : ink,
                      ),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                          border: Border.all(color: ink, width: 2.5),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 2,
                          color: i == steps.length - 1
                              ? Colors.transparent
                              : ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          steps[i].when.resolve(locale),
                          style: AppTextStyles.caption.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].text.resolve(locale),
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One district: its name, headquarters, when formed, size and people.
class RegionDistrictCard extends StatelessWidget {
  const RegionDistrictCard({
    super.key,
    required this.district,
    required this.ink,
    this.chosen = false,
    this.onTap,
  });

  final RegionDistrict district;
  final Color ink;
  final bool chosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final RegionDistrict d = district;
    final List<String> lines = <String>[
      if (d.hq case final LocalizedText hq)
        l10n.regionDistrictHq(hq.resolve(locale)),
      if (d.formed case final DateTime f)
        l10n.regionDistrictFormed(regionDate(f, locale)),
      if (d.areaKm2 case final int a) l10n.regionDistrictArea(regionNumber(a)),
      if (d.people2011 case final int p)
        l10n.regionDistrictPeople(regionNumber(p)),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: chosen ? AppColors.lightGold : AppColors.warmWhite,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(
            color: chosen ? ink : AppColors.border,
            width: chosen ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Color.lerp(ink, Colors.white, 0.85),
                  child: Text(
                    _initial(d.name.resolve(locale)),
                    style: AppTextStyles.title.copyWith(color: ink),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(d.name.resolve(locale), style: AppTextStyles.title),
                      for (final String line in lines)
                        Text(
                          line,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _initial(String s) {
    final List<int> r = s.trim().runes.toList();
    if (r.isEmpty) return '?';
    // Keep a following vowel sign with the letter.
    final int take = r.length > 1 && r[1] >= 0x0ABC && r[1] <= 0x0ACD ? 2 : 1;
    return String.fromCharCodes(r.take(take));
  }
}

/// The district headquarters on the map of Gujarat; tap one to pick it.
class RegionMap extends StatelessWidget {
  const RegionMap({
    super.key,
    required this.districts,
    required this.ink,
    required this.chosen,
    required this.onPick,
  });

  /// Only districts with a map point.
  final List<RegionDistrict> districts;
  final Color ink;
  final int? chosen;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            label: l10n.regionMapTitle,
            child: GSHeritageMap(
              dots: <MapDot>[
                for (final RegionDistrict d in districts)
                  (lat: d.lat!, lng: d.lng!, colour: ink, big: true),
              ],
              chosen: chosen,
              onTap: onPick,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.regionMapHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

/// A row of cards for one kind of thing from the region.
class RegionShelfRow extends StatelessWidget {
  const RegionShelfRow({
    super.key,
    required this.shelf,
    required this.things,
    required this.ink,
  });

  final RegionShelf shelf;
  final List<RegionThing> things;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(shelf.icon, size: 20, color: ink),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(shelfLabel(shelf, l10n), style: AppTextStyles.title),
            ),
            Text(
              l10n.regionShelfCount(things.length),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: things.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (BuildContext context, int i) => _ThingCard(
              thing: things[i],
              icon: shelf.icon,
              ink: ink,
              locale: locale,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThingCard extends StatelessWidget {
  const _ThingCard({
    required this.thing,
    required this.icon,
    required this.ink,
    required this.locale,
  });

  final RegionThing thing;
  final IconData icon;
  final Color ink;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final Widget art = ColoredBox(
      color: Color.lerp(ink, Colors.white, 0.86)!,
      child: Center(child: Icon(icon, size: 36, color: ink)),
    );
    return SizedBox(
      width: 140,
      child: Material(
        color: AppColors.warmWhite,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: () => context.push(thing.route),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 90,
                child: thing.image == null
                    ? art
                    : GSNetworkImage(
                        url: thing.image!,
                        decodeWidth: 280,
                        placeholder: art,
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        thing.title.resolve(locale),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepBrown,
                        ),
                      ),
                      if (thing.where case final LocalizedText w)
                        Text(
                          w.resolve(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(color: ink),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Did you know" facts, each on a small card with a gold edge.
class RegionFacts extends StatelessWidget {
  const RegionFacts({super.key, required this.facts, required this.ink});

  final List<LocalizedText> facts;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final LocalizedText f in facts)
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            clipBehavior: Clip.antiAlias,
            decoration: AppDecorations.card(shadows: const <BoxShadow>[]),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(width: 4, color: AppColors.gold),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(Icons.lightbulb_outline, size: 18, color: ink),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              f.resolve(locale),
                              style: AppTextStyles.body,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
