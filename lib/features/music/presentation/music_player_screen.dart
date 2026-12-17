import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../application/music_player.dart';
import '../application/music_providers.dart';
import '../domain/music.dart';
import 'music_art.dart';
import 'music_widgets.dart';

const Color _ink = AppColors.warmWhite;
const Color _soft = AppColors.lightGold;

/// The full player: the turning mirror-work disc, controls, lyrics and
/// everything known about the song.
class MusicPlayerScreen extends ConsumerWidget {
  const MusicPlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MusicState music = ref.watch(musicPlayerProvider);
    final Track? track = music.track;
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (track == null) {
      // Closed from the notification while this page was open.
      return Scaffold(
        appBar: AppBar(title: Text(l10n.musicNowPlaying)),
        body: Center(child: Text(l10n.musicNotFound)),
      );
    }
    final Color cloth = track.type.color;
    final List<Track> similar =
        ref.watch(musicCatalogProvider).value?.similarTo(track) ??
        const <Track>[];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.darkMaroon,
        body: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.hero),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                cloth,
                Color.lerp(cloth, Colors.black, 0.5)!,
                Color.lerp(cloth, Colors.black, 0.72)!,
              ],
            ),
          ),
          child: SafeArea(
            child: GestureDetector(
              // Pull down on the top bar to close, as in other players.
              child: Column(
                children: <Widget>[
                  _TopBar(track: track, source: music.source),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      children: <Widget>[
                        if (!track.type.isDevotional) const GSToran(height: 24),
                        _Disc(music: music, track: track),
                        _Title(track: track),
                        if (music.failed) const _Failed(),
                        const _SeekBar(),
                        _Controls(music: music),
                        _Tools(music: music, track: track),
                        if (track.lyrics case final LocalizedText words)
                          _LyricsCard(words: words, cloth: cloth),
                        if (track.about case final LocalizedText about)
                          _Card(
                            title: l10n.musicMeaning,
                            child: Text(
                              about.resolve(Localizations.localeOf(context)),
                              style: AppTextStyles.body.copyWith(color: _ink),
                            ),
                          ),
                        _Card(
                          title: l10n.musicCredits,
                          child: TrackDetails(
                            track: track,
                            labelColor: _soft,
                            textColor: _ink,
                          ),
                        ),
                        if (track.culture.isNotEmpty)
                          _Card(
                            title: l10n.musicRelated,
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: <Widget>[
                                for (final FeaturedItem c in track.culture)
                                  ActionChip(
                                    label: Text(
                                      c.title.resolve(
                                        Localizations.localeOf(context),
                                      ),
                                    ),
                                    onPressed: () => context.push(
                                      AppRoutes.cultureItem(c.id),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        if (similar.isNotEmpty) _Similar(tracks: similar),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xl),
                          child: GSCraftBand(
                            pattern: track.type.pattern,
                            height: 18,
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
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.track, this.source});

  final Track track;
  final String? source;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    void close() => context.canPop()
        ? context.pop()
        : context.go(AppRoutes.music);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (DragEndDetails d) {
        if ((d.primaryVelocity ?? 0) > 250) close();
      },
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            color: _ink,
            iconSize: 32,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            onPressed: close,
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  l10n.musicNowPlaying,
                  style: AppTextStyles.caption.copyWith(color: _soft),
                ),
                if (source case final String s)
                  Text(
                    s,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: _ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.musicMenu(
              track.title.resolve(Localizations.localeOf(context)),
            ),
            color: _ink,
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => showTrackMenu(context, track),
          ),
        ],
      ),
    );
  }
}

class _Disc extends ConsumerWidget {
  const _Disc({required this.music, required this.track});

  final MusicState music;
  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int total = music.duration?.inMilliseconds ?? 0;
    // Rebuilt only when another lamp lights up.
    final int lamp = ref.watch(
      musicPositionProvider.select(
        (Duration d) => total <= 0 ? 0 : d.inMilliseconds * 48 ~/ total,
      ),
    );
    final Size screen = MediaQuery.sizeOf(context);
    final double size = (screen.width * 0.82)
        .clamp(180.0, screen.height * 0.42)
        .toDouble();
    final MusicPlayer player = ref.read(musicPlayerProvider.notifier);
    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails d) {
        final double v = d.primaryVelocity ?? 0;
        if (v < -250) player.next();
        if (v > 250) player.previous();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Center(
          child: MusicDisc(
            track: track,
            size: size,
            playing: music.playing && !music.loading,
            progress: lamp / 48,
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final String? other = track.title.alternate(locale);
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    track.title.resolve(locale),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.heritageH1.copyWith(color: _ink),
                  ),
                ),
                if (other != null)
                  Text(
                    other,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(color: _soft),
                  ),
                if (track.singers.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final FeaturedItem s in track.singers)
                        InkWell(
                          onTap: () => openMusicPage(
                            context,
                            AppRoutes.musicSinger(s.id),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              s.title.resolve(locale),
                              style: AppTextStyles.body.copyWith(
                                color: _soft,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                                decorationColor: _soft.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          LikeButton(track: track, color: AppColors.gold, size: 30),
        ],
      ),
    );
  }
}

class _Failed extends ConsumerWidget {
  const _Failed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.musicFailed,
              style: AppTextStyles.bodySmall.copyWith(color: _ink),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.gold),
            onPressed: ref.read(musicPlayerProvider.notifier).play,
            child: Text(l10n.musicRetry),
          ),
        ],
      ),
    );
  }
}

class _SeekBar extends ConsumerStatefulWidget {
  const _SeekBar();

  @override
  ConsumerState<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<_SeekBar> {
  /// Where the finger is; the song moves only when it lifts.
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final Duration total =
        ref.watch(musicPlayerProvider.select((MusicState s) => s.duration)) ??
        Duration.zero;
    final double max = total.inMilliseconds.toDouble();
    final double at =
        _drag ??
        ref
            .watch(musicPositionProvider)
            .inMilliseconds
            .toDouble()
            .clamp(0, max);
    final TextStyle time = AppTextStyles.caption.copyWith(color: _soft);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Column(
        children: <Widget>[
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppColors.gold,
              inactiveTrackColor: _ink.withValues(alpha: 0.22),
              thumbColor: AppColors.gold,
              overlayColor: AppColors.gold.withValues(alpha: 0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: at,
              max: max <= 0 ? 1 : max,
              semanticFormatterCallback: (double v) =>
                  musicClock(Duration(milliseconds: v.round())),
              onChanged: max <= 0
                  ? null
                  : (double v) => setState(() => _drag = v),
              onChangeEnd: (double v) {
                ref
                    .read(musicPlayerProvider.notifier)
                    .seek(Duration(milliseconds: v.round()));
                setState(() => _drag = null);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  musicClock(Duration(milliseconds: at.round())),
                  style: time,
                ),
                Text(max <= 0 ? '–:––' : musicClock(total), style: time),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.music});

  final MusicState music;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MusicPlayer player = ref.read(musicPlayerProvider.notifier);
    final bool repeating = music.repeat != MusicRepeat.off;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          IconButton(
            tooltip: music.shuffle ? l10n.musicShuffleOn : l10n.musicShuffleOff,
            isSelected: music.shuffle,
            color: _ink,
            selectedIcon: const _On(Icons.shuffle_rounded),
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: player.toggleShuffle,
          ),
          IconButton(
            tooltip: l10n.musicPrevious,
            color: _ink,
            iconSize: 42,
            icon: const Icon(Icons.skip_previous_rounded),
            onPressed: player.previous,
          ),
          SizedBox.square(
            dimension: 76,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (music.loading)
                  const Positioned.fill(
                    child: CircularProgressIndicator(
                      color: AppColors.gold,
                      strokeWidth: 3,
                    ),
                  ),
                IconButton.filled(
                  tooltip: music.playing ? l10n.musicPause : l10n.musicPlay,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.darkMaroon,
                    fixedSize: const Size.square(66),
                  ),
                  iconSize: 40,
                  icon: Icon(
                    music.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  onPressed: player.toggle,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.musicNext,
            color: _ink,
            disabledColor: _ink.withValues(alpha: 0.35),
            iconSize: 42,
            icon: const Icon(Icons.skip_next_rounded),
            onPressed: music.hasNext ? player.next : null,
          ),
          IconButton(
            tooltip: switch (music.repeat) {
              MusicRepeat.off => l10n.musicRepeatOff,
              MusicRepeat.all => l10n.musicRepeatAll,
              MusicRepeat.one => l10n.musicRepeatOne,
            },
            isSelected: repeating,
            color: _ink,
            selectedIcon: _On(
              music.repeat == MusicRepeat.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
            ),
            icon: const Icon(Icons.repeat_rounded),
            onPressed: player.nextRepeat,
          ),
        ],
      ),
    );
  }
}

/// A switched-on control: gold with a dot, so colour isn't the only sign.
class _On extends StatelessWidget {
  const _On(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Icon(icon, color: AppColors.gold),
      Container(
        width: 5,
        height: 5,
        decoration: const BoxDecoration(
          color: AppColors.gold,
          shape: BoxShape.circle,
        ),
      ),
    ],
  );
}

/// Speed, sleep timer, queue and sharing.
class _Tools extends ConsumerWidget {
  const _Tools({required this.music, required this.track});

  final MusicState music;
  final Track track;

  static String speedLabel(double s) =>
      '${s == s.roundToDouble() ? s.toInt() : s}×';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Tool(
            icon: Icons.speed_rounded,
            label: music.speed == 1 ? l10n.musicSpeed : speedLabel(music.speed),
            on: music.speed != 1,
            onTap: () => _showSpeed(context),
          ),
          _Tool(
            icon: Icons.bedtime_outlined,
            label: l10n.musicSleep,
            on: music.sleepOn,
            onTap: () => _showSleep(context),
          ),
          _Tool(
            icon: Icons.queue_music_rounded,
            label: l10n.musicQueue,
            onTap: () => showMusicQueue(context),
          ),
          _Tool(
            icon: Icons.playlist_add_rounded,
            label: l10n.musicAddPlaylist,
            onTap: () => showAddToPlaylist(context, track),
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.on = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final Color c = on ? AppColors.gold : _ink;
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: InkWell(
          borderRadius: AppRadius.buttonBorder,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.xs,
              horizontal: 2,
            ),
            child: Column(
              children: <Widget>[
                Icon(icon, color: c, size: 24),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(color: c),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showSpeed(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  builder: (BuildContext _) => Consumer(
    builder: (BuildContext context, WidgetRef ref, Widget? _) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final double now = ref.watch(musicPlayerProvider).speed;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.musicSpeed, style: AppTextStyles.heritageH3),
              Text(
                l10n.musicSpeedNote,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                children: <Widget>[
                  for (final double s in MusicPlayer.speeds)
                    ChoiceChip(
                      label: Text(_Tools.speedLabel(s)),
                      selected: s == now,
                      onSelected: (_) =>
                          ref.read(musicPlayerProvider.notifier).setSpeed(s),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  ),
);

void _showSleep(BuildContext page) => showModalBottomSheet<void>(
  context: page,
  isScrollControlled: true,
  builder: (BuildContext _) => Consumer(
    builder: (BuildContext context, WidgetRef ref, Widget? _) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final MusicState music = ref.watch(musicPlayerProvider);
      final MusicPlayer player = ref.read(musicPlayerProvider.notifier);
      void choose(VoidCallback act, [String? message]) {
        act();
        Navigator.of(context).pop();
        if (message != null) showMusicMessage(page, message);
      }

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(l10n.musicSleep, style: AppTextStyles.heritageH3),
              ),
              for (final int n in const <int>[15, 30, 45, 60])
                ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: Text(l10n.musicSleepMinutes(n)),
                  onTap: () => choose(
                    () => player.sleepIn(Duration(minutes: n)),
                    l10n.musicSleepSet(n),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.music_note_rounded),
                title: Text(l10n.musicSleepSong),
                selected: music.sleepAfterSong,
                onTap: () =>
                    choose(player.sleepAfterSong, l10n.musicSleepSongSet),
              ),
              if (music.sleepOn)
                ListTile(
                  leading: const Icon(Icons.timer_off_outlined),
                  title: Text(l10n.musicSleepOff),
                  onTap: () => choose(player.cancelSleep),
                ),
            ],
          ),
        ),
      );
    },
  ),
);

/// What plays next. Drag to reorder, swipe or tap the cross to take out.
void showMusicQueue(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (BuildContext _) => Consumer(
    builder: (BuildContext context, WidgetRef ref, Widget? _) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final Locale locale = Localizations.localeOf(context);
      final MusicState music = ref.watch(musicPlayerProvider);
      final MusicPlayer player = ref.read(musicPlayerProvider.notifier);
      final Track? now = music.track;
      final int first = music.index + 1;
      final List<QueueEntry> rest = music.queue.skip(first).toList();
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (now != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    MusicCover.track(now, size: 52),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.musicNowPlaying,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          ),
                          Text(
                            now.title.resolve(locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.title.copyWith(
                              color: AppColors.maroon,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PlayingBars(playing: music.playing),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(l10n.musicQueue, style: AppTextStyles.heritageH3),
            ),
            if (rest.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  l10n.musicQueueEmpty,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              )
            else
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: rest.length,
                  onReorderItem: (int from, int to) =>
                      player.move(first + from, first + to),
                  itemBuilder: (BuildContext context, int i) {
                    final QueueEntry e = rest[i];
                    final String title = e.track.title.resolve(locale);
                    return ListTile(
                      key: ValueKey<int>(e.key),
                      leading: MusicCover.track(e.track, size: 44),
                      title: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        e.track.subtitle(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => player.jumpTo(first + i),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            tooltip: l10n.musicQueueRemove,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => player.removeAt(first + i),
                          ),
                          ReorderableDragStartListener(
                            index: i,
                            child: const Icon(Icons.drag_handle_rounded),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      );
    },
  ),
);

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.color});

  final String title;
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.md,
      0,
    ),
    decoration: BoxDecoration(
      color: color ?? Colors.white.withValues(alpha: 0.09),
      borderRadius: AppRadius.cardBorder,
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
    ),
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const GSKairi(size: 16),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: AppTextStyles.heritageH3.copyWith(color: _ink),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    ),
  );
}

/// A few lines of the song, following along when the words are timed.
class _LyricsCard extends ConsumerWidget {
  const _LyricsCard({required this.words, required this.cloth});

  final LocalizedText words;
  final Color cloth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<LyricLine> lines = parseLyrics(
      words.resolve(Localizations.localeOf(context)),
    );
    final int now = ref.watch(
      musicPositionProvider.select((Duration d) => lyricIndexAt(lines, d)),
    );
    const int shown = 5;
    final int from = (now - 1).clamp(
      0,
      (lines.length - shown).clamp(0, lines.length),
    );
    return _Card(
      title: l10n.musicLyrics,
      color: Color.lerp(cloth, Colors.black, 0.18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = from; i < from + shown && i < lines.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                lines[i].text,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: now < 0 || i == now
                      ? _ink
                      : _ink.withValues(alpha: 0.6),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: _ink,
              side: const BorderSide(color: AppColors.gold),
            ),
            onPressed: () => showLyrics(context, lines, cloth),
            icon: const Icon(Icons.lyrics_outlined),
            label: Text(l10n.musicLyricsOpen),
          ),
        ],
      ),
    );
  }
}

/// All the words. Timed lyrics scroll with the song, and tapping a line
/// jumps to it.
void showLyrics(BuildContext context, List<LyricLine> lines, Color cloth) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Color.lerp(cloth, Colors.black, 0.35),
      builder: (BuildContext _) => _LyricsSheet(lines: lines),
    );

class _LyricsSheet extends ConsumerStatefulWidget {
  const _LyricsSheet({required this.lines});

  final List<LyricLine> lines;

  @override
  ConsumerState<_LyricsSheet> createState() => _LyricsSheetState();
}

class _LyricsSheetState extends ConsumerState<_LyricsSheet> {
  late final List<GlobalKey> _keys = <GlobalKey>[
    for (int i = 0; i < widget.lines.length; i++) GlobalKey(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _follow(lyricIndexAt(widget.lines, ref.read(musicPositionProvider))),
    );
  }

  void _follow(int line) {
    if (!mounted || line < 0) return;
    final BuildContext? c = _keys[line].currentContext;
    if (c == null) return;
    Scrollable.ensureVisible(
      c,
      alignment: 0.35,
      duration: AppMotion.resolve(context, AppMotion.hero),
      curve: AppMotion.curve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<LyricLine> lines = widget.lines;
    final bool timed = lines.isNotEmpty && lines.first.at != null;
    int at(Duration d) => lyricIndexAt(lines, d);
    final int now = ref.watch(musicPositionProvider.select(at));
    ref.listen<int>(
      musicPositionProvider.select(at),
      (int? _, int line) => _follow(line),
    );
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.88,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.x5l,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.musicLyrics,
              style: AppTextStyles.heritageH2.copyWith(color: _ink),
            ),
            if (timed)
              Text(
                l10n.musicLyricsSync,
                style: AppTextStyles.caption.copyWith(color: _soft),
              ),
            const SizedBox(height: AppSpacing.md),
            for (final (int i, LyricLine line) in lines.indexed)
              InkWell(
                key: _keys[i],
                onTap: line.at == null
                    ? null
                    : () =>
                          ref.read(musicPlayerProvider.notifier).seek(line.at!),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      line.text,
                      style: AppTextStyles.h3.copyWith(
                        height: 1.5,
                        color: !timed || i == now
                            ? _ink
                            : _ink.withValues(alpha: 0.6),
                      ),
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

class _Similar extends ConsumerWidget {
  const _Similar({required this.tracks});

  final List<Track> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return _Card(
      title: l10n.musicSimilar,
      child: Column(
        children: <Widget>[
          for (final Track t in tracks.take(5))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: MusicCover.track(t, size: 46),
              title: Text(
                t.title.resolve(locale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  color: _ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                t.subtitle(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(color: _soft),
              ),
              trailing: IconButton(
                tooltip: l10n.musicAddQueue,
                color: _ink,
                icon: const Icon(Icons.add_rounded),
                onPressed: () {
                  ref.read(musicPlayerProvider.notifier).addToQueue(t);
                  showMusicMessage(context, l10n.musicQueued);
                },
              ),
              onTap: () => ref
                  .read(musicPlayerProvider.notifier)
                  .playAll(
                    tracks,
                    start: tracks.indexOf(t),
                    source: l10n.musicSimilar,
                  ),
            ),
        ],
      ),
    );
  }
}
