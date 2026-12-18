import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/featured_item.dart';
import '../../../models/literature_info.dart';
import '../../../models/localized_text.dart';
import '../application/literature_providers.dart';
import '../domain/literature.dart';
import 'literature_art.dart';
import 'literature_presentation.dart';
import 'literature_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

/// The picture at the top of a literature page when there is no photo: a
/// seal for a writer, a cover for a work, the lamplit book for the rest.
class GSLitHeroArt extends StatelessWidget {
  const GSLitHeroArt({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final LitEntry e = LitEntry(item: item);
    final Color ink = inkOf(e);
    return switch (e.kind) {
      LitKind.writer => _Backdrop(
        ink: ink,
        child: GSWriterSeal(entry: e, size: 150),
      ),
      LitKind.work => _Backdrop(
        ink: ink,
        child: GSBookCover(entry: e, width: 128),
      ),
      _ => const GSPothiScene(),
    };
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.ink, required this.child});

  final Color ink;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: <Color>[
            Color.lerp(ink, Colors.white, 0.55)!,
            Color.lerp(ink, Colors.black, 0.25)!,
          ],
          radius: 0.9,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const Align(
            alignment: Alignment.bottomCenter,
            child: GSCraftBand(pattern: CraftPattern.lippan, height: 12),
          ),
          Center(child: child),
        ],
      ),
    );
  }
}

/// The entry at a glance; null when nothing is filled in.
Widget? litFacts(BuildContext context, CultureItem item) {
  final LiteratureInfo i = item.literature!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final LitEntry e = LitEntry(item: item);
  final String? span = lifeSpan(e, l10n);
  final String? note = textOf(i.lifeNote, locale);
  final List<(IconData, String, String, VoidCallback?)> facts =
      <(IconData, String, String, VoidCallback?)>[
        if (i.penName case final LocalizedText p
            when p.resolve(locale) != item.title.resolve(locale))
          (Icons.draw_outlined, l10n.litFactsPen, p.resolve(locale), null),
        if (span != null || note != null)
          (
            Icons.hourglass_bottom_rounded,
            l10n.litFactsLife,
            <String>[?span, ?note].join(' · '),
            null,
          ),
        if (i.author case final FeaturedItem a)
          (
            Icons.edit_note_rounded,
            l10n.litFactsBy,
            a.title.resolve(locale),
            () => openLit(context, a.id),
          ),
        if (i.year case final int y)
          (
            Icons.event_outlined,
            switch (i.kind) {
              LitKind.award => l10n.litFactsSince,
              LitKind.institution => l10n.litFactsFounded,
              _ => l10n.litFactsYear,
            },
            '$y',
            null,
          ),
        if (i.era case final LitEra era)
          (
            Icons.history_edu_rounded,
            l10n.litFactsAge,
            '${era.title(l10n)} (${era.years(l10n)})',
            null,
          ),
        if (i.forms.isNotEmpty)
          (
            Icons.category_outlined,
            i.kind == LitKind.writer ? l10n.litFactsForms : l10n.litFactsForm,
            i.forms.map((LitForm f) => f.label(l10n)).join(', '),
            null,
          ),
      ];
  return facts.isEmpty ? null : _Facts(facts: facts);
}

class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<(IconData, String, String, VoidCallback?)> facts;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(AppLocalizations.of(context).danceFactsTitle),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final int cols = c.maxWidth < 300 * scale ? 1 : 2;
            final double w = (c.maxWidth - AppSpacing.xs * (cols - 1)) / cols;
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final (
                      IconData icon,
                      String name,
                      String value,
                      VoidCallback? tap,
                    )
                    in facts)
                  SizedBox(
                    width: value.length > 26 ? c.maxWidth : w,
                    child: Material(
                      color: AppColors.warmWhite,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.cardBorder,
                        side: BorderSide(color: AppColors.border),
                      ),
                      child: InkWell(
                        borderRadius: AppRadius.cardBorder,
                        onTap: tap,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: MergeSemantics(
                            child: Row(
                              children: <Widget>[
                                Icon(icon, size: 22, color: AppColors.maroon),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          color: tap == null
                                              ? null
                                              : AppColors.maroon,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (tap != null)
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.maroon,
                                  ),
                              ],
                            ),
                          ),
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
}

/// Under the title: the shelf buttons and, for a first, its badge.
class LitTopBar extends StatelessWidget {
  const LitTopBar({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final LitEntry e = LitEntry(item: item);
    final String? first = textOf(e.info.firstOf, locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (first != null) ...<Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.lightGold,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.gold),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.star_rounded, color: AppColors.terracotta),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: '${l10n.litFirstBadge}: ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: first),
                      ],
                    ),
                    style: AppTextStyles.body,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (e.kind == LitKind.work || e.kind == LitKind.writer)
          ShelfButtons(entry: e),
      ],
    );
  }
}

/// Lines, works, life line, honours, where to read, and related entries.
/// Anything the team hasn't filled in is left out.
List<Widget> litSections(CultureItem item) => <Widget>[
  if (item.literature!.lines.isNotEmpty) _Lines(item: item),
  _Related(item: item),
];

class _Lines extends StatelessWidget {
  const _Lines({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.litLinesTitle),
        const SizedBox(height: AppSpacing.sm),
        for (final LocalizedText l in item.literature!.lines)
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              color: Color(0xFFFBF1DA),
              borderRadius: AppRadius.cardBorder,
              border: Border(left: BorderSide(color: AppColors.gold, width: 4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l.gu,
                  style: const TextStyle(
                    fontFamily: AppFontFamilies.serifGujarati,
                    fontSize: 18,
                    height: 1.65,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepBrown,
                  ),
                ),
                if (l.en case final String meaning)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(
                      meaning,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontStyle: FontStyle.italic,
                        color: AppColors.mutedBrown,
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

/// Everything that needs the other entries: works, life line, the age's
/// writers, a form's examples, an award's winners.
class _Related extends ConsumerWidget {
  const _Related({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<LitEntry> all =
        ref.watch(literatureProvider).value ?? const <LitEntry>[];
    final LitEntry me =
        all.where((LitEntry e) => e.id == item.id).firstOrNull ??
        LitEntry(item: item);
    final LiteratureInfo i = me.info;
    final List<LitEntry> works = worksBy(all, me.id);
    final List<LifeEvent> life = me.kind == LitKind.writer
        ? lifeLine(me, all)
        : const <LifeEvent>[];
    final List<LitEntry> sameAge = me.kind == LitKind.writer && me.era != null
        ? <LitEntry>[
            for (final LitEntry e in inEra(all, me.era!))
              if (e.kind == LitKind.writer && e.id != me.id) e,
          ]
        : const <LitEntry>[];
    final List<LitEntry> eraWriters = me.kind == LitKind.era && me.era != null
        ? <LitEntry>[
            for (final LitEntry e in inEra(all, me.era!))
              if (e.kind == LitKind.writer) e,
          ]
        : const <LitEntry>[];
    final List<LitEntry> eraWorks = me.kind == LitKind.era && me.era != null
        ? <LitEntry>[
            for (final LitEntry e in inEra(all, me.era!))
              if (e.kind == LitKind.work) e,
          ]
        : const <LitEntry>[];
    final List<LitEntry> examples = me.kind == LitKind.form && i.form != null
        ? ofForm(all, i.form!)
        : const <LitEntry>[];
    final Map<String, LitEntry> byId = <String, LitEntry>{
      for (final LitEntry e in all) e.id: e,
    };
    final List<LitEntry> people = <LitEntry>[
      for (final FeaturedItem p in i.people) ?byId[p.id],
    ];

    final List<Widget> blocks = <Widget>[
      if (works.isNotEmpty)
        _Block(
          title: l10n.litWorksTitle,
          child: BookShelf(works: works),
        ),
      if (i.notableWorks.isNotEmpty)
        _Block(
          title: works.isEmpty ? l10n.litWorksTitle : l10n.litKnownWorks,
          child: _Bullets(
            items: <String>[
              for (final LocalizedText w in i.notableWorks) w.resolve(locale),
            ],
            icon: Icons.menu_book_outlined,
          ),
        ),
      if (life.isNotEmpty)
        _Block(
          title: l10n.litLifeLineTitle,
          child: _LifeLine(events: life),
        ),
      if (i.awards.isNotEmpty)
        _Block(
          title: l10n.litAwardsOf,
          child: _Bullets(
            items: <String>[
              for (final LocalizedText a in i.awards) a.resolve(locale),
            ],
            icon: Icons.workspace_premium_outlined,
          ),
        ),
      if (i.readUrl case final String url) _ReadOnline(url: url),
      if (eraWriters.isNotEmpty)
        _Block(
          title: l10n.litEraWriters,
          child: WriterShelf(writers: eraWriters),
        ),
      if (eraWorks.isNotEmpty)
        _Block(
          title: l10n.litEraWorks,
          child: BookShelf(works: eraWorks),
        ),
      if (examples.isNotEmpty)
        _Block(
          title: l10n.litFormExamples,
          child: Column(
            children: <Widget>[
              for (final LitEntry e in examples.take(12)) LitTile(entry: e),
            ],
          ),
        ),
      if (people.isNotEmpty)
        _Block(
          title: l10n.litPeople,
          child: WriterShelf(writers: people),
        ),
      if (sameAge.isNotEmpty)
        _Block(
          title: l10n.litSameAge,
          child: WriterShelf(writers: sameAge),
        ),
    ];
    if (blocks.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int k = 0; k < blocks.length; k++) ...<Widget>[
          if (k > 0) const SizedBox(height: AppSpacing.xxl),
          blocks[k],
        ],
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _heading(title),
      const SizedBox(height: AppSpacing.sm),
      child,
    ],
  );
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.items, required this.icon});

  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final String s in items)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 20, color: AppColors.maroon),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(s, style: AppTextStyles.body)),
            ],
          ),
        ),
    ],
  );
}

/// Birth, works by year, death: a thread with beads.
class _LifeLine extends StatelessWidget {
  const _LifeLine({required this.events});

  final List<LifeEvent> events;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      children: <Widget>[
        for (int k = 0; k < events.length; k++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 52,
                  child: Text(
                    '${events[k].year}',
                    textAlign: TextAlign.end,
                    style: AppTextStyles.title.copyWith(
                      color: AppColors.maroon,
                    ),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: CustomPaint(
                    painter: _BeadPainter(
                      first: k == 0,
                      last: k == events.length - 1,
                      big: events[k].work == null,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: events[k].work == null
                        ? Text(
                            events[k].born
                                ? l10n.litLifeLineBorn
                                : l10n.litLifeLineDied,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          )
                        : InkWell(
                            onTap: () => openLit(context, events[k].work!.id),
                            child: Text(
                              events[k].work!.title.resolve(locale),
                              style: AppTextStyles.title.copyWith(
                                color: AppColors.deepBrown,
                              ),
                            ),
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

class _BeadPainter extends CustomPainter {
  const _BeadPainter({
    required this.first,
    required this.last,
    required this.big,
  });

  final bool first;
  final bool last;
  final bool big;

  @override
  void paint(Canvas canvas, Size size) {
    final double x = size.width / 2;
    canvas.drawLine(
      Offset(x, first ? 12 : 0),
      Offset(x, last ? 12 : size.height),
      Paint()
        ..color = AppColors.gold
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      Offset(x, 12),
      big ? 7 : 5,
      Paint()..color = big ? AppColors.maroon : AppColors.terracotta,
    );
  }

  @override
  bool shouldRepaint(_BeadPainter old) =>
      old.first != first || old.last != last || old.big != big;
}

class _ReadOnline extends StatelessWidget {
  const _ReadOnline({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uri? uri = Uri.tryParse(url);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.07),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.chrome_reader_mode_outlined, color: AppColors.blue),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.litReadOnline,
                  style: AppTextStyles.title.copyWith(color: AppColors.blue),
                ),
                Text(
                  '${uri?.host ?? url} · ${l10n.litReadOnlineNote}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: l10n.litReadOnline,
            onPressed: uri == null
                ? null
                : () => openExternal(
                    context,
                    uri,
                    failedMessage: l10n.litReadFailed,
                  ),
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
    );
  }
}
