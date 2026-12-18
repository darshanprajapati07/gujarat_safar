import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/share_content.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/literature_info.dart';
import '../../../models/localized_text.dart';
import '../application/literature_providers.dart';
import '../domain/literature.dart';
import 'literature_art.dart';
import 'literature_presentation.dart';

void openLit(BuildContext context, String id) =>
    context.push(AppRoutes.cultureItem(id));

/// A writer in a list: seal, name, pen name, years and what they wrote.
class LitWriterTile extends StatelessWidget {
  const LitWriterTile({super.key, required this.entry});

  final LitEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final LiteratureInfo i = entry.info;
    final String? pen = i.penName?.resolve(locale);
    final String name = entry.title.resolve(locale);
    final List<String> line = <String>[
      if (pen != null && pen != name) '"$pen"',
      ?lifeSpan(entry, l10n),
    ];
    final String forms = i.forms
        .take(3)
        .map((LitForm f) => f.label(l10n))
        .join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openLit(context, entry.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              GSWriterSeal(entry: entry, size: 56),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: AppTextStyles.title),
                    if (line.isNotEmpty)
                      Text(
                        line.join(' · '),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (forms.isNotEmpty)
                      Text(
                        forms,
                        style: AppTextStyles.caption.copyWith(
                          color: inkOf(entry),
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedBrown,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A work in a list: cover, title, who wrote it, when, in what form.
class LitWorkTile extends StatelessWidget {
  const LitWorkTile({super.key, required this.entry});

  final LitEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final LiteratureInfo i = entry.info;
    final List<String> line = <String>[
      ?i.author?.title.resolve(locale),
      if (i.year != null) '${i.year}',
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openLit(context, entry.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              GSBookCover(entry: entry, width: 46, showTitle: false),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      entry.title.resolve(locale),
                      style: AppTextStyles.title,
                    ),
                    if (line.isNotEmpty)
                      Text(
                        line.join(' · '),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (i.form case final LitForm f)
                      Text(
                        f.label(l10n),
                        style: AppTextStyles.caption.copyWith(
                          color: f.family.cloth,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedBrown,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Any entry in a list, drawn the way its kind is.
class LitTile extends StatelessWidget {
  const LitTile({super.key, required this.entry});

  final LitEntry entry;

  @override
  Widget build(BuildContext context) => switch (entry.kind) {
    LitKind.work => LitWorkTile(entry: entry),
    LitKind.writer || null => LitWriterTile(entry: entry),
    _ => _PlainTile(entry: entry),
  };
}

class _PlainTile extends StatelessWidget {
  const _PlainTile({required this.entry});

  final LitEntry entry;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LitKind kind = entry.kind!;
    final String sub = entry.info.year != null
        ? '${kind.label(l10n)} · ${entry.info.year}'
        : kind.label(l10n);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: inkOf(entry).withValues(alpha: 0.12),
          child: Icon(kind.icon, color: inkOf(entry)),
        ),
        title: Text(entry.title.resolve(locale), style: AppTextStyles.title),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => openLit(context, entry.id),
      ),
    );
  }
}

/// A row of writers' seals with names under them.
class WriterShelf extends StatelessWidget {
  const WriterShelf({
    super.key,
    required this.writers,
    this.padding = EdgeInsets.zero,
  });

  final List<LitEntry> writers;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1, 1.6);
    return SizedBox(
      height: 150 * scale,
      child: ListView.separated(
        padding: padding,
        scrollDirection: Axis.horizontal,
        itemCount: writers.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) {
          final LitEntry w = writers[i];
          return SizedBox(
            width: 96,
            child: InkWell(
              borderRadius: AppRadius.cardBorder,
              onTap: () => openLit(context, w.id),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: AppSpacing.xxs),
                  GSWriterSeal(entry: w, size: 76),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    w.title.resolve(locale),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.deepBrown,
                    ),
                  ),
                  if (lifeSpan(w, l10n) case final String span)
                    Text(
                      span,
                      maxLines: 1,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A row of book covers on a wooden shelf.
class BookShelf extends StatelessWidget {
  const BookShelf({
    super.key,
    required this.works,
    this.padding = EdgeInsets.zero,
  });

  final List<LitEntry> works;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    const double coverW = 108;
    return SizedBox(
      height: coverW * 1.42 + 22,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 14,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[Color(0xFF8A5A33), Color(0xFF5C3A1E)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
          ListView.separated(
            padding: padding,
            scrollDirection: Axis.horizontal,
            itemCount: works.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Semantics(
                  button: true,
                  label: <String>[
                    works[i].title.resolve(locale),
                    ?works[i].info.author?.title.resolve(locale),
                  ].join(', '),
                  child: GestureDetector(
                    onTap: () => openLit(context, works[i].id),
                    child: GSBookCover(entry: works[i], width: coverW),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The ages as beads on a thread; the chosen one opens below with its
/// writers.
class EraJourney extends StatelessWidget {
  const EraJourney({
    super.key,
    required this.all,
    required this.chosen,
    required this.onChosen,
  });

  final List<LitEntry> all;
  final LitEra chosen;
  final ValueChanged<LitEra> onChosen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<LitEntry> writers = <LitEntry>[
      for (final LitEntry e in inEra(all, chosen))
        if (e.kind == LitKind.writer) e,
    ];
    final LitEntry? page = eraPage(all, chosen);
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1, 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 96 * scale,
          child: CustomPaint(
            painter: _ThreadPainter(),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              children: <Widget>[
                for (final LitEra era in LitEra.values)
                  _Bead(
                    era: era,
                    on: era == chosen,
                    onTap: () => onChosen(era),
                  ),
              ],
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: AppMotion.resolve(context, AppMotion.standard),
          child: Container(
            key: ValueKey<LitEra>(chosen),
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: chosen.ink.withValues(alpha: 0.07),
              borderRadius: AppRadius.cardBorder,
              border: Border(left: BorderSide(color: chosen.ink, width: 4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  chosen.title(l10n),
                  style: AppTextStyles.heritageH3.copyWith(color: chosen.ink),
                ),
                Text(
                  '${chosen.years(l10n)} · ${chosen.also(l10n)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                if (page?.item.about?.resolve(locale) case final String about)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      about,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                if (writers.isEmpty)
                  Text(
                    l10n.litEraEmpty,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  )
                else
                  WriterShelf(writers: writers),
                if (page != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => openLit(context, page.id),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(l10n.litEraOpen),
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

class _ThreadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height * 0.34;
    final Paint thread = Paint()
      ..color = AppColors.maroon.withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final Path p = Path()..moveTo(0, y);
    for (double x = 0; x < size.width; x += 40) {
      p.quadraticBezierTo(x + 10, y - 4, x + 20, y);
      p.quadraticBezierTo(x + 30, y + 4, x + 40, y);
    }
    canvas.drawPath(p, thread);
  }

  @override
  bool shouldRepaint(_ThreadPainter old) => false;
}

class _Bead extends StatelessWidget {
  const _Bead({required this.era, required this.on, required this.onTap});

  final LitEra era;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double d = on ? 40 : 30;
    return Semantics(
      button: true,
      selected: on,
      label: '${era.title(l10n)}, ${era.years(l10n)}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 92,
          child: ExcludeSemantics(
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: 44,
                  child: Center(
                    child: AnimatedContainer(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      width: d,
                      height: d,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on ? era.ink : AppColors.warmWhite,
                        border: Border.all(color: era.ink, width: 2.5),
                        boxShadow: on
                            ? <BoxShadow>[
                                BoxShadow(
                                  color: era.ink.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '${era.index + 1}',
                          style: AppTextStyles.caption.copyWith(
                            color: on ? AppColors.warmWhite : era.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  era.title(l10n),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppTextStyles.caption.copyWith(
                    color: on ? era.ink : AppColors.deepBrown,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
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

/// Today's line on handmade paper, with its meaning and a share button.
class LineOfDayCard extends StatefulWidget {
  const LineOfDayCard({super.key, required this.quote});

  final LitQuote quote;

  @override
  State<LineOfDayCard> createState() => _LineOfDayCardState();
}

class _LineOfDayCardState extends State<LineOfDayCard> {
  bool _meaning = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final LitQuote q = widget.quote;
    final String name = q.writer.title.resolve(locale);
    final String? meaning = q.line.en;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF1DA),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.deepBrown.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: 8,
            top: -6,
            child: ExcludeSemantics(
              child: Text(
                '“',
                style: TextStyle(
                  fontSize: 96,
                  height: 1,
                  color: AppColors.maroon.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.wb_twilight_rounded,
                      color: AppColors.terracotta,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.litLineTitle,
                          style: AppTextStyles.overline.copyWith(
                            color: AppColors.terracotta,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  q.line.gu,
                  style: const TextStyle(
                    fontFamily: AppFontFamilies.serifGujarati,
                    fontSize: 20,
                    height: 1.65,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepBrown,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                InkWell(
                  onTap: () => openLit(context, q.writer.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      l10n.litLineBy(name),
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.maroon,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (_meaning && meaning != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      meaning,
                      style: AppTextStyles.body.copyWith(
                        fontStyle: FontStyle.italic,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: <Widget>[
                    if (meaning != null)
                      TextButton.icon(
                        onPressed: () => setState(() => _meaning = !_meaning),
                        icon: Icon(
                          _meaning
                              ? Icons.expand_less_rounded
                              : Icons.translate_rounded,
                        ),
                        label: Text(l10n.litLineMeaning),
                      ),
                    Builder(
                      builder: (BuildContext anchor) => TextButton.icon(
                        onPressed: () => shareContent(
                          anchor,
                          text: l10n.litLineShare(q.line.gu, name),
                          subject: l10n.litLineTitle,
                        ),
                        icon: const Icon(Icons.share_outlined),
                        label: Text(l10n.litShare),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Firsts of Gujarati literature down a vertical thread.
class FirstsTimeline extends StatelessWidget {
  const FirstsTimeline({super.key, required this.entries});

  final List<LitEntry> entries;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      children: <Widget>[
        for (int i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 58,
                  child: Text(
                    entries[i].when?.toString() ?? '',
                    textAlign: TextAlign.end,
                    style: AppTextStyles.title.copyWith(
                      color: inkOf(entries[i]),
                    ),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: CustomPaint(
                    painter: _TickPainter(
                      color: inkOf(entries[i]),
                      first: i == 0,
                      last: i == entries.length - 1,
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => openLit(context, entries[i].id),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            entries[i].info.firstOf!.resolve(locale),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          ),
                          Text(
                            entries[i].title.resolve(locale),
                            style: AppTextStyles.title,
                          ),
                          if (entries[i].info.author?.title.resolve(locale)
                              case final String by)
                            Text(by, style: AppTextStyles.bodySmall),
                        ],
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

class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.color,
    required this.first,
    required this.last,
  });

  final Color color;
  final bool first;
  final bool last;

  @override
  void paint(Canvas canvas, Size size) {
    final double x = size.width / 2;
    final Paint line = Paint()
      ..color = AppColors.border
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(x, first ? 12 : 0),
      Offset(x, last ? 12 : size.height),
      line,
    );
    canvas.drawCircle(Offset(x, 12), 7, Paint()..color = color);
    canvas.drawCircle(Offset(x, 12), 3, Paint()..color = AppColors.cream);
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.color != color || old.first != first || old.last != last;
}

/// A form of writing, as a tile in a grid.
class FormTile extends StatelessWidget {
  const FormTile({super.key, required this.entry});

  final LitEntry entry;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LitFamily family = entry.info.form?.family ?? LitFamily.verse;
    final String? sub = entry.title.alternate(locale);
    return Material(
      color: family.cloth.withValues(alpha: 0.08),
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => openLit(context, entry.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(family.icon, color: family.cloth),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                entry.title.resolve(locale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title.copyWith(color: family.cloth),
              ),
              Text(
                sub ?? family.label(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Read", "To read" (works) or "Favourite" (writers) buttons.
class ShelfButtons extends ConsumerWidget {
  const ShelfButtons({super.key, required this.entry});

  final LitEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LiteratureShelf shelf = ref.watch(literatureShelfProvider);
    final LiteratureShelfController c = ref.read(
      literatureShelfProvider.notifier,
    );
    Widget chip(ShelfMark mark, IconData off, IconData on, String label) {
      final bool set = shelf.has(mark, entry.id);
      return FilterChip(
        selected: set,
        showCheckmark: false,
        avatar: Icon(set ? on : off, size: 18),
        label: Text(label),
        onSelected: (_) => c.toggle(mark, entry.id),
      );
    }

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: entry.kind == LitKind.work
          ? <Widget>[
              chip(
                ShelfMark.toRead,
                Icons.bookmark_border_rounded,
                Icons.bookmark_rounded,
                l10n.litMarkToRead,
              ),
              chip(
                ShelfMark.read,
                Icons.check_circle_outline_rounded,
                Icons.check_circle_rounded,
                l10n.litMarkRead,
              ),
            ]
          : <Widget>[
              chip(
                ShelfMark.loved,
                Icons.favorite_border_rounded,
                Icons.favorite_rounded,
                l10n.litMarkLoved,
              ),
            ],
    );
  }
}

/// Plain text, or null when the value is empty.
String? textOf(LocalizedText? v, Locale locale) {
  final String? s = v?.resolve(locale);
  return s == null || s.trim().isEmpty ? null : s;
}
