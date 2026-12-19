import 'dart:math' as math;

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
import '../../../models/heritage_info.dart';
import '../../../models/localized_text.dart';
import '../../events/application/events_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/heritage_providers.dart';
import '../domain/heritage.dart';
import 'heritage_art.dart';
import 'heritage_presentation.dart';
import 'heritage_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

List<String> _texts(List<LocalizedText> l, Locale locale) => <String>[
  for (final LocalizedText t in l)
    if (t.resolve(locale).trim().isNotEmpty) t.resolve(locale),
];

/// The picture at the top of a heritage page when there is no photo: its
/// motif in a jharokha on its age's sandstone.
class GSHerHeroArt extends StatelessWidget {
  const GSHerHeroArt({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final HerEntry e = HerEntry(item: item);
    final Color ink = herInk(e);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                const Color(0xFFF8DDA4),
                Color.lerp(ink, const Color(0xFFE3C48F), 0.55)!,
              ],
            ),
          ),
        ),
        Center(
          child: GSHerMotif(motif: herMotif(e), ink: ink, size: 120),
        ),
        const Align(alignment: Alignment.topCenter, child: GSToran(height: 24)),
        if (e.isUnesco)
          Positioned(
            right: 12,
            bottom: 12,
            child: UnescoBadge(year: e.info.statusYear),
          ),
      ],
    );
  }
}

/// "At a glance": kind, age, built, by whom, style, material, where,
/// protection, and how old.
Widget? herFacts(BuildContext context, CultureItem item, int thisYear) {
  final HeritageInfo i = item.heritage!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final int? age = HerEntry(item: item).ageIn(thisYear);
  String t(LocalizedText v) => v.resolve(locale);
  final List<(IconData, String, String)> facts = <(IconData, String, String)>[
    if (i.kind case final HerKind k)
      (Icons.account_balance_outlined, l10n.herFactKind, k.label(l10n)),
    if (i.era case final HerEra e)
      (
        Icons.hourglass_bottom_rounded,
        l10n.herFactEra,
        '${e.label(l10n)} (${e.years(l10n)})',
      ),
    if (i.built case final LocalizedText b)
      (Icons.event_outlined, l10n.herFactBuilt, t(b)),
    if (age != null && age > 0)
      (
        Icons.history_rounded,
        l10n.herFactAge,
        l10n.herYearsOld(localDigits(age, locale)),
      ),
    if (i.builtBy case final LocalizedText b)
      (Icons.person_outline, l10n.herFactBuiltBy, t(b)),
    if (i.style case final LocalizedText s)
      (Icons.architecture, l10n.herFactStyle, t(s)),
    if (i.material case final LocalizedText m)
      (Icons.layers_outlined, l10n.herFactMaterial, t(m)),
    if (i.city case final LocalizedText c)
      (Icons.place_outlined, l10n.herFactCity, t(c)),
    if (i.region case final r?)
      (Icons.map_outlined, l10n.herFactRegion, r.label(l10n)),
    if (i.status case final HerStatus s)
      (
        Icons.verified_outlined,
        l10n.herFactStatus,
        i.statusYear == null
            ? s.label(l10n)
            : '${s.label(l10n)} (${localDigits(i.statusYear!, locale)})',
      ),
  ];
  if (facts.isEmpty) return null;
  final double scale = MediaQuery.textScalerOf(context).scale(1);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _heading(l10n.herFactsTitle),
      const SizedBox(height: AppSpacing.sm),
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
                          Icon(icon, size: 22, color: AppColors.maroon),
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
    ],
  );
}

/// What to see, did you know, legends and tips, before the long history.
List<Widget> herSections(CultureItem item) {
  final HeritageInfo i = item.heritage!;
  return <Widget>[
    if (i.features.isNotEmpty) _Features(item: item),
    if (i.facts.isNotEmpty) _Facts(item: item),
    if (i.stories.isNotEmpty) _Stories(item: item),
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

/// After the history: nearby sites and more from the same age.
List<Widget> herMore(CultureItem item) => <Widget>[_More(item: item)];

/// What to see, as numbered stops.
class _Features extends StatelessWidget {
  const _Features({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<String> steps = _texts(item.heritage!.features, locale);
    final Color ink = herInk(HerEntry(item: item));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.herFeatures),
        const SizedBox(height: AppSpacing.sm),
        for (int k = 0; k < steps.length; k++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 32,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ink,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.gold, width: 2),
                        ),
                        child: Text(
                          localDigits(k + 1, locale),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.warmWhite,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (k < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: ink.withValues(alpha: 0.35),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xxs,
                      bottom: AppSpacing.md,
                    ),
                    child: Text(steps[k], style: AppTextStyles.body),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// "Did you know": each fact on its own sandstone tablet.
class _Facts extends StatelessWidget {
  const _Facts({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.herDidYouKnow),
        const SizedBox(height: AppSpacing.sm),
        for (final String s in _texts(item.heritage!.facts, locale))
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.lightGold,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.lightbulb_outline,
                  size: 20,
                  color: AppColors.terracotta,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(s, style: AppTextStyles.body)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Legends, in a story box with a quote mark.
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
        for (final String s in _texts(item.heritage!.stories, locale))
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.md),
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
  });

  final List<LocalizedText> list;
  final String Function(AppLocalizations) title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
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
  }
}

/// Nearby sites with distances, then more from the same age.
class _More extends ConsumerWidget {
  const _More({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<HerEntry> all =
        ref.watch(heritageProvider).value ?? const <HerEntry>[];
    final HerEntry me = HerEntry(item: item);
    final List<(HerEntry, double)> near = nearby(all, me, count: 5);
    final Set<String> shown = <String>{
      for (final (HerEntry e, _) in near) e.id,
    };
    final List<HerEntry> sameEra = me.era == null
        ? const <HerEntry>[]
        : <HerEntry>[
            for (final HerEntry e in ofEra(all, me.era!))
              if (e.id != me.id && !shown.contains(e.id)) e,
          ];
    if (near.isEmpty && sameEra.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (near.isNotEmpty) ...<Widget>[
          _heading(l10n.herNearby),
          const SizedBox(height: AppSpacing.sm),
          for (final (HerEntry e, double km) in near)
            HerTile(
              entry: e,
              trailing: l10n.herKm(
                localDigits(
                  // Sites in one fort can share a point: never show 0.0.
                  km < 10 ? math.max(km, 0.1).toStringAsFixed(1) : km.round(),
                  locale,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (sameEra.isNotEmpty) ...<Widget>[
          _heading('${l10n.herSameEra} · ${me.era!.label(l10n)}'),
          const SizedBox(height: AppSpacing.sm),
          HerShelf(entries: sameEra),
        ],
      ],
    );
  }
}

/// The year now, for "how old": the app's today, so tests can fix it.
int herThisYear(WidgetRef ref) => ref.watch(todayProvider).year;
