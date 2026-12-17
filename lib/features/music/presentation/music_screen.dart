import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/paged_result.dart';
import '../../../models/region.dart';
import '../../events/application/events_providers.dart';
import '../../explore/application/explore_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/music_library.dart';
import '../application/music_player.dart';
import '../application/music_providers.dart';
import '../domain/music.dart';
import 'music_art.dart';
import 'music_widgets.dart';

/// Published articles about music (instruments, traditions): the folk-music
/// category of the culture pages.
final musicReadingProvider = FutureProvider.autoDispose<List<FeaturedItem>>((
  ref,
) async {
  final PagedResult<FeaturedItem> page = await ref
      .watch(categoryRepositoryProvider)
      .load(CultureCategory.folkMusic);
  return page.items;
});

/// Explore → Music.
class MusicScreen extends ConsumerWidget {
  const MusicScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(CultureCategory.folkMusic.label(l10n)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.musicLibrary,
            icon: const Icon(Icons.library_music_outlined),
            onPressed: () => context.push(AppRoutes.musicLibrary),
          ),
        ],
      ),
      body: MusicCatalogView(
        builder: (BuildContext context, MusicCatalog catalog) => GSKiteRefresh(
          onRefresh: () async {
            ref
              ..invalidate(musicCatalogProvider)
              ..invalidate(musicReadingProvider);
            await ref
                .read(musicCatalogProvider.future)
                .catchError((Object _) => MusicCatalog());
          },
          child: _Home(catalog: catalog),
        ),
      ),
    );
  }
}

class _Home extends ConsumerWidget {
  const _Home({required this.catalog});

  final MusicCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FeaturedItem> reading =
        ref.watch(musicReadingProvider).value ?? const <FeaturedItem>[];
    const Widget suggest = Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        0,
      ),
      child: _SuggestCard(),
    );

    if (catalog.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: <Widget>[
          _Hero(catalog: catalog),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: Icons.music_note_outlined,
              title: l10n.musicEmptyTitle,
              message: l10n.musicEmptyBody,
            ),
          ),
          if (reading.isNotEmpty) _Reading(items: reading),
          suggest,
        ],
      );
    }

    final MusicLibrary library = ref.watch(musicLibraryProvider);
    final List<Track> recent = catalog.resolve(library.recentIds);
    final MusicHour? hour = musicHourOf(ref.watch(todayProvider).hour);
    final List<Track> now = songsForHour(catalog.tracks, hour);
    final List<TeamPlaylist> lists =
        ref.watch(musicPlaylistsProvider).value ?? const <TeamPlaylist>[];
    final List<Track> added = const MusicFilter(sort: MusicSort.added)
        .apply(catalog.tracks);
    final List<MusicType> types = catalog.types;
    final List<int> decades = catalog.decades;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(catalog: catalog),
        const _SearchBox(),
        const _QuickGrid(),
        if (types.length > 1)
          _ChipRow(
            children: <Widget>[
              for (final MusicType t in types)
                _ClothChip(
                  label: t.label(l10n),
                  color: t.color,
                  onTap: () => context.push(AppRoutes.musicSongs(type: t.name)),
                ),
            ],
          ),
        if (recent.isNotEmpty)
          _Shelf(
            title: l10n.musicRecent,
            band: CraftPattern.bandhani,
            onAll: () => context.push(AppRoutes.musicShelf('recent')),
            height: 190,
            children: _cards(recent, l10n.musicRecent),
          ),
        if (now.isNotEmpty)
          _Shelf(
            title: switch (hour!) {
              MusicHour.morning => l10n.musicHourMorning,
              MusicHour.evening => l10n.musicHourEvening,
              MusicHour.night => l10n.musicHourNight,
            },
            band: CraftPattern.kairi,
            height: 190,
            children: _cards(now, null),
          ),
        if (lists.isNotEmpty)
          _Shelf(
            title: l10n.musicPlaylists,
            band: CraftPattern.patola,
            height: 214,
            children: <Widget>[
              for (final TeamPlaylist p in lists)
                _PlaylistCard(list: p, catalog: catalog),
            ],
          ),
        if (catalog.singers.isNotEmpty)
          _Shelf(
            title: l10n.musicSingers,
            band: CraftPattern.lippan,
            onAll: () => context.push(AppRoutes.musicSingers),
            height: 148,
            children: <Widget>[
              for (final Singer s in sortSingers(catalog).take(15))
                _SingerCard(singer: s),
            ],
          ),
        _Shelf(
          title: l10n.musicNew,
          band: CraftPattern.ajrakh,
          onAll: () => context.push(AppRoutes.musicSongs(sort: 'added')),
          height: 190,
          children: _cards(added, l10n.musicNew),
        ),
        if (catalog.regions.isNotEmpty) _Regions(catalog: catalog),
        if (decades.length > 1) ...<Widget>[
          _Title(l10n.musicDecades),
          _ChipRow(
            children: <Widget>[
              for (final int d in decades)
                _ClothChip(
                  label: l10n.musicDecade('$d'),
                  color: AppColors.darkMaroon,
                  onTap: () => context.push(AppRoutes.musicSongs(decade: '$d')),
                ),
            ],
          ),
        ],
        if (reading.isNotEmpty) _Reading(items: reading),
        suggest,
      ],
    );
  }

  static List<Widget> _cards(List<Track> tracks, String? source) {
    final List<Track> shown = tracks.take(12).toList();
    return <Widget>[
      for (final Track t in shown)
        _SongCard(track: t, from: shown, source: source),
    ];
  }
}

/// Featured singers first, then by how many songs they have.
List<Singer> sortSingers(MusicCatalog catalog) {
  final Map<String, int> songs = <String, int>{
    for (final Singer s in catalog.singers) s.id: catalog.bySinger(s.id).length,
  };
  return List<Singer>.of(catalog.singers)..sort((Singer a, Singer b) {
    if (a.featured != b.featured) return a.featured ? -1 : 1;
    final int by = songs[b.id]!.compareTo(songs[a.id]!);
    return by != 0 ? by : a.name.gu.compareTo(b.name.gu);
  });
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.catalog});

  final MusicCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
        AppSpacing.screenHorizontal,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.maroon, AppColors.darkMaroon],
        ),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSToran(height: 26),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.musicHeroTitle,
                          style: AppTextStyles.heritageH1.copyWith(
                            color: AppColors.warmWhite,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.musicHeroBody,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.lightGold,
                        ),
                      ),
                      if (!catalog.isEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          <String>[
                            l10n.musicStatSongs(catalog.tracks.length),
                            if (catalog.singers.isNotEmpty)
                              l10n.musicStatSingers(catalog.singers.length),
                          ].join(' · '),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: AppColors.darkMaroon,
                          ),
                          onPressed: () => ref
                              .read(musicPlayerProvider.notifier)
                              .playShuffled(
                                catalog.tracks,
                                source: l10n.musicHeroTitle,
                              ),
                          icon: const Icon(Icons.shuffle_rounded),
                          label: Text(l10n.musicShuffleAll),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ExcludeSemantics(
                  child: ClipOval(
                    child: CustomPaint(
                      size: const Size.square(92),
                      painter: RosettePainter(
                        color: MusicType.garba.color,
                        seed: 5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.sankheda, height: 14),
        ],
      ),
    );
  }
}

/// Looks like a search field; opens the song list ready to type.
class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        0,
      ),
      child: Material(
        color: AppColors.warmWhite,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.pillBorder,
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: AppRadius.pillBorder,
          onTap: () => context.push(AppRoutes.musicSongs(search: true)),
          child: Semantics(
            button: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 14,
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.search_rounded, color: AppColors.maroon),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).musicSearchHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Four quick ways in: liked, my music, downloads, all songs.
class _QuickGrid extends StatelessWidget {
  const _QuickGrid();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget tile(IconData icon, String label, Color color, String route) =>
        Expanded(
          child: Material(
            color: AppColors.warmWhite,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.buttonBorder,
              side: BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              onTap: () => context.push(route),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 56,
                    color: color,
                    child: Icon(icon, color: AppColors.warmWhite),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    const SizedBox gap = SizedBox(width: AppSpacing.xs);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              tile(
                Icons.favorite_rounded,
                l10n.musicLiked,
                AppColors.maroon,
                AppRoutes.musicShelf('liked'),
              ),
              gap,
              tile(
                Icons.library_music_rounded,
                l10n.musicLibrary,
                MusicType.lokgeet.color,
                AppRoutes.musicLibrary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              tile(
                Icons.download_done_rounded,
                l10n.musicDownloads,
                MusicType.halarda.color,
                AppRoutes.musicShelf('downloads'),
              ),
              gap,
              tile(
                Icons.queue_music_rounded,
                l10n.musicAllSongs,
                MusicType.raas.color,
                AppRoutes.musicSongs(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, {this.onAll});

  final String title;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.screenHorizontal,
      AppSpacing.xl,
      AppSpacing.screenHorizontal,
      AppSpacing.xs,
    ),
    child: GSSectionHeader(
      title: title,
      actionLabel: onAll == null
          ? null
          : AppLocalizations.of(context).musicSeeAll,
      onAction: onAll,
    ),
  );
}

/// A sideways row of cards, with its own craft border underneath.
class _Shelf extends StatelessWidget {
  const _Shelf({
    required this.title,
    required this.band,
    required this.height,
    required this.children,
    this.onAll,
  });

  final String title;
  final CraftPattern band;
  final double height;
  final List<Widget> children;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) {
    // Cards hold two lines of text: grow with the user's text size.
    final double scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Title(title, onAll: onAll),
        SizedBox(
          height: height + (scale > 1 ? (scale - 1) * 60 : 0),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            itemCount: children.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, int i) => children[i],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: GSCraftBand(pattern: band, height: 8),
        ),
      ],
    );
  }
}

class _SongCard extends ConsumerWidget {
  const _SongCard({required this.track, required this.from, this.source});

  final Track track;
  final List<Track> from;
  final String? source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale locale = Localizations.localeOf(context);
    final String names = track.singerNames(locale);
    final bool playing = ref.watch(
      musicPlayerProvider.select(
        (MusicState s) => s.track?.id == track.id && s.playing,
      ),
    );
    return SizedBox(
      width: 124,
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: AppRadius.imageBorder,
          onTap: () => ref
              .read(musicPlayerProvider.notifier)
              .toggleTrack(track, from, source: source),
          onLongPress: () => showTrackMenu(context, track),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  MusicCover.track(track, size: 124),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.gold,
                        shape: BoxShape.circle,
                      ),
                      child: playing
                          ? const PlayingBars(
                              playing: true,
                              color: AppColors.darkMaroon,
                              size: 16,
                            )
                          : const Icon(
                              Icons.play_arrow_rounded,
                              color: AppColors.darkMaroon,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                track.title.resolve(locale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                names.isEmpty
                    ? track.type.label(AppLocalizations.of(context))
                    : names,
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

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({required this.list, required this.catalog});

  final TeamPlaylist list;
  final MusicCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final List<Track> tracks = catalog.resolve(list.trackIds);
    return SizedBox(
      width: 150,
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: AppRadius.imageBorder,
          onTap: () => context.push(AppRoutes.musicPlaylist(list.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MusicCover(
                id: list.id,
                color: tracks.first.type.color,
                imageUrl: list.imageUrl,
                size: 150,
              ),
              const SizedBox(height: 6),
              Text(
                list.title.resolve(Localizations.localeOf(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                AppLocalizations.of(context).musicStatSongs(tracks.length),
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

class _SingerCard extends StatelessWidget {
  const _SingerCard({required this.singer});

  final Singer singer;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 96,
    child: Semantics(
      button: true,
      child: InkWell(
        borderRadius: AppRadius.imageBorder,
        onTap: () => context.push(AppRoutes.musicSinger(singer.id)),
        child: Column(
          children: <Widget>[
            MusicCover.singer(singer, size: 92),
            const SizedBox(height: 6),
            Text(
              singer.name.resolve(Localizations.localeOf(context)),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.deepBrown,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One card per region that has songs: open its songs, or play them mixed.
class _Regions extends ConsumerWidget {
  const _Regions({required this.catalog});

  final MusicCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Title(l10n.musicRegions),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            0,
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
          ),
          child: Text(
            l10n.musicRegionsBody,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.mutedBrown,
            ),
          ),
        ),
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            children: <Widget>[
              for (final Region r in catalog.regions)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: _RegionCard(region: r, songs: catalog.byRegion(r)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RegionCard extends ConsumerWidget {
  const _RegionCard({required this.region, required this.songs});

  final Region region;
  final List<Track> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = region.label(l10n);
    return SizedBox(
      width: 196,
      child: Material(
        clipBehavior: Clip.antiAlias,
        borderRadius: AppRadius.cardBorder,
        color: AppColors.darkMaroon,
        child: Ink.image(
          image: ResizeImage(AssetImage(region.imageAssetPath), width: 500),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.45),
            BlendMode.darken,
          ),
          child: InkWell(
            onTap: () =>
                context.push(AppRoutes.musicSongs(region: region.name)),
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.heritageH3.copyWith(
                            color: AppColors.warmWhite,
                          ),
                        ),
                        Text(
                          l10n.musicStatSongs(songs.length),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.lightGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.musicRegionPlay(name),
                    color: AppColors.gold,
                    iconSize: 44,
                    icon: const Icon(Icons.play_circle_fill_rounded),
                    onPressed: () => ref
                        .read(musicPlayerProvider.notifier)
                        .playShuffled(songs, source: name),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.screenHorizontal,
      vertical: AppSpacing.xxs,
    ),
    child: Row(spacing: AppSpacing.xs, children: children),
  );
}

/// A coloured chip with a small mirror, like a patch of embroidered cloth.
class _ClothChip extends StatelessWidget {
  const _ClothChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: AppRadius.pillBorder,
    child: InkWell(
      borderRadius: AppRadius.pillBorder,
      onTap: onTap,
      child: Semantics(
        button: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const GSAbhla(size: 14, ring: AppColors.gold),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.warmWhite,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Reading extends StatelessWidget {
  const _Reading({required this.items});

  final List<FeaturedItem> items;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Title(AppLocalizations.of(context).musicReading),
        for (final FeaturedItem i in items)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            leading: ClipRRect(
              borderRadius: AppRadius.smallBorder,
              child: i.imageUrl == null
                  ? MusicCover(id: i.id, color: AppColors.terracotta, size: 52)
                  : GSNetworkImage(
                      url: i.imageUrl!,
                      width: 52,
                      height: 52,
                      decodeWidth: 160,
                    ),
            ),
            title: Text(
              i.title.resolve(locale),
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: i.subtitle == null
                ? null
                : Text(i.subtitle!.resolve(locale)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              final String? route = AppRoutes.featuredItem(i);
              if (route != null) context.push(route);
            },
          ),
      ],
    );
  }
}

class _SuggestCard extends StatelessWidget {
  const _SuggestCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightMaroon,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const GSAbhla(size: 16),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.musicSuggestTitle,
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.maroon,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.musicSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.musicSuggestButton),
          ),
        ],
      ),
    );
  }
}
