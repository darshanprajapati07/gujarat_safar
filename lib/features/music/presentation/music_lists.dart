import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/music_downloads.dart';
import '../application/music_library.dart';
import '../domain/music.dart';
import 'music_art.dart';
import 'music_screen.dart' show sortSingers;
import 'music_songs_screen.dart';
import 'music_widgets.dart';

/// Cover, name and a line about it, at the top of a list of songs.
class _Head extends StatelessWidget {
  const _Head({
    required this.cover,
    required this.title,
    this.subtitle,
    this.action,
  });

  final Widget cover;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(AppSpacing.screenHorizontal),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              cover,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(title, style: AppTextStyles.heritageH2),
                    ),
                    if (subtitle case final String s)
                      Text(
                        s,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (action != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      action!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const GSCraftBand(pattern: CraftPattern.bandhani, height: 10),
      ],
    ),
  );
}

class _IconCover extends StatelessWidget {
  const _IconCover(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 96,
    height: 96,
    decoration: BoxDecoration(
      color: color,
      borderRadius: AppRadius.imageBorder,
    ),
    child: Icon(icon, size: 44, color: AppColors.gold),
  );
}

class _Empty extends StatelessWidget {
  const _Empty(this.text, this.icon);

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
    child: GSEmptyState(icon: icon, title: text),
  );
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => Center(
    child: _Empty(
      AppLocalizations.of(context).musicNotFound,
      Icons.music_off_outlined,
    ),
  );
}

Widget _songList(
  List<Track> tracks, {
  required Widget head,
  required String source,
  List<Widget> after = const <Widget>[],
}) => CustomScrollView(
  slivers: <Widget>[
    SliverToBoxAdapter(child: head),
    if (tracks.isNotEmpty)
      SliverToBoxAdapter(
        child: PlayRow(tracks: tracks, source: source),
      ),
    SliverList.builder(
      itemCount: tracks.length,
      itemBuilder: (BuildContext context, int i) =>
          TrackTile(track: tracks[i], from: tracks, source: source),
    ),
    for (final Widget w in after) SliverToBoxAdapter(child: w),
    const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
  ],
);

/// A playlist made by the team.
class MusicPlaylistScreen extends StatelessWidget {
  const MusicPlaylistScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(AppLocalizations.of(context).musicPlaylists)),
      body: MusicCatalogView(
        builder: (BuildContext context, MusicCatalog catalog) {
          final TeamPlaylist? p = catalog.playlist(id);
          if (p == null) return const _NotFound();
          final List<Track> tracks = catalog.resolve(p.trackIds);
          final String title = p.title.resolve(locale);
          return _songList(
            tracks,
            source: title,
            head: _Head(
              cover: MusicCover(
                id: p.id,
                color: tracks.isEmpty
                    ? AppColors.maroon
                    : tracks.first.type.color,
                imageUrl: p.imageUrl,
                size: 104,
              ),
              title: title,
              subtitle: p.about?.resolve(locale),
            ),
          );
        },
      ),
    );
  }
}

enum MusicShelfKind { liked, recent, downloads }

/// Liked songs, recently played, or downloaded songs.
class MusicShelfScreen extends ConsumerWidget {
  const MusicShelfScreen({super.key, required this.kind});

  final MusicShelfKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MusicLibrary library = ref.watch(musicLibraryProvider);
    final (
      String title,
      String empty,
      IconData icon,
      Color color,
      List<String> ids,
    ) = switch (kind) {
      MusicShelfKind.liked => (
        l10n.musicLiked,
        l10n.musicLikedEmpty,
        Icons.favorite_rounded,
        AppColors.maroon,
        library.likedIds,
      ),
      MusicShelfKind.recent => (
        l10n.musicRecent,
        l10n.musicRecentEmpty,
        Icons.history_rounded,
        MusicType.raas.color,
        library.recentIds,
      ),
      MusicShelfKind.downloads => (
        l10n.musicDownloads,
        l10n.musicDownloadsEmpty,
        Icons.download_done_rounded,
        MusicType.halarda.color,
        ref.watch(musicDownloadsProvider).done.keys.toList().reversed.toList(),
      ),
    };
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(title)),
      body: MusicCatalogView(
        builder: (BuildContext context, MusicCatalog catalog) {
          final List<Track> tracks = catalog.resolve(ids);
          if (tracks.isEmpty) return Center(child: _Empty(empty, icon));
          return _songList(
            tracks,
            source: title,
            head: _Head(
              cover: _IconCover(icon, color),
              title: title,
              subtitle: l10n.musicStatSongs(tracks.length),
            ),
          );
        },
      ),
    );
  }
}

/// One of the user's own playlists: play, reorder, rename, delete.
class MyPlaylistScreen extends ConsumerWidget {
  const MyPlaylistScreen({super.key, required this.id});

  final String id;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    MyPlaylist p,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MusicLibraryController library = ref.read(
      musicLibraryProvider.notifier,
    );
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        content: Text(l10n.musicDeleteAsk(p.title)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.musicCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l10n.musicDeleteYes),
          ),
        ],
      ),
    );
    if (yes != true) return;
    if (context.mounted) context.pop();
    await library.deletePlaylist(p.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MyPlaylist? p = ref.watch(musicLibraryProvider).playlist(id);
    final MusicLibraryController library = ref.read(
      musicLibraryProvider.notifier,
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(p?.title ?? l10n.musicMyPlaylists),
        actions: <Widget>[
          if (p != null) ...<Widget>[
            IconButton(
              tooltip: l10n.musicRename,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final String? name = await askPlaylistName(
                  context,
                  initial: p.title,
                );
                if (name != null) await library.renamePlaylist(id, name);
              },
            ),
            IconButton(
              tooltip: l10n.musicDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _delete(context, ref, p),
            ),
          ],
        ],
      ),
      body: p == null
          ? const _NotFound()
          : MusicCatalogView(
              builder: (BuildContext context, MusicCatalog catalog) {
                final List<Track> tracks = catalog.resolve(p.trackIds);
                return CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: _Head(
                        cover: MusicCover(
                          id: p.id,
                          color: AppColors.maroon,
                          size: 96,
                        ),
                        title: p.title,
                        subtitle: l10n.musicStatSongs(tracks.length),
                      ),
                    ),
                    if (tracks.isEmpty)
                      SliverToBoxAdapter(
                        child: _Empty(
                          l10n.musicPlaylistEmpty,
                          Icons.playlist_add_rounded,
                        ),
                      )
                    else ...<Widget>[
                      SliverToBoxAdapter(
                        child: PlayRow(tracks: tracks, source: p.title),
                      ),
                      SliverReorderableList(
                        itemCount: tracks.length,
                        onReorderItem: (int from, int to) {
                          final List<String> rest = <String>[
                            for (final Track t in tracks) t.id,
                          ]..removeAt(from);
                          library.moveInPlaylist(
                            id,
                            tracks[from].id,
                            to < rest.length ? rest[to] : null,
                          );
                        },
                        itemBuilder: (BuildContext context, int i) =>
                            ReorderableDelayedDragStartListener(
                              key: ValueKey<String>(tracks[i].id),
                              index: i,
                              child: TrackTile(
                                track: tracks[i],
                                from: tracks,
                                source: p.title,
                                playlistId: id,
                                longPressMenu: false,
                              ),
                            ),
                      ),
                    ],
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.xxl),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

/// "My music": playlists, followed singers, and the liked, recent and
/// downloaded shelves.
class MusicLibraryScreen extends ConsumerWidget {
  const MusicLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MusicLibrary library = ref.watch(musicLibraryProvider);
    final int downloads = ref.watch(musicDownloadsProvider).done.length;

    Widget shelf(
      IconData icon,
      Color color,
      String title,
      int n,
      String name,
    ) => ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
      ),
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: color,
        child: Icon(icon, color: AppColors.warmWhite),
      ),
      title: Text(title, style: AppTextStyles.title),
      subtitle: Text(l10n.musicStatSongs(n)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(AppRoutes.musicShelf(name)),
    );

    Widget heading(String title, {String? action, VoidCallback? onAction}) =>
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.lg,
            AppSpacing.screenHorizontal,
            AppSpacing.xxs,
          ),
          child: GSSectionHeader(
            title: title,
            actionLabel: action,
            onAction: onAction,
          ),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.musicLibrary)),
      body: MusicCatalogView(
        builder: (BuildContext context, MusicCatalog catalog) {
          final List<Singer> singers = <Singer>[
            for (final String id in library.followedIds) ?catalog.singer(id),
          ];
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: <Widget>[
              shelf(
                Icons.favorite_rounded,
                AppColors.maroon,
                l10n.musicLiked,
                catalog.resolve(library.likedIds).length,
                'liked',
              ),
              shelf(
                Icons.history_rounded,
                MusicType.raas.color,
                l10n.musicRecent,
                catalog.resolve(library.recentIds).length,
                'recent',
              ),
              shelf(
                Icons.download_done_rounded,
                MusicType.halarda.color,
                l10n.musicDownloads,
                downloads,
                'downloads',
              ),
              heading(
                l10n.musicMyPlaylists,
                action: l10n.musicNewPlaylist,
                onAction: () async {
                  final String? id = await createPlaylistFlow(context, ref);
                  if (id != null && context.mounted) {
                    await context.push(AppRoutes.musicMyPlaylist(id));
                  }
                },
              ),
              if (library.playlists.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  child: Text(
                    l10n.musicNoPlaylists,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
              for (final MyPlaylist p in library.playlists)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  leading: MusicCover(
                    id: p.id,
                    color: AppColors.maroon,
                    size: 48,
                  ),
                  title: Text(
                    p.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title,
                  ),
                  subtitle: Text(
                    l10n.musicStatSongs(catalog.resolve(p.trackIds).length),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.musicMyPlaylist(p.id)),
                ),
              if (singers.isNotEmpty) heading(l10n.musicFollowedSingers),
              for (final Singer s in singers)
                _SingerTile(singer: s, songs: catalog.bySinger(s.id).length),
            ],
          );
        },
      ),
    );
  }
}

class _SingerTile extends StatelessWidget {
  const _SingerTile({required this.singer, required this.songs});

  final Singer singer;
  final int songs;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: 2,
      ),
      leading: MusicCover.singer(singer, size: 52),
      title: Text(
        singer.name.resolve(Localizations.localeOf(context)),
        style: AppTextStyles.title,
      ),
      subtitle: Text(
        <String>[
          if (singer.region != null) singer.region!.label(l10n),
          l10n.musicStatSongs(songs),
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(AppRoutes.musicSinger(singer.id)),
    );
  }
}

/// Every singer, with a box to find one by name.
class MusicSingersScreen extends StatefulWidget {
  const MusicSingersScreen({super.key});

  @override
  State<MusicSingersScreen> createState() => _MusicSingersScreenState();
}

class _MusicSingersScreenState extends State<MusicSingersScreen> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String q = _text.trim().toLowerCase();
    bool has(LocalizedText? t) =>
        t != null &&
        (t.gu.contains(q) || (t.en ?? '').toLowerCase().contains(q));
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.musicSingers)),
      body: MusicCatalogView(
        builder: (BuildContext context, MusicCatalog catalog) {
          final List<Singer> singers = <Singer>[
            for (final Singer s in sortSingers(catalog))
              if (q.isEmpty || has(s.name) || has(s.place)) s,
          ];
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                child: TextField(
                  onChanged: (String v) => setState(() => _text = v),
                  decoration: InputDecoration(
                    hintText: l10n.musicFilterFindSinger,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ),
              Expanded(
                child: singers.isEmpty
                    ? _Empty(l10n.musicNoMatch, Icons.person_search_outlined)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                        itemCount: singers.length,
                        itemBuilder: (BuildContext context, int i) =>
                            _SingerTile(
                              singer: singers[i],
                              songs: catalog.bySinger(singers[i].id).length,
                            ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A singer or group: who they are and all their songs.
class SingerScreen extends ConsumerWidget {
  const SingerScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final bool following = ref.watch(
      musicLibraryProvider.select(
        (MusicLibrary l) => l.followed.containsKey(id),
      ),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.musicFieldSinger)),
      body: MusicCatalogView(
        builder: (BuildContext context, MusicCatalog catalog) {
          final Singer? s = catalog.singer(id);
          if (s == null) return const _NotFound();
          final String name = s.name.resolve(locale);
          void toggle() =>
              ref.read(musicLibraryProvider.notifier).toggleFollow(id);
          return _songList(
            // Newest first, as on an artist page elsewhere.
            const MusicFilter(sort: MusicSort.newest)
                .apply(catalog.bySinger(id)),
            source: name,
            head: _Head(
              cover: MusicCover.singer(s, size: 112),
              title: name,
              subtitle: <String>[
                ?s.name.alternate(locale),
                if (s.isGroup) l10n.musicGroup,
                if (s.region != null) s.region!.label(l10n),
                ?s.place?.resolve(locale),
              ].join(' · '),
              action: following
                  ? FilledButton.icon(
                      onPressed: toggle,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.musicFollowing),
                    )
                  : OutlinedButton.icon(
                      onPressed: toggle,
                      icon: const Icon(Icons.person_add_alt_rounded),
                      label: Text(l10n.musicFollow),
                    ),
            ),
            after: <Widget>[
              if (s.about case final LocalizedText about)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.xl,
                    AppSpacing.screenHorizontal,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      GSSectionHeader(title: l10n.musicAboutSinger),
                      const SizedBox(height: AppSpacing.xs),
                      Text(about.resolve(locale), style: AppTextStyles.body),
                      if (s.references.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${l10n.musicFieldSources}: '
                          '${s.references.join(', ')}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
