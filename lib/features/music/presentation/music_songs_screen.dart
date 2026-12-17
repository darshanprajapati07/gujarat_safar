import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/music_player.dart';
import '../domain/music.dart';
import 'music_art.dart';
import 'music_screen.dart' show sortSingers;
import 'music_widgets.dart';

/// Every song: search, filter by singer, type, region and more, and sort.
class MusicSongsScreen extends ConsumerStatefulWidget {
  const MusicSongsScreen({
    super.key,
    this.initial = const MusicFilter(),
    this.search = false,
  });

  final MusicFilter initial;

  /// Opened from the search box: show the keyboard straight away.
  final bool search;

  @override
  ConsumerState<MusicSongsScreen> createState() => _MusicSongsScreenState();
}

class _MusicSongsScreenState extends ConsumerState<MusicSongsScreen> {
  late MusicFilter _filter = widget.initial;
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(MusicFilter f) => setState(() => _filter = f);

  Future<void> _open(MusicCatalog catalog) async {
    FocusScope.of(context).unfocus();
    final MusicFilter? f = await showModalBottomSheet<MusicFilter>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext _) =>
          _FilterSheet(catalog: catalog, initial: _filter),
    );
    if (f != null && mounted) _set(f);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.musicAllSongs)),
      body: MusicCatalogView(
        builder: (BuildContext context, MusicCatalog catalog) {
          final List<Track> songs = _filter.apply(catalog.tracks);
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: TextField(
                    controller: _text,
                    autofocus: widget.search,
                    textInputAction: TextInputAction.search,
                    onChanged: (String v) => _set(_filter.copyWith(text: v)),
                    decoration: InputDecoration(
                      hintText: l10n.musicSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _filter.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.musicClearSearch,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _text.clear();
                                _set(_filter.copyWith(text: ''));
                              },
                            ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _ActiveRow(
                  catalog: catalog,
                  filter: _filter,
                  onOpen: () => _open(catalog),
                  onChanged: _set,
                ),
              ),
              if (songs.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: <Widget>[
                        Text(
                          l10n.musicNoMatch,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                        if (_filter.count > 0)
                          TextButton(
                            onPressed: () => _set(
                              MusicFilter(
                                text: _filter.text,
                                sort: _filter.sort,
                              ),
                            ),
                            child: Text(l10n.musicFilterClear),
                          ),
                      ],
                    ),
                  ),
                )
              else ...<Widget>[
                SliverToBoxAdapter(
                  child: PlayRow(tracks: songs, source: l10n.musicAllSongs),
                ),
                SliverList.builder(
                  itemCount: songs.length,
                  itemBuilder: (BuildContext context, int i) => TrackTile(
                    track: songs[i],
                    from: songs,
                    source: l10n.musicAllSongs,
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            ],
          );
        },
      ),
    );
  }
}

/// "12 songs", Shuffle and Play. Shared by every list of songs.
class PlayRow extends ConsumerWidget {
  const PlayRow({super.key, required this.tracks, this.source});

  final List<Track> tracks;
  final String? source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MusicPlayer player = ref.read(musicPlayerProvider.notifier);
    final Duration total = tracks.fold(
      Duration.zero,
      (Duration d, Track t) => d + (t.duration ?? Duration.zero),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              <String>[
                l10n.musicStatSongs(tracks.length),
                // Only when every length is known, or it would mislead.
                if (tracks.every((Track t) => t.duration != null))
                  musicClock(total),
              ].join(' · '),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ),
          IconButton.outlined(
            tooltip: l10n.musicShuffle,
            color: AppColors.maroon,
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: () => player.playShuffled(tracks, source: source),
          ),
          const SizedBox(width: AppSpacing.xs),
          FilledButton.icon(
            onPressed: () => player.playAll(tracks, source: source),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.musicPlayAll),
          ),
        ],
      ),
    );
  }
}

/// The filter button, then each choice made, removable with a tap.
class _ActiveRow extends StatelessWidget {
  const _ActiveRow({
    required this.catalog,
    required this.filter,
    required this.onOpen,
    required this.onChanged,
  });

  final MusicCatalog catalog;
  final MusicFilter filter;
  final VoidCallback onOpen;
  final ValueChanged<MusicFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<(String, MusicFilter)> on = <(String, MusicFilter)>[
      if (filter.singerId case final String id)
        (
          catalog.singer(id)?.name.resolve(locale) ?? l10n.musicFieldSinger,
          filter.copyWith(singerId: () => null),
        ),
      if (filter.type case final MusicType t)
        (t.label(l10n), filter.copyWith(type: () => null)),
      if (filter.region case final Region r)
        (r.label(l10n), filter.copyWith(region: () => null)),
      if (filter.occasion case final MusicOccasion o)
        (o.label(l10n), filter.copyWith(occasion: () => null)),
      if (filter.instrument case final String gu)
        (
          catalog.instruments
              .firstWhere(
                (LocalizedText i) => i.gu == gu,
                orElse: () => LocalizedText(gu: gu),
              )
              .resolve(locale),
          filter.copyWith(instrument: () => null),
        ),
      if (filter.decade case final int d)
        (l10n.musicDecade('$d'), filter.copyWith(decade: () => null)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: <Widget>[
          ActionChip(
            avatar: const Icon(Icons.tune_rounded, size: 18),
            label: Text(
              filter.count == 0
                  ? l10n.musicFilter
                  : l10n.musicFilterCount(filter.count),
            ),
            onPressed: onOpen,
          ),
          for (final (String label, MusicFilter without) in on)
            InputChip(
              label: Text(label),
              selected: true,
              showCheckmark: false,
              deleteIconColor: AppColors.warmWhite,
              onDeleted: () => onChanged(without),
            ),
        ],
      ),
    );
  }
}

/// Offers only choices that some song has, and counts the result live.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.catalog, required this.initial});

  final MusicCatalog catalog;
  final MusicFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late MusicFilter _f = widget.initial;
  String _singer = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final MusicCatalog catalog = widget.catalog;

    Widget section<T>(
      String title,
      Iterable<(T, String)> options,
      T? chosen,
      MusicFilter Function(T? value) pick, {
      Widget? above,
    }) {
      final List<(T, String)> list = options.toList();
      if (list.isEmpty && above == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(title, style: AppTextStyles.title),
            ),
            const SizedBox(height: AppSpacing.xxs),
            ?above,
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final (T value, String label) in list)
                  ChoiceChip(
                    label: Text(label),
                    selected: value == chosen,
                    onSelected: (bool on) =>
                        setState(() => _f = pick(on ? value : null)),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    final List<Singer> singers = <Singer>[
      for (final Singer s in sortSingers(catalog))
        if (catalog.bySinger(s.id).isNotEmpty) s,
    ];
    final bool many = singers.length > 12;
    final String q = _singer.trim().toLowerCase();
    final Iterable<Singer> found = singers.where(
      (Singer s) =>
          q.isEmpty ||
          s.name.gu.contains(q) ||
          (s.name.en ?? '').toLowerCase().contains(q),
    );
    final int count = _f.apply(catalog.tracks).length;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.xs,
                0,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.musicFilter,
                      style: AppTextStyles.heritageH2,
                    ),
                  ),
                  TextButton(
                    onPressed: _f.count == 0
                        ? null
                        : () => setState(
                            () =>
                                _f = MusicFilter(text: _f.text, sort: _f.sort),
                          ),
                    child: Text(l10n.musicFilterClear),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: <Widget>[
                  section<String>(
                    l10n.musicFieldSinger,
                    (many ? found.take(12) : singers).map(
                      (Singer s) => (s.id, s.name.resolve(locale)),
                    ),
                    _f.singerId,
                    (String? v) => _f.copyWith(singerId: () => v),
                    above: many
                        ? Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: TextField(
                              onChanged: (String v) =>
                                  setState(() => _singer = v),
                              decoration: InputDecoration(
                                hintText: l10n.musicFilterFindSinger,
                                prefixIcon: const Icon(Icons.search_rounded),
                              ),
                            ),
                          )
                        : null,
                  ),
                  section<MusicType>(
                    l10n.musicFieldType,
                    catalog.types.map((MusicType t) => (t, t.label(l10n))),
                    _f.type,
                    (MusicType? v) => _f.copyWith(type: () => v),
                  ),
                  section<Region>(
                    l10n.musicFieldRegion,
                    catalog.regions.map((Region r) => (r, r.label(l10n))),
                    _f.region,
                    (Region? v) => _f.copyWith(region: () => v),
                  ),
                  section<MusicOccasion>(
                    l10n.musicFieldOccasion,
                    MusicOccasion.values
                        .where(
                          (MusicOccasion o) =>
                              catalog.tracks.any((Track t) => t.occasion == o),
                        )
                        .map((MusicOccasion o) => (o, o.label(l10n))),
                    _f.occasion,
                    (MusicOccasion? v) => _f.copyWith(occasion: () => v),
                  ),
                  section<String>(
                    l10n.musicFieldInstruments,
                    catalog.instruments
                        .take(20)
                        .map((LocalizedText i) => (i.gu, i.resolve(locale))),
                    _f.instrument,
                    (String? v) => _f.copyWith(instrument: () => v),
                  ),
                  section<int>(
                    l10n.musicFieldDecade,
                    catalog.decades.map((int d) => (d, l10n.musicDecade('$d'))),
                    _f.decade,
                    (int? v) => _f.copyWith(decade: () => v),
                  ),
                  section<MusicSort>(
                    l10n.musicSort,
                    <(MusicSort, String)>[
                      (MusicSort.title, l10n.musicSortTitle),
                      (MusicSort.newest, l10n.musicSortNewest),
                      (MusicSort.oldest, l10n.musicSortOldest),
                      (MusicSort.added, l10n.musicSortAdded),
                    ],
                    _f.sort,
                    (MusicSort? v) => _f.copyWith(sort: v ?? MusicSort.title),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: count == 0
                        ? null
                        : () => Navigator.of(context).pop(_f),
                    child: Text(l10n.musicFilterShow(count)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
