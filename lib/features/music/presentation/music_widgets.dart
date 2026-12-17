import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../audio/application/audio_controller.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/music_downloads.dart';
import '../application/music_library.dart';
import '../application/music_player.dart';
import '../application/music_providers.dart';
import '../domain/music.dart';
import 'music_art.dart';

/// 3:07, or 1:02:09.
String musicClock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final int s = d.inSeconds % 60;
  final int m = d.inMinutes % 60;
  return d.inHours > 0 ? '${d.inHours}:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

extension TrackText on Track {
  String singerNames(Locale locale) =>
      singers.map((FeaturedItem s) => s.title.resolve(locale)).join(', ');

  /// "Singer · Garba · 1998", leaving out what isn't known.
  String subtitle(BuildContext context) {
    final String names = singerNames(Localizations.localeOf(context));
    return <String>[
      if (names.isNotEmpty) names,
      type.label(AppLocalizations.of(context)),
      if (releaseYear ?? recordingYear case final int y) '$y',
    ].join(' · ');
  }
}

/// Opens a music page. The player covers the tabs, so from there the page
/// opens inside Explore instead of on top of the player.
void openMusicPage(BuildContext context, String route) {
  final GoRouter router = GoRouter.of(context);
  final bool fromPlayer =
      router.routerDelegate.currentConfiguration.last.matchedLocation ==
      AppRoutes.musicPlayer;
  fromPlayer ? router.go(route) : router.push(route);
}

void showMusicMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Loads the catalogue, then builds the page; handles waiting and failure.
class MusicCatalogView extends ConsumerWidget {
  const MusicCatalogView({super.key, required this.builder});

  final Widget Function(BuildContext context, MusicCatalog catalog) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<MusicCatalog> async = ref.watch(musicCatalogProvider);
    final MusicCatalog? catalog = async.value;
    if (catalog != null) return builder(context, catalog);
    if (async.hasError) {
      return Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(musicCatalogProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    }
    return Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
  }
}

class LikeButton extends ConsumerWidget {
  const LikeButton({super.key, required this.track, this.color, this.size});

  final Track track;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool liked = ref.watch(
      musicLibraryProvider.select(
        (MusicLibrary l) => l.liked.containsKey(track.id),
      ),
    );
    return GSMirrorShine(
      active: liked,
      child: IconButton(
        tooltip: liked ? l10n.musicUnlike : l10n.musicLike,
        isSelected: liked,
        iconSize: size,
        icon: Icon(
          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: color ?? (liked ? AppColors.maroon : AppColors.mutedBrown),
        ),
        onPressed: () =>
            ref.read(musicLibraryProvider.notifier).toggleLike(track.id),
      ),
    );
  }
}

/// One song in a list. Tapping plays [from] starting at this song.
class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.from,
    this.source,
    this.playlistId,
    this.trailing,
  });

  final Track track;
  final List<Track> from;
  final String? source;

  /// The user's own playlist this row is in, to offer removing it.
  final String? playlistId;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = track.title.resolve(Localizations.localeOf(context));
    final (bool current, bool playing) = ref.watch(
      musicPlayerProvider.select((MusicState s) {
        final bool me = s.track?.id == track.id;
        return (me, me && s.playing);
      }),
    );
    final bool saved = ref.watch(
      musicDownloadsProvider.select((MusicDownloadState d) => d.has(track.id)),
    );
    return Material(
      color: current ? AppColors.lightMaroon : Colors.transparent,
      child: InkWell(
        onTap: () => ref
            .read(musicPlayerProvider.notifier)
            .toggleTrack(track, from, source: source),
        onLongPress: () =>
            showTrackMenu(context, track, playlistId: playlistId),
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.screenHorizontal,
            top: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              MusicCover.track(track, size: 52),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  button: true,
                  hint: playing ? l10n.musicPause : l10n.musicPlay,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: current
                              ? AppColors.maroon
                              : AppColors.deepBrown,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: <Widget>[
                          if (saved) ...<Widget>[
                            Icon(
                              Icons.download_done_rounded,
                              size: 14,
                              color: AppColors.green,
                              semanticLabel: l10n.musicDownloaded,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              track.subtitle(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (current)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.xs),
                  child: PlayingBars(playing: playing),
                )
              else if (track.duration case final Duration d)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.xs),
                  child: Text(
                    musicClock(d),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
              trailing ??
                  IconButton(
                    tooltip: l10n.musicMenu(title),
                    icon: const Icon(Icons.more_vert_rounded),
                    color: AppColors.mutedBrown,
                    onPressed: () =>
                        showTrackMenu(context, track, playlistId: playlistId),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Everything that can be done with a song.
Future<void> showTrackMenu(
  BuildContext page,
  Track track, {
  String? playlistId,
}) => showModalBottomSheet<void>(
  context: page,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (BuildContext sheet) =>
      _TrackMenu(page: page, track: track, playlistId: playlistId),
);

class _TrackMenu extends ConsumerWidget {
  const _TrackMenu({required this.page, required this.track, this.playlistId});

  /// The page the menu was opened from; it outlives the menu.
  final BuildContext page;
  final Track track;
  final String? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final MusicDownloadState downloads = ref.watch(musicDownloadsProvider);
    final bool liked = ref
        .watch(musicLibraryProvider)
        .liked
        .containsKey(track.id);

    void message(String text) {
      if (page.mounted) showMusicMessage(page, text);
    }

    Widget item(IconData icon, String text, VoidCallback act) => ListTile(
      leading: Icon(icon, color: AppColors.maroon),
      title: Text(text, style: AppTextStyles.body),
      onTap: () {
        Navigator.of(context).pop();
        act();
      },
    );

    final MusicPlayer player = ref.read(musicPlayerProvider.notifier);
    final MusicDownloads files = ref.read(musicDownloadsProvider.notifier);
    final MusicLibraryController library = ref.read(
      musicLibraryProvider.notifier,
    );

    Future<void> download() async {
      message(l10n.musicDownloading);
      final bool ok = await files.download(track);
      message(ok ? l10n.musicDownloaded : l10n.musicDownloadFailed);
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: <Widget>[
                  MusicCover.track(track, size: 56),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          track.title.resolve(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.title,
                        ),
                        Text(
                          track.subtitle(context),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
            const Divider(height: 1),
            item(
              liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              liked ? l10n.musicUnlike : l10n.musicLike,
              () => library.toggleLike(track.id),
            ),
            item(Icons.playlist_play_rounded, l10n.musicPlayNext, () {
              player.playNext(track);
              message(l10n.musicQueued);
            }),
            item(Icons.queue_music_rounded, l10n.musicAddQueue, () {
              player.addToQueue(track);
              message(l10n.musicQueued);
            }),
            item(
              Icons.playlist_add_rounded,
              l10n.musicAddPlaylist,
              () => showAddToPlaylist(page, track),
            ),
            if (playlistId case final String id)
              item(
                Icons.playlist_remove_rounded,
                l10n.musicRemovePlaylist,
                () => library.removeFromPlaylist(id, track.id),
              ),
            if (downloads.has(track.id))
              item(
                Icons.download_done_rounded,
                l10n.musicDownloadRemove,
                () => files.remove(track),
              )
            else if (track.downloadable)
              downloads.progress.containsKey(track.id)
                  ? ListTile(
                      leading: SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          value: downloads.progress[track.id],
                        ),
                      ),
                      title: Text(
                        l10n.musicDownloading,
                        style: AppTextStyles.body,
                      ),
                    )
                  : item(
                      Icons.download_rounded,
                      l10n.musicDownload,
                      download,
                    ),
            for (final FeaturedItem s in track.singers)
              item(
                Icons.person_outline_rounded,
                l10n.musicGoSinger(s.title.resolve(locale)),
                () {
                  if (page.mounted) {
                    openMusicPage(page, AppRoutes.musicSinger(s.id));
                  }
                },
              ),
            item(
              Icons.info_outline_rounded,
              l10n.musicCredits,
              () => showTrackDetails(page, track),
            ),
            item(
              Icons.share_outlined,
              l10n.musicShare,
              () => shareTrack(page, track),
            ),
          ],
        ),
      ),
    );
  }
}

void shareTrack(BuildContext context, Track track) {
  if (!context.mounted) return;
  final Locale locale = Localizations.localeOf(context);
  final String names = track.singerNames(locale);
  shareContent(
    context,
    subject: track.title.resolve(locale),
    text: buildShareText(
      context,
      title: track.title,
      subtitle: track.place,
      excerpt: names.isEmpty
          ? null
          : LocalizedText(
              gu: AppLocalizations.of(context).musicShareSinger(names),
            ),
    ),
  );
}

/// The full record of a song, as checked by the team.
Future<void> showTrackDetails(BuildContext context, Track track) async {
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (BuildContext sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                track.title.resolve(Localizations.localeOf(sheet)),
                style: AppTextStyles.heritageH2,
              ),
              const SizedBox(height: AppSpacing.sm),
              TrackDetails(track: track),
              if (track.about case final LocalizedText about) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppLocalizations.of(sheet).musicMeaning,
                  style: AppTextStyles.heritageH3,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  about.resolve(Localizations.localeOf(sheet)),
                  style: AppTextStyles.body,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// The details table. Only what is known is listed.
class TrackDetails extends StatelessWidget {
  const TrackDetails({
    super.key,
    required this.track,
    this.labelColor = AppColors.mutedBrown,
    this.textColor = AppColors.deepBrown,
  });

  final Track track;
  final Color labelColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    String? t(LocalizedText? v) => v?.resolve(locale);
    final String names = track.singerNames(locale);
    final String origin = <String>[
      if (track.traditional) l10n.musicTraditional,
      if (track.live) l10n.musicLive,
    ].join(' · ');
    final List<(String, String?)> rows = <(String, String?)>[
      (l10n.musicFieldSinger, names.isEmpty ? null : names),
      (l10n.musicFieldType, track.type.label(l10n)),
      (l10n.musicFieldKind, origin.isEmpty ? null : origin),
      (l10n.musicFieldRegion, track.region?.label(l10n)),
      (l10n.musicFieldPlace, t(track.place)),
      (l10n.musicFieldOccasion, track.occasion?.label(l10n)),
      (l10n.musicFieldReleased, track.releaseYear?.toString()),
      (l10n.musicFieldRecorded, track.recordingYear?.toString()),
      (l10n.musicFieldAlbum, t(track.album)),
      (l10n.musicFieldLyricist, t(track.lyricist)),
      (l10n.musicFieldComposer, t(track.composer)),
      (
        l10n.musicFieldInstruments,
        track.instruments.isEmpty
            ? null
            : track.instruments
                  .map((LocalizedText i) => i.resolve(locale))
                  .join(', '),
      ),
      (l10n.musicFieldLanguage, t(track.language)),
      (
        l10n.musicFieldLength,
        track.duration == null ? null : musicClock(track.duration!),
      ),
      (l10n.musicFieldRights, track.rightsNote),
      (
        l10n.musicFieldSources,
        track.references.isEmpty ? null : track.references.join('\n'),
      ),
    ];
    return Column(
      children: <Widget>[
        for (final (String label, String? value) in rows)
          if (value != null)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 112,
                      child: Text(
                        label,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: labelColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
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

/// Asks for a playlist name. Returns null when cancelled.
Future<String?> askPlaylistName(BuildContext context, {String? initial}) =>
    showDialog<String>(
      context: context,
      builder: (BuildContext _) => _NameDialog(initial: initial),
    );

class _NameDialog extends StatefulWidget {
  const _NameDialog({this.initial});

  final String? initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final String v = _name.text.trim();
    if (v.isNotEmpty) Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool rename = widget.initial != null;
    return AlertDialog(
      title: Text(rename ? l10n.musicRename : l10n.musicNewPlaylist),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 60,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _done(),
        decoration: InputDecoration(
          labelText: l10n.musicPlaylistName,
          hintText: l10n.musicPlaylistNameHint,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.musicCancel),
        ),
        FilledButton(
          onPressed: _name.text.trim().isEmpty ? null : _done,
          child: Text(rename ? l10n.musicSave : l10n.musicCreate),
        ),
      ],
    );
  }
}

/// Makes a playlist, optionally with a first song. Returns its id.
Future<String?> createPlaylistFlow(
  BuildContext context,
  WidgetRef ref, {
  Track? track,
}) async {
  final MusicLibraryController library = ref.read(
    musicLibraryProvider.notifier,
  );
  final String? name = await askPlaylistName(context);
  if (name == null) return null;
  final String? id = await library.createPlaylist(
    name,
    trackIds: <String>[?track?.id],
  );
  if (!context.mounted) return id;
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (id == null) {
    showMusicMessage(context, l10n.musicPlaylistLimit);
  } else if (track != null) {
    showMusicMessage(context, l10n.musicAddedTo(name));
  }
  return id;
}

Future<void> showAddToPlaylist(BuildContext page, Track track) async {
  if (!page.mounted) return;
  await showModalBottomSheet<void>(
    context: page,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (BuildContext sheet) => Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? _) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        final List<MyPlaylist> lists = ref.watch(musicLibraryProvider).playlists;

        Future<void> add(MyPlaylist p) async {
          final AddToPlaylistResult r = await ref
              .read(musicLibraryProvider.notifier)
              .addToPlaylist(p.id, track.id);
          if (context.mounted) Navigator.of(context).pop();
          if (!page.mounted) return;
          showMusicMessage(page, switch (r) {
            AddToPlaylistResult.added => l10n.musicAddedTo(p.title),
            AddToPlaylistResult.alreadyThere => l10n.musicAlreadyIn(p.title),
            AddToPlaylistResult.full => l10n.musicPlaylistFull,
          });
        }

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: ListView(
              shrinkWrap: true,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    l10n.musicAddPlaylist,
                    style: AppTextStyles.heritageH3,
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppColors.maroon,
                  ),
                  title: Text(l10n.musicNewPlaylist),
                  onTap: () async {
                    final String? id = await createPlaylistFlow(
                      context,
                      ref,
                      track: track,
                    );
                    if (id != null && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                for (final MyPlaylist p in lists)
                  ListTile(
                    leading: MusicCover(
                      id: p.id,
                      color: AppColors.maroon,
                      size: 40,
                    ),
                    title: Text(
                      p.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(l10n.musicStatSongs(p.trackIds.length)),
                    onTap: () => add(p),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Above the tab bar while a song is loaded. Tap to open the player; swipe
/// sideways to change song. Gives way to the read-aloud player.
class MusicMiniPlayer extends ConsumerWidget {
  const MusicMiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MusicState music = ref.watch(musicPlayerProvider);
    final Track? track = music.track;
    if (track == null || ref.watch(audioProvider).isActive) {
      return const SizedBox.shrink();
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final MusicPlayer player = ref.read(musicPlayerProvider.notifier);
    final String names = track.singerNames(locale);

    return Material(
      color: track.type.color,
      child: GestureDetector(
        onHorizontalDragEnd: (DragEndDetails d) {
          final double v = d.primaryVelocity ?? 0;
          if (v < -250) player.next();
          if (v > 250) player.previous();
        },
        child: InkWell(
          onTap: () => context.push(AppRoutes.musicPlayer),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 6, 0, 6),
                child: Row(
                  children: <Widget>[
                    MusicDisc(track: track, size: 44, playing: music.playing),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Semantics(
                        hint: l10n.musicOpenPlayer,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              track.title.resolve(locale),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.warmWhite,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (music.failed || names.isNotEmpty)
                              Text(
                                music.failed ? l10n.musicFailed : names,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.lightGold,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: music.playing ? l10n.musicPause : l10n.musicPlay,
                      color: AppColors.warmWhite,
                      iconSize: 30,
                      icon: Icon(
                        music.playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      onPressed: player.toggle,
                    ),
                    if (music.hasNext)
                      IconButton(
                        tooltip: l10n.musicNext,
                        color: AppColors.warmWhite,
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: player.next,
                      ),
                    IconButton(
                      tooltip: l10n.musicClose,
                      color: AppColors.lightGold,
                      iconSize: 20,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: player.close,
                    ),
                  ],
                ),
              ),
              _MiniProgress(loading: music.loading, total: music.duration),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniProgress extends ConsumerWidget {
  const _MiniProgress({required this.loading, required this.total});

  final bool loading;
  final Duration? total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Duration at = ref.watch(musicPositionProvider);
    final int ms = total?.inMilliseconds ?? 0;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: loading && !MediaQuery.disableAnimationsOf(context)
            ? null
            : ms <= 0
            ? 0
            : (at.inMilliseconds / ms).clamp(0, 1),
        minHeight: 2,
        color: AppColors.gold,
        backgroundColor: AppColors.warmWhite.withValues(alpha: 0.2),
      ),
    );
  }
}
