import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/people_info.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/people_providers.dart';
import '../domain/people.dart';
import 'people_art.dart';
import 'people_presentation.dart';
import 'people_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

List<String> _texts(List<LocalizedText> l, Locale locale) => <String>[
  for (final LocalizedText t in l)
    if (t.resolve(locale).trim().isNotEmpty) t.resolve(locale),
];

/// The picture at the top of a person or book page when there is no
/// photo: the person's seal, or the book as a pothi, under a toran.
class GSPeopleHeroArt extends StatelessWidget {
  const GSPeopleHeroArt({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final PsEntry e = PsEntry(item: item);
    final Locale locale = Localizations.localeOf(context);
    final PsRole? role = e.info.roles.firstOrNull;
    final Color ink = e.isBook
        ? AppColors.maroon
        : role == null
        ? AppColors.maroon
        : roleColour(role);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: e.isBook
                  ? const <Color>[Color(0xFF1E1A33), Color(0xFF5A2E3E)]
                  : <Color>[
                      const Color(0xFFFBF1DC),
                      Color.lerp(ink, Colors.white, 0.6)!,
                    ],
            ),
          ),
        ),
        Center(
          child: e.isBook
              ? GSPothiCover(
                  title: item.title.resolve(locale),
                  index: item.id.hashCode,
                  width: 150,
                  height: 196,
                )
              : Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.warmWhite.withValues(alpha: 0.9),
                    border: Border.all(color: AppColors.gold, width: 3),
                  ),
                  child: GSPersonSeal(entry: e, size: 130),
                ),
        ),
        const Align(alignment: Alignment.topCenter, child: GSToran(height: 24)),
      ],
    );
  }
}

/// "At a glance": years, birthplace, region and roles for a person; who
/// collected it, when, and how many tales for a book.
Widget? peopleFacts(BuildContext context, WidgetRef ref, CultureItem item) {
  final PeopleInfo i = item.people!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<(IconData, String, String)> facts;
  if (i.isBook) {
    final List<TaleRef> tales = _talesOf(ref, item);
    final int minutes = totalMinutes(tales);
    facts = <(IconData, String, String)>[
      if (i.author case final FeaturedItem a)
        (Icons.person_outline, l10n.psFactBookBy, a.title.resolve(locale)),
      if (i.year case final int y)
        (Icons.event_outlined, l10n.psFactBookYear, psNum(context, y)),
      if (i.parts case final int p)
        (Icons.layers_outlined, l10n.psFactBookParts, psNum(context, p)),
      if (tales.isNotEmpty)
        (
          Icons.auto_stories_outlined,
          l10n.psFactBookTales,
          psNum(context, tales.length),
        ),
      if (minutes > 0)
        (
          Icons.schedule,
          l10n.psFactBookTime,
          minutes >= 90
              ? l10n.psHours(psNum(context, (minutes / 60).round()))
              : l10n.psMinutes(minutes),
        ),
    ];
  } else {
    facts = <(IconData, String, String)>[
      if (i.born case final int b)
        (Icons.cake_outlined, l10n.psFactBorn, psNum(context, b)),
      if (i.died case final int d)
        (Icons.brightness_3_outlined, l10n.psFactDied, psNum(context, d)),
      if (i.born != null && i.died != null)
        (Icons.timelapse, l10n.psFactLife, l10n.psFactLived(i.died! - i.born!)),
      if (i.birthplace case final LocalizedText p)
        (Icons.place_outlined, l10n.psFactBirthplace, p.resolve(locale)),
      if (i.region case final r?)
        (Icons.map_outlined, l10n.psFactRegion, r.label(l10n)),
      if (i.roles.isNotEmpty)
        (
          Icons.workspace_premium_outlined,
          l10n.psFactRoles,
          i.roles.map((PsRole r) => r.label(l10n)).join(', '),
        ),
    ];
  }
  if (facts.isEmpty && i.yearsNote == null && !i.legend) return null;
  return Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.plFactsTitle),
        const SizedBox(height: AppSpacing.sm),
        for (final (IconData icon, String label, String value) in facts)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 20, color: AppColors.terracotta),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 110,
                  child: Text(
                    label,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (i.yearsNote case final LocalizedText n)
          Text(
            n.resolve(locale),
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        if (i.legend)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.local_fire_department,
                  size: 16,
                  color: AppColors.maroon,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    l10n.psLegendNote,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.maroon,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// A book's tales with their reading time when the list is loaded, else
/// as the page has them.
List<TaleRef> _talesOf(WidgetRef ref, CultureItem item) {
  final List<PsEntry>? all = ref.watch(peopleProvider).value;
  final PsEntry? e = all?.where((PsEntry x) => x.id == item.id).firstOrNull;
  if (e != null && e.tales.isNotEmpty) return e.tales;
  return <TaleRef>[
    for (final FeaturedItem s in item.stories)
      TaleRef(
        id: s.id,
        title: s.title,
        bookId: item.isBook ? item.id : null,
        bookTitle: item.isBook ? item.title : s.subtitle,
      ),
  ];
}

extension on CultureItem {
  bool get isBook => people?.isBook ?? false;
}

/// What they did, did you know, the legends (labelled), and their tales;
/// for a book, the tales inside.
List<Widget> peopleSections(CultureItem item) {
  final PeopleInfo i = item.people!;
  return <Widget>[
    if (i.works.isNotEmpty) _Works(list: i.works),
    if (i.facts.isNotEmpty)
      _ListBlock(
        list: i.facts,
        title: (AppLocalizations l) => l.psFactsTitle,
        icon: Icons.lightbulb_outline,
        tinted: true,
      ),
    if (i.legends.isNotEmpty) _Legends(list: i.legends),
    if (item.stories.isNotEmpty) _Tales(item: item),
    if (i.links.isNotEmpty)
      Builder(
        builder: (BuildContext context) => GSFeaturedSection(
          title: AppLocalizations.of(context).psSeeAlso,
          items: i.links,
        ),
      ),
  ];
}

/// After the long text: others remembered for the same.
List<Widget> peopleMore(CultureItem item) =>
    item.people!.isBook ? const <Widget>[] : <Widget>[_More(item: item)];

class _Works extends StatelessWidget {
  const _Works({required this.list});

  final List<LocalizedText> list;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> works = _texts(list, Localizations.localeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.psWorksTitle),
        const SizedBox(height: AppSpacing.sm),
        for (int n = 0; n < works.length; n++)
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
                        backgroundColor: AppColors.maroon,
                        child: Text(
                          psNum(context, n + 1),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.warmWhite,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (n < works.length - 1)
                        Expanded(
                          child: Container(width: 2, color: AppColors.gold),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 3,
                      bottom: AppSpacing.md,
                    ),
                    child: Text(works[n], style: AppTextStyles.body),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Legends extends StatelessWidget {
  const _Legends({required this.list});

  final List<LocalizedText> list;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFF241D38),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l10n.psLegendsTitle,
              style: AppTextStyles.heritageH3.copyWith(color: AppColors.gold),
            ),
          ),
          Text(
            l10n.psLegendsNote,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.warmWhite.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final String s in _texts(list, Localizations.localeOf(context)))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.local_fire_department,
                      size: 16,
                      color: AppColors.terracotta,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      s,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.warmWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Tales extends ConsumerWidget {
  const _Tales({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<TaleRef> tales = _talesOf(ref, item);
    final bool book = item.isBook;
    final int minutes = totalMinutes(tales);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(book ? l10n.psBookTalesTitle : l10n.psTalesAbout),
        if (book)
          Text(
            <String>[
              l10n.psStatTales(tales.length),
              if (minutes > 0) l10n.psMinutes(minutes),
            ].join(' · '),
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        const SizedBox(height: AppSpacing.sm),
        for (final TaleRef t in tales)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: TaleTile(tale: t, showBook: !book),
          ),
        if (book && tales.length > 6)
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.talesList(book: item.id)),
            icon: const Icon(Icons.search),
            label: Text(l10n.psTalesSearchHint),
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

/// Others remembered for the same thing.
class _More extends ConsumerWidget {
  const _More({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PsEntry> all =
        ref.watch(peopleProvider).value ?? const <PsEntry>[];
    final PsRole? role = item.people!.roles.firstOrNull;
    if (role == null) return const SizedBox.shrink();
    final List<PsEntry> same = <PsEntry>[
      for (final PsEntry e in withRole(all, role))
        if (e.id != item.id) e,
    ];
    if (same.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.psSameRole),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height:
              170 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: same.length.clamp(0, 12),
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (BuildContext context, int i) =>
                PersonCard(entry: same[i]),
          ),
        ),
        TextButton(
          onPressed: () => context.push(AppRoutes.peopleList(role: role)),
          child: Text('${l10n.herSeeAll}: ${role.label(l10n)}'),
        ),
      ],
    );
  }
}
