import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../core/widgets/video/gs_youtube_player.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/dance_info.dart';
import '../../../models/festival_event.dart';
import '../../../models/localized_text.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../music/domain/music.dart';
import '../../music/presentation/music_widgets.dart';
import '../application/dance_progress.dart';
import '../application/dance_providers.dart';
import '../domain/dance.dart';
import 'dance_picture.dart';
import 'dance_presentation.dart';
import 'dance_widgets.dart';

Widget _heading(String text) =>
    Semantics(header: true, child: Text(text, style: AppTextStyles.heritageH3));

/// Who, how, when and where at a glance; null when nothing is filled in.
Widget? danceFacts(BuildContext context, CultureItem item) {
  final DanceInfo d = item.dance!;
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<(IconData, String, String)> facts = <(IconData, String, String)>[
    if (d.dancedBy case final DancedBy v)
      (Icons.people_alt_outlined, l10n.danceFactWho, v.label(l10n)),
    if (d.formation case final DanceFormation v)
      (v.icon, l10n.danceFactForm, v.label(l10n)),
    if (d.hands case final DanceHands v)
      (Icons.front_hand_outlined, l10n.danceFactHands, v.label(l10n)),
    if (d.pace case final DancePace v)
      (Icons.speed_rounded, l10n.danceFactPace, v.label(l10n)),
    if (d.region case final v?)
      (Icons.map_outlined, l10n.danceFactRegion, v.label(l10n)),
    if (d.community case final LocalizedText v)
      (Icons.diversity_3_outlined, l10n.danceFactCommunity, v.resolve(locale)),
    if (d.whenDanced case final LocalizedText v)
      (Icons.event_outlined, l10n.danceFactWhen, v.resolve(locale)),
  ];
  return facts.isEmpty ? null : _Facts(facts: facts);
}

/// How it is danced: taal, steps, dress and instruments. Anything the team
/// hasn't filled in is left out.
List<Widget> danceSections(CultureItem item) {
  final DanceInfo d = item.dance!;
  return <Widget>[
    if (d.beats != null) _Taal(item: item),
    if (d.steps.isNotEmpty) _Steps(steps: d.steps),
    if (d.womenWear != null || d.menWear != null) _Wear(info: d),
    if (d.instruments.isNotEmpty) _Instruments(names: d.instruments),
  ];
}

class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<(IconData, String, String)> facts;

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
                for (final (IconData icon, String name, String value) in facts)
                  Container(
                    // Long answers get the full width.
                    width: value.length > 26 ? c.maxWidth : w,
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
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The taal as a row of lamps, a mirror on each clapped beat.
class _Taal extends StatelessWidget {
  const _Taal({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DanceInfo d = item.dance!;
    final String? name = d.taalName?.resolve(Localizations.localeOf(context));
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF1B2347), Color(0xFF42234A)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              name == null
                  ? l10n.danceTaalTitle
                  : '${l10n.danceTaalTitle}: $name',
              style: AppTextStyles.heritageH3.copyWith(
                color: AppColors.warmWhite,
              ),
            ),
          ),
          Text(
            l10n.danceTaalBeats(d.beats!),
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightGold),
          ),
          const SizedBox(height: AppSpacing.sm),
          ExcludeSemantics(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int b = 1; b <= d.beats!; b++)
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: d.clapBeats.contains(b)
                          ? MotifColors.haldi
                          : Colors.white.withValues(alpha: 0.1),
                      border: Border.all(
                        color: MotifColors.haldi.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Text(
                      '$b',
                      textScaler: TextScaler.noScaling,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: d.clapBeats.contains(b)
                            ? AppColors.deepBrown
                            : AppColors.warmWhite,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: MotifColors.haldi,
              foregroundColor: AppColors.deepBrown,
            ),
            onPressed: () => context.push(AppRoutes.dancePractice(item.id)),
            icon: const Icon(Icons.graphic_eq_rounded),
            label: Text(l10n.dancePractiseThis),
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.steps});

  final List<LocalizedText> steps;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.danceStepsTitle),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.danceStepsNote,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (int i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 34,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.maroon,
                        ),
                        child: Text(
                          '${i + 1}',
                          textScaler: TextScaler.noScaling,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.warmWhite,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: AppColors.gold.withValues(alpha: 0.6),
                          ),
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
                    child: Text(
                      steps[i].resolve(locale),
                      style: AppTextStyles.bodyLarge,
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

class _Wear extends StatelessWidget {
  const _Wear({required this.info});

  final DanceInfo info;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    Widget row(String who, LocalizedText text, Color colour) => Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        border: Border(left: BorderSide(color: colour, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            who,
            style: AppTextStyles.caption.copyWith(
              color: colour,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(text.resolve(locale), style: AppTextStyles.body),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(l10n.danceWearTitle),
        if (info.womenWear case final LocalizedText t)
          row(l10n.danceByWomen, t, MotifColors.kumkum),
        if (info.menWear case final LocalizedText t)
          row(l10n.danceByMen, t, MotifColors.peacock),
      ],
    );
  }
}

class _Instruments extends StatelessWidget {
  const _Instruments({required this.names});

  final List<LocalizedText> names;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _heading(AppLocalizations.of(context).danceInstrumentsTitle),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final LocalizedText n in names)
              Chip(
                avatar: const GSAbhla(size: 14),
                label: Text(n.resolve(locale)),
                backgroundColor: AppColors.lightGold,
                side: const BorderSide(color: AppColors.border),
              ),
          ],
        ),
      ],
    );
  }
}

/// Songs and festivals the team linked to this dance; nothing until there
/// are some.
class DanceLinks extends ConsumerWidget {
  const DanceLinks({super.key, required this.danceId});

  final String danceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Track> songs =
        ref.watch(songsOfDanceProvider(danceId)).value ?? const <Track>[];
    final List<FestivalEvent> events =
        ref.watch(eventsOfDanceProvider(danceId)).value ??
        const <FestivalEvent>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (songs.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          _heading(l10n.danceSongsTitle),
          for (final Track t in songs.take(6))
            TrackTile(track: t, from: songs, source: l10n.danceSongsTitle),
        ],
        if (events.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xxl),
          _heading(l10n.danceEventsTitle),
          for (final FestivalEvent e in events.take(4))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: DanceEventTile(event: e),
            ),
        ],
      ],
    );
  }
}

/// Other dances of the same kind. Only when the list is already loaded: not
/// worth a download of its own.
class MoreDances extends ConsumerWidget {
  const MoreDances({super.key, required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.exists(dancesProvider)) return const SizedBox.shrink();
    final List<Dance> all = ref.watch(dancesProvider).value ?? const <Dance>[];
    final List<Dance> more = <Dance>[
      for (final Dance d in all)
        if (d.id != item.id && d.info.type == item.dance?.type) d,
    ].take(8).toList();
    if (more.isEmpty) return const SizedBox.shrink();
    final Locale locale = Localizations.localeOf(context);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppSpacing.xxl),
        _heading(AppLocalizations.of(context).danceMoreLike),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 96 + 52 * scale,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: more.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int i) => SizedBox(
              width: 150,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => context.push(AppRoutes.cultureItem(more[i].id)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(
                        height: 90,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              DancePicture(dance: more[i], dancers: 5),
                              if (more[i].hasVideo)
                                const Align(
                                  alignment: Alignment.center,
                                  child: GSPlayBadge(size: 30),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        more[i].title.resolve(locale),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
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
  }
}

/// "I know this dance" toggle.
class LearnedButton extends ConsumerWidget {
  const LearnedButton({super.key, required this.danceId});

  final String danceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool learned = ref.watch(
      danceProgressProvider.select(
        (DanceProgress p) => p.learned.containsKey(danceId),
      ),
    );
    Future<void> toggle() =>
        ref.read(danceProgressProvider.notifier).toggleLearned(danceId);
    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.fast),
      child: learned
          ? Semantics(
              hint: l10n.danceKnowUndo,
              child: FilledButton.icon(
                key: const ValueKey<bool>(true),
                style: FilledButton.styleFrom(backgroundColor: AppColors.green),
                onPressed: toggle,
                icon: const Icon(Icons.star_rounded),
                label: Text(l10n.danceKnow),
              ),
            )
          : OutlinedButton.icon(
              key: const ValueKey<bool>(false),
              onPressed: toggle,
              icon: const Icon(Icons.star_border_rounded),
              label: Text(l10n.danceKnowMark),
            ),
    );
  }
}
