import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/festival_event.dart';
import '../../../models/festival_info.dart';
import '../../../models/localized_text.dart';
import '../application/festival_providers.dart';
import '../domain/festival.dart';
import 'festival_art.dart';
import 'festival_presentation.dart';
import 'festival_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

List<String> _texts(List<LocalizedText> l, Locale locale) => <String>[
  for (final LocalizedText t in l)
    if (t.resolve(locale).trim().isNotEmpty) t.resolve(locale),
];

/// The picture at the top of a festival page when there is no photo: its
/// motif on its season's colour, under a toran.
class GSFestHeroArt extends StatelessWidget {
  const GSFestHeroArt({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final FestEntry e = FestEntry(item: item);
    final Color ink = festInk(e);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: <Color>[
                Color.lerp(ink, Colors.white, 0.55)!,
                Color.lerp(ink, Colors.black, 0.25)!,
              ],
              radius: 0.9,
            ),
          ),
        ),
        Center(
          child: GSFestMotif(motif: e.info.motif, ink: ink, size: 132),
        ),
        const Align(alignment: Alignment.topCenter, child: GSToran(height: 26)),
      ],
    );
  }
}

/// "At a glance": tithi, season, length, calendar, faith, where, who.
Widget? festFacts(BuildContext context, CultureItem item) {
  final FestivalInfo i = item.festival!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final String? tithi = tithiText(i, l10n, locale);
  final String? where = regionsText(i, l10n);
  final List<Faith> faiths = FestEntry(item: item).faiths;
  final List<(IconData, String, String)> facts = <(IconData, String, String)>[
    if (tithi != null) (Icons.brightness_3_outlined, l10n.festFactWhen, tithi),
    if (i.whenNote case final LocalizedText w)
      (Icons.event_note_outlined, l10n.festFactWhenWords, w.resolve(locale)),
    if (i.ritu case final Ritu r)
      (Icons.eco_outlined, l10n.festFactSeason, r.label(l10n)),
    if (i.gregMonths.isNotEmpty)
      (
        Icons.calendar_month_outlined,
        l10n.festFactRoughly,
        gregMonthsText(i.gregMonths, locale),
      ),
    if (i.days case final int d when d > 1)
      (Icons.timelapse_outlined, l10n.festFactDays, l10n.eventsDays(d)),
    if (i.calendar case final FestCalendar c)
      (Icons.auto_stories_outlined, l10n.festFactCalendar, c.label(l10n)),
    if (faiths.isNotEmpty)
      (
        Icons.diversity_3_outlined,
        l10n.festFactFaith,
        faiths.map((Faith f) => f.label(l10n)).join(', '),
      ),
    if (where != null) (Icons.place_outlined, l10n.festFactWhere, where),
    if (i.people case final LocalizedText p)
      (Icons.groups_outlined, l10n.festFactWho, p.resolve(locale)),
  ];
  if (facts.isEmpty) return null;
  final double scale = MediaQuery.textScalerOf(context).scale(1);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _heading(l10n.festFactsTitle),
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

/// The rest of a festival page, in the order a visitor wants it.
List<Widget> festSections(CultureItem item) {
  final FestivalInfo i = item.festival!;
  return <Widget>[
    _DateCard(item: item),
    if (i.rituals.isNotEmpty) _Rituals(item: item),
    if (i.foods.isNotEmpty)
      _ListBlock(
        list: i.foods,
        title: (AppLocalizations l) => l.festFoods,
        icon: Icons.restaurant_outlined,
      ),
    if (i.places.isNotEmpty)
      _ListBlock(
        list: i.places,
        title: (AppLocalizations l) => l.festPlaces,
        icon: Icons.place_outlined,
      ),
    if (i.greeting != null) _Greeting(item: item),
    if (i.words.isNotEmpty) _Words(item: item),
    if (i.tips.isNotEmpty)
      _ListBlock(
        list: i.tips,
        title: (AppLocalizations l) => l.festTips,
        icon: Icons.tips_and_updates_outlined,
      ),
    if (i.links.isNotEmpty)
      Builder(
        builder: (BuildContext context) => GSFeaturedSection(
          title: AppLocalizations.of(context).festLinks,
          items: i.links,
        ),
      ),
  ];
}

/// After the history: more festivals of the same month.
List<Widget> festMore(CultureItem item) => <Widget>[_SameMonth(item: item)];

/// Its tithi as a date, with the next official date when the calendar
/// has one.
class _DateCard extends ConsumerWidget {
  const _DateCard({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final FestivalInfo i = item.festival!;
    final FestivalEvent? next = ref.watch(festivalDatesProvider)[item.id];
    final bool moves =
        i.calendar == FestCalendar.lunar ||
        i.calendar == FestCalendar.hijri ||
        (i.calendar == null && i.month != null);
    if (next == null && !moves) return const SizedBox.shrink();
    final Color ink = festInk(FestEntry(item: item));
    final String? tithi = tithiText(i, l10n, locale);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Color.lerp(ink, Colors.white, 0.88),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: ink.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.brightness_2_outlined, color: ink, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (next != null) ...<Widget>[
                  Text(
                    l10n.festThisYear,
                    style: AppTextStyles.overline.copyWith(color: ink),
                  ),
                  Text(
                    <String>[
                      MaterialLocalizations.of(context)
                          .formatFullDate(next.startDate),
                      ?tithi,
                    ].join(' · '),
                    style: AppTextStyles.title,
                  ),
                  if (!next.isPast(DateTime.now()))
                    Text(
                      next.isOngoing(DateTime.now())
                          ? l10n.eventsNow
                          : l10n.eventsStartsIn(
                              next.daysUntilStart(DateTime.now()),
                            ),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ] else ...<Widget>[
                  Text(l10n.festDateMoves, style: AppTextStyles.body),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.festNoDateYet,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How it is kept, as numbered steps down a thread of diyas.
class _Rituals extends StatelessWidget {
  const _Rituals({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<String> steps = _texts(item.festival!.rituals, locale);
    final Color ink = festInk(FestEntry(item: item));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.festRituals),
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
                          shape: BoxShape.circle,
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

/// The greeting on a card, ready to send.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final LocalizedText g = item.festival!.greeting!;
    final String main = g.gu.isNotEmpty ? g.gu : g.resolve(locale);
    final String? other = locale.languageCode == 'gu' || g.en == main
        ? null
        : g.en;
    final Color ink = festInk(FestEntry(item: item));
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[ink, Color.lerp(ink, Colors.black, 0.35)!],
        ),
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: <Widget>[
          Text(
            l10n.festGreeting,
            style: AppTextStyles.overline.copyWith(color: AppColors.gold),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            main,
            textAlign: TextAlign.center,
            style: AppTextStyles.heritageH2.copyWith(
              color: AppColors.warmWhite,
            ),
          ),
          if (other != null)
            Text(
              other,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.warmWhite.withValues(alpha: 0.85),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Builder(
            builder: (BuildContext anchor) => FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: const Color(0xFF2A1618),
              ),
              onPressed: () => shareContent(
                anchor,
                text: <String>[main, ?other].join('\n'),
                subject: item.title.resolve(locale),
              ),
              icon: const Icon(Icons.send_outlined),
              label: Text(l10n.festGreetingShare),
            ),
          ),
        ],
      ),
    );
  }
}

/// Festival words: "word — meaning", the word picked out.
class _Words extends StatelessWidget {
  const _Words({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.festWords),
        const SizedBox(height: AppSpacing.sm),
        for (final String s in _texts(item.festival!.words, locale))
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.lightGold,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
            ),
            child: _word(s),
          ),
      ],
    );
  }

  Widget _word(String s) {
    final int cut = s.indexOf(RegExp(r' [—–-] '));
    if (cut < 0) return Text(s, style: AppTextStyles.body);
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: s.substring(0, cut),
            style: AppTextStyles.title.copyWith(color: AppColors.maroon),
          ),
          TextSpan(text: s.substring(cut), style: AppTextStyles.body),
        ],
      ),
    );
  }
}

/// More festivals of the same Gujarati month.
class _SameMonth extends ConsumerWidget {
  const _SameMonth({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GujMonth? m = item.festival!.month;
    if (m == null) return const SizedBox.shrink();
    final List<FestEntry> others = <FestEntry>[
      for (final FestEntry e in inMonth(
        ref.watch(festivalsProvider).value ?? const <FestEntry>[],
        m,
      ))
        if (e.id != item.id) e,
    ];
    if (others.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading('${l10n.festSameMonth} · ${m.label(l10n)}'),
        const SizedBox(height: AppSpacing.sm),
        FestShelf(entries: others),
      ],
    );
  }
}
