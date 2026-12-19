import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/place_info.dart';
import '../../events/application/events_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../heritage/application/heritage_providers.dart';
import '../../heritage/domain/heritage.dart' show HerEntry;
import '../../heritage/presentation/heritage_widgets.dart' show HerTile;
import '../application/places_providers.dart';
import '../domain/places.dart';
import 'places_art.dart';
import 'places_presentation.dart';
import 'places_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

List<String> _texts(List<LocalizedText> l, Locale locale) => <String>[
  for (final LocalizedText t in l)
    if (t.resolve(locale).trim().isNotEmpty) t.resolve(locale),
];

/// The picture at the top of a place page when there is no photo: its
/// motif in a round frame on its kind's colours, under a toran.
class GSPlaceHeroArt extends StatelessWidget {
  const GSPlaceHeroArt({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final PlEntry e = PlEntry(item: item);
    final Color ink = plInk(e);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                const Color(0xFFFCE3B0),
                Color.lerp(ink, Colors.white, 0.55)!,
              ],
            ),
          ),
        ),
        Center(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.warmWhite.withValues(alpha: 0.9),
              border: Border.all(color: AppColors.gold, width: 3),
            ),
            child: GSPlMotif(motif: plMotif(e), ink: ink, size: 110),
          ),
        ),
        const Align(alignment: Alignment.topCenter, child: GSToran(height: 24)),
      ],
    );
  }
}

/// "At a glance": kind, town, district, region, height, area, badges and
/// the best months.
Widget? placeFacts(BuildContext context, CultureItem item, int thisMonth) {
  final PlaceInfo i = item.place!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final PlEntry e = PlEntry(item: item);
  String t(LocalizedText v) => v.resolve(locale);
  String num(double v) => localDigits(
    v == v.roundToDouble() ? v.round() : v.toStringAsFixed(1),
    locale,
  );
  final List<(IconData, String, String)> facts = <(IconData, String, String)>[
    if (i.kind case final PlKind k)
      (Icons.category_outlined, l10n.plFactKind, k.label(l10n)),
    if (i.city case final LocalizedText c)
      (Icons.place_outlined, l10n.plFactCity, t(c)),
    if (i.district case final LocalizedText d)
      (Icons.location_city_outlined, l10n.plFactDistrict, t(d)),
    if (i.region case final r?)
      (Icons.map_outlined, l10n.plFactRegion, r.label(l10n)),
    if (i.height case final int h)
      (
        Icons.terrain_outlined,
        l10n.plFactHeight,
        l10n.plMetres(localDigits(h, locale)),
      ),
    if (i.area case final double a)
      (Icons.crop_free, l10n.plFactArea, l10n.plSqKm(num(a))),
  ];
  if (facts.isEmpty && i.badges.isEmpty && i.months.isEmpty) return null;
  final double scale = MediaQuery.textScalerOf(context).scale(1);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _heading(l10n.plFactsTitle),
      const SizedBox(height: AppSpacing.sm),
      if (i.badges.isNotEmpty) ...<Widget>[
        for (final PlBadge b in i.badges)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.lightGold,
                borderRadius: AppRadius.cardBorder,
                border: Border.all(color: AppColors.gold),
              ),
              child: Row(
                children: <Widget>[
                  Icon(b.icon, color: AppColors.maroon),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          b.label(l10n),
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          b.about(l10n),
                          style: AppTextStyles.caption.copyWith(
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
      ],
      LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final int cols = c.maxWidth < 300 * scale ? 1 : 2;
          final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
          return Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final (IconData icon, String name, String value) in facts)
                SizedBox(
                  width: value.length > 24 ? c.maxWidth : w,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.warmWhite,
                      borderRadius: AppRadius.cardBorder,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: MergeSemantics(
                      child: Row(
                        children: <Widget>[
                          Icon(icon, size: 22, color: plInk(e)),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  name,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.mutedBrown,
                                  ),
                                ),
                                Text(
                                  value,
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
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
            ],
          );
        },
      ),
      if (i.months.isNotEmpty) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Row(
          children: <Widget>[
            const Icon(Icons.wb_sunny_outlined, color: AppColors.terracotta),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                i.goodIn(thisMonth) ? l10n.plBestNowYes : l10n.plBestMonths,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: i.goodIn(thisMonth)
                      ? AppColors.green
                      : AppColors.deepBrown,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        PlMonthStrip(months: i.months, ink: plInk(e), now: thisMonth),
      ],
    ],
  );
}

/// What to do, did you know, legends, before you go, how to get there,
/// and what goes with it.
List<Widget> placeSections(CultureItem item) {
  final PlaceInfo i = item.place!;
  return <Widget>[
    if (i.things.isNotEmpty) _Things(item: item),
    if (i.facts.isNotEmpty)
      _ListBlock(
        list: i.facts,
        title: (AppLocalizations l) => l.herDidYouKnow,
        icon: Icons.lightbulb_outline,
        tinted: true,
      ),
    if (i.stories.isNotEmpty) _Stories(item: item),
    if (i.reach.isNotEmpty)
      _ListBlock(
        list: i.reach,
        title: (AppLocalizations l) => l.plReachTitle,
        icon: Icons.directions_outlined,
      ),
    if (i.tips.isNotEmpty)
      _ListBlock(
        list: i.tips,
        title: (AppLocalizations l) => l.herTips,
        icon: Icons.tips_and_updates_outlined,
      ),
    if (i.links.isNotEmpty)
      Builder(
        builder: (BuildContext context) => GSFeaturedSection(
          title: AppLocalizations.of(context).herLinks,
          items: i.links,
        ),
      ),
  ];
}

/// After the long text: nearby places and heritage, and more of the kind.
List<Widget> placeMore(CultureItem item) => <Widget>[_More(item: item)];

/// What to do there, as numbered stops on a path.
class _Things extends StatelessWidget {
  const _Things({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Color ink = plInk(PlEntry(item: item));
    final List<String> things = _texts(item.place!.things, locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.plThingsTitle),
        const SizedBox(height: AppSpacing.sm),
        for (int n = 0; n < things.length; n++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 34,
                  child: Column(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: ink,
                        child: Text(
                          localDigits(n + 1, locale),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.warmWhite,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (n < things.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: ink.withValues(alpha: 0.3),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 3,
                      bottom: AppSpacing.sm,
                    ),
                    child: Text(things[n], style: AppTextStyles.body),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Legends, told as legends, in a story box.
class _Stories extends StatelessWidget {
  const _Stories({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.herStories),
        const SizedBox(height: AppSpacing.sm),
        for (final String s in _texts(item.place!.stories, locale))
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.lightMaroon,
              border: Border(
                left: BorderSide(color: AppColors.maroon, width: 4),
              ),
            ),
            child: Text(
              s,
              style: AppTextStyles.body.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
      ],
    );
  }
}

class _ListBlock extends StatelessWidget {
  const _ListBlock({
    required this.list,
    required this.title,
    required this.icon,
    this.tinted = false,
  });

  final List<LocalizedText> list;
  final String Function(AppLocalizations) title;
  final IconData icon;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(title(AppLocalizations.of(context))),
        const SizedBox(height: AppSpacing.sm),
        for (final String s in _texts(list, locale))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 18, color: AppColors.terracotta),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(s, style: AppTextStyles.body)),
              ],
            ),
          ),
      ],
    );
    if (!tinted) return body;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: body,
    );
  }
}

/// Nearby places and heritage sites with distances, then more of the
/// same kind.
class _More extends ConsumerWidget {
  const _More({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<PlEntry> all =
        ref.watch(placesProvider).value ?? const <PlEntry>[];
    final List<HerEntry> heritage =
        ref.watch(heritageProvider).value ?? const <HerEntry>[];
    final PlEntry me = PlEntry(item: item);
    final List<(PlEntry, double)> close = me.info.hasPoint
        ? near(
            all,
            me.info.lat!,
            me.info.lng!,
            except: me.id,
            withinKm: 100,
            count: 6,
          )
        : const <(PlEntry, double)>[];
    final List<(HerEntry, double)> sites = <(HerEntry, double)>[
      if (me.info.hasPoint)
        for (final HerEntry h in heritage)
          if (h.info.hasPoint)
            (
              h,
              kmBetween(me.info.lat!, me.info.lng!, h.info.lat!, h.info.lng!),
            ),
    ]..removeWhere(((HerEntry, double) x) => x.$2 > 60);
    sites.sort(
      ((HerEntry, double) a, (HerEntry, double) b) => a.$2.compareTo(b.$2),
    );
    final Set<String> shown = <String>{
      for (final (PlEntry e, _) in close) e.id,
    };
    final List<PlEntry> sameKind = me.kind == null
        ? const <PlEntry>[]
        : <PlEntry>[
            for (final PlEntry e in ofKind(all, me.kind!))
              if (e.id != me.id && !shown.contains(e.id)) e,
          ];
    if (close.isEmpty && sites.isEmpty && sameKind.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (close.isNotEmpty) ...<Widget>[
          _heading(l10n.plNearby),
          const SizedBox(height: AppSpacing.sm),
          for (final (PlEntry e, double km) in close)
            PlTile(entry: e, trailing: kmText(l10n, km, locale)),
          const SizedBox(height: AppSpacing.md),
        ],
        if (sites.isNotEmpty) ...<Widget>[
          _heading(l10n.plNearbyHeritage),
          const SizedBox(height: AppSpacing.sm),
          for (final (HerEntry h, double km) in sites.take(5))
            HerTile(entry: h, trailing: kmText(l10n, km, locale)),
          const SizedBox(height: AppSpacing.md),
        ],
        if (sameKind.isNotEmpty) ...<Widget>[
          _heading('${l10n.plSameKind} · ${me.kind!.label(l10n)}'),
          const SizedBox(height: AppSpacing.sm),
          PlShelf(entries: sameKind),
        ],
        const SizedBox(height: AppSpacing.xs),
        if (close.isNotEmpty || sites.isNotEmpty)
          Text(
            l10n.plCrowFlies,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
      ],
    );
  }
}

/// This month, for "good to go now": the app's today, so tests can fix it.
int placeThisMonth(WidgetRef ref) => ref.watch(todayProvider).month;
