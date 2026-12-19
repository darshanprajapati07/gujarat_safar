import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/story_item.dart';
import '../../audio/domain/audio_track.dart';
import '../../audio/presentation/audio_tracks.dart';
import '../../audio/presentation/listen_widgets.dart';
import '../../saved/application/saved_story_controller.dart';
import '../application/people_providers.dart';
import '../application/reading_progress.dart';
import '../domain/people.dart';
import 'people_presentation.dart';

/// The reader for a folk tale: the whole text, word for word, on a warm
/// page. Long tales open chapter by chapter. Remembers how far you read,
/// lets you change the size of the letters, and ends with the next tale.
class TaleReaderView extends ConsumerStatefulWidget {
  const TaleReaderView({super.key, required this.item});

  final StoryItem item;

  @override
  ConsumerState<TaleReaderView> createState() => _ReaderState();
}

typedef _Range = ({LocalizedText title, int start, int end});

class _ReaderState extends ConsumerState<TaleReaderView> {
  final ScrollController _scroll = ScrollController();
  late final List<_Range> _chapters = widget.item.chapterRanges;
  int _chapter = 0;
  bool _restored = false;

  StoryItem get _item => widget.item;
  int get _count => _chapters.isEmpty ? 1 : _chapters.length;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    final TaleProgress? p = ref.read(readingProgressProvider).tales[_item.id];
    if (p != null && !p.finished && _chapters.isNotEmpty) {
      _chapter = (p.fraction * _count).floor().clamp(0, _count - 1);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _restore(p));
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// Back to where the reader stopped last time.
  void _restore(TaleProgress? p) {
    if (!mounted || _restored) return;
    _restored = true;
    if (p == null || p.finished || p.fraction < 0.02) {
      _save(0);
      return;
    }
    final double within = p.fraction * _count - _chapter;
    if (_scroll.hasClients) {
      _scroll.jumpTo(
        (_scroll.position.maxScrollExtent * within.clamp(0, 1)).toDouble(),
      );
    }
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final ScrollPosition pos = _scroll.position;
    final double within = pos.maxScrollExtent <= 0
        ? 1
        : (pos.pixels / pos.maxScrollExtent).clamp(0, 1).toDouble();
    _save((_chapter + within) / _count);
  }

  void _save(double fraction) {
    ref
        .read(readingProgressProvider.notifier)
        .update(
          _item.id,
          title: _item.title,
          bookTitle: _item.book?.title,
          fraction: fraction,
        );
  }

  void _goChapter(int i) {
    setState(() => _chapter = i.clamp(0, _count - 1));
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _save(_chapter / _count);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final double scale = ref.watch(readerScaleProvider);
    final bool saved = ref.watch(
      savedStoryIdsProvider.select((Set<String> ids) => ids.contains(_item.id)),
    );
    final TaleProgress? progress = ref.watch(
      readingProgressProvider.select((ReadingState s) => s.tales[_item.id]),
    );
    final AudioTrack? track = storyTrack(context, _item);
    final bool last = _chapter >= _count - 1;
    final _Range? range = _chapters.isEmpty ? null : _chapters[_chapter];
    final List<LocalizedText> paras = range == null
        ? _item.body
        : _item.body.sublist(range.start, range.end);
    final String title = _item.title.resolve(locale);

    return Scaffold(
      backgroundColor: const Color(0xFFFBF3E2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBF3E2),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: progress?.fraction ?? 0,
            minHeight: 3,
            color: AppColors.terracotta,
            backgroundColor: AppColors.lightGold,
            semanticsLabel: l10n.psPercentRead(
              ((progress?.fraction ?? 0) * 100).round(),
            ),
          ),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.psReaderSmaller,
            onPressed: scale <= ReaderScaleController.min
                ? null
                : () => ref.read(readerScaleProvider.notifier).smaller(),
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            tooltip: l10n.psReaderBigger,
            onPressed: scale >= ReaderScaleController.max
                ? null
                : () => ref.read(readerScaleProvider.notifier).bigger(),
            icon: const Icon(Icons.text_increase),
          ),
          PopupMenuButton<String>(
            onSelected: (String v) {
              switch (v) {
                case 'save':
                  ref
                      .read(savedStoryIdsProvider.notifier)
                      .toggle(_item.id, title: _item.title);
                case 'share':
                  shareContent(
                    context,
                    text: buildShareText(
                      context,
                      title: _item.title,
                      subtitle: _item.book?.title,
                    ),
                    subject: title,
                  );
                case 'again':
                  ref.read(readingProgressProvider.notifier).forget(_item.id);
                  _goChapter(0);
              }
            },
            itemBuilder: (_) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'save',
                child: Text(saved ? l10n.cultureUnsave : l10n.cultureSave),
              ),
              PopupMenuItem<String>(value: 'share', child: Text(l10n.share)),
              PopupMenuItem<String>(
                value: 'again',
                child: Text(l10n.psReaderMarkUnread),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          if (_chapter == 0) ...<Widget>[
            _Header(item: _item, chapters: _chapters.length),
            _OriginalNote(english: locale.languageCode != 'gu'),
            if (track != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              ListenCard(track: track),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
          if (range != null) ...<Widget>[
            _ChapterBar(
              index: _chapter,
              count: _count,
              title: range.title.resolve(locale),
              onPick: () => _pickChapter(context),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          for (final LocalizedText p in paras)
            _Paragraph(text: p.gu, scale: scale),
          const SizedBox(height: AppSpacing.lg),
          if (!last)
            FilledButton.icon(
              onPressed: () => _goChapter(_chapter + 1),
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                '${l10n.psReaderChapterN(_chapter + 2)}: '
                '${_chapters[_chapter + 1].title.resolve(locale)}',
              ),
            )
          else
            _Ending(item: _item),
          if (_chapter > 0) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: () => _goChapter(_chapter - 1),
              icon: const Icon(Icons.arrow_back),
              label: Text(l10n.psReaderChapterN(_chapter)),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickChapter(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int? i = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(l10n.psReaderChapters, style: AppTextStyles.title),
            ),
            for (int c = 0; c < _chapters.length; c++)
              ListTile(
                selected: c == _chapter,
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: c == _chapter
                      ? AppColors.maroon
                      : AppColors.lightGold,
                  child: Text(
                    psNum(context, c + 1),
                    style: AppTextStyles.caption.copyWith(
                      color: c == _chapter
                          ? AppColors.warmWhite
                          : AppColors.deepBrown,
                    ),
                  ),
                ),
                title: Text(_chapters[c].title.resolve(locale)),
                onTap: () => Navigator.of(context).pop(c),
              ),
          ],
        ),
      ),
    );
    if (i != null) _goChapter(i);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item, required this.chapters});

  final StoryItem item;
  final int chapters;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final FeaturedItem? book = item.book;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (book != null)
          ActionChip(
            avatar: const Icon(
              Icons.menu_book_outlined,
              size: 18,
              color: AppColors.maroon,
            ),
            label: Text(book.title.resolve(locale)),
            onPressed: () => context.push(AppRoutes.cultureItem(book.id)),
          ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(
            item.title.resolve(locale),
            textAlign: TextAlign.center,
            style: AppTextStyles.heritageH1.copyWith(color: AppColors.maroon),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          <String>[
            if (item.minutes case final int m) l10n.psMinutes(m),
            if (chapters > 1)
              '${psNum(context, chapters)} ${l10n.psReaderChapters}',
          ].join(' · '),
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.sm),
        const _Ornament(),
      ],
    );
  }
}

/// A small row of diamonds and a diya, the way old books mark a break.
class _Ornament extends StatelessWidget {
  const _Ornament();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          Transform.rotate(
            angle: 0.785,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: 6,
              height: 6,
              color: AppColors.gold,
            ),
          ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Icon(
            Icons.local_fire_department,
            size: 18,
            color: AppColors.terracotta,
          ),
        ),
        for (int i = 0; i < 3; i++)
          Transform.rotate(
            angle: 0.785,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: 6,
              height: 6,
              color: AppColors.gold,
            ),
          ),
      ],
    ),
  );
}

/// Says the text is the original: and in English, why there's no
/// translation.
class _OriginalNote extends StatelessWidget {
  const _OriginalNote({required this.english});

  final bool english;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.verified_outlined, size: 18, color: AppColors.green),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              english
                  ? '${l10n.psReaderOriginal} ${l10n.psReaderOriginalEn}'
                  : l10n.psReaderOriginal,
              style: AppTextStyles.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterBar extends StatelessWidget {
  const _ChapterBar({
    required this.index,
    required this.count,
    required this.title,
    required this.onPick,
  });

  final int index;
  final int count;
  final String title;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.lightMaroon,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              Text(
                '${psNum(context, index + 1)} / ${psNum(context, count)}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.maroon,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppTextStyles.heritageH3.copyWith(
                      color: AppColors.maroon,
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: l10n.psReaderChapters,
                child: const Icon(Icons.list_alt, color: AppColors.maroon),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One paragraph. Lines of verse (a duho, a song) are set apart, centred
/// and in maroon, as the books print them.
class _Paragraph extends StatelessWidget {
  const _Paragraph({required this.text, required this.scale});

  final String text;
  final double scale;

  bool get _verse {
    final List<String> lines = text.split('\n');
    if (lines.length < 2) return false;
    final double avg =
        lines.fold<int>(0, (int s, String l) => s + l.length) / lines.length;
    return avg < 48;
  }

  /// A paragraph that is only a decoration: stars, flowers, dashes.
  bool get _ornament => !RegExp(r'[઀-૿A-Za-z0-9]').hasMatch(text);

  /// A section number the book prints on its own line ("૨", "(૩)").
  bool get _section =>
      RegExp(r'^[\[(]?[\u0AE6-\u0AEF0-9]{1,3}[\])]?\.?$').hasMatch(text.trim());

  @override
  Widget build(BuildContext context) {
    if (_section) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: <Widget>[
            const Expanded(child: Divider(color: AppColors.gold)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                text.trim(),
                style: AppTextStyles.heritageH3.copyWith(
                  color: AppColors.maroon,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.gold)),
          ],
        ),
      );
    }
    if (_ornament) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: _Ornament(),
      );
    }
    final TextStyle base = TextStyle(
      fontFamily: AppFontFamilies.serifGujarati,
      fontSize: 17 * scale,
      height: 1.75,
      color: AppColors.deepBrown,
    );
    if (_verse) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
            horizontal: AppSpacing.sm,
          ),
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.gold, width: 3)),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: base.copyWith(
              color: AppColors.maroon,
              fontSize: 16 * scale,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(text, style: base),
    );
  }
}

/// The end: a "the end" mark, the people in the tale, the next and
/// previous tale in the book, and where the text comes from.
class _Ending extends ConsumerWidget {
  const _Ending({required this.item});

  final StoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<PsEntry> all =
        ref.watch(peopleProvider).value ?? const <PsEntry>[];
    final ({TaleRef? previous, TaleRef? next}) around = item.book == null
        ? (previous: null, next: null)
        : neighbours(all, item.book!.id, item.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _Ornament(),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.psReaderEnd,
          textAlign: TextAlign.center,
          style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (item.people.isNotEmpty) ...<Widget>[
          Text(l10n.psReaderPeople, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final FeaturedItem p in item.people)
                ActionChip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: Text(p.title.resolve(locale)),
                  onPressed: () => context.push(AppRoutes.cultureItem(p.id)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (around.next != null)
          FilledButton.icon(
            onPressed: () =>
                context.pushReplacement(AppRoutes.storyItem(around.next!.id)),
            icon: const Icon(Icons.arrow_forward),
            label: Text(
              '${l10n.psReaderNext}: ${around.next!.title.resolve(locale)}',
            ),
          ),
        if (around.previous != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: () => context.pushReplacement(
              AppRoutes.storyItem(around.previous!.id),
            ),
            icon: const Icon(Icons.arrow_back),
            label: Text(
              '${l10n.psReaderPrevious}: '
              '${around.previous!.title.resolve(locale)}',
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        const GSCraftBand(pattern: CraftPattern.ajrakh, height: 8),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.psReaderSource,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        if (item.sourceUrl case final String url)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => openExternal(
                context,
                Uri.parse(url),
                failedMessage: l10n.eventsOpenFailed,
              ),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.psReaderOpenSource),
            ),
          ),
      ],
    );
  }
}
