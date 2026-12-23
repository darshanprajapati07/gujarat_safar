import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../../models/trip.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../journey/application/yatra_diary_controller.dart';
import '../../journey/presentation/yatra_diary_sheet.dart';
import '../../offline/application/offline_packs_controller.dart';
import '../application/stop_facts_provider.dart';
import '../domain/trip_checks.dart';

/// What a trip came to: stops seen, regions, distance and the diary
/// photos taken on it.
class TripMemory {
  const TripMemory({
    required this.seen,
    required this.regions,
    required this.km,
    required this.photos,
  });

  final List<TripStop> seen;
  final List<Region> regions;
  final int km;
  final List<String> photos;
}

TripMemory tripMemory(
  Trip trip,
  Map<String, StopFacts> facts,
  Set<String> visitedIds,
  YatraDiary diary,
) {
  final List<TripStop> all = <TripStop>[
    for (final List<TripStop> d in trip.days) ...d,
  ];
  final List<TripStop> seen = <TripStop>[
    for (final TripStop s in all)
      if (trip.isDone(s) || visitedIds.contains(s.id)) s,
  ];
  final Set<Region> regions = <Region>{
    for (final TripStop s in seen)
      if (facts[s.id]?.region != null) facts[s.id]!.region!,
  };
  return TripMemory(
    seen: seen,
    regions: <Region>[
      for (final Region r in Region.values)
        if (regions.contains(r)) r,
    ],
    km: ((tripKm(trip, facts)) / 5).round() * 5,
    photos: <String>[
      for (final TripStop s in seen)
        if (diary.photoOf(s.id) != null) diary.photoOf(s.id)!,
    ],
  );
}

/// The memory card on a finished trip, with sharing as a picture.
class TripMemoryCard extends ConsumerStatefulWidget {
  const TripMemoryCard({super.key, required this.trip});

  final Trip trip;

  @override
  ConsumerState<TripMemoryCard> createState() => _TripMemoryCardState();
}

class _TripMemoryCardState extends ConsumerState<TripMemoryCard> {
  final GlobalKey _card = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final RenderRepaintBoundary? box =
          _card.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (box == null) return;
      final ui.Image image = await box.toImage(pixelRatio: 3);
      final ByteData? png = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (png == null) return;
      final Directory dir = await getTemporaryDirectory();
      final File file = File('${dir.path}/yatra-memory.png');
      await file.writeAsBytes(png.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path, mimeType: 'image/png')],
          text: l10n.memoryShareText(widget.trip.title),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Map<String, StopFacts> facts =
        ref.watch(stopFactsProvider).value ?? const <String, StopFacts>{};
    final Set<String> visited = <String>{
      for (final p in ref.watch(visitedPlacesProvider)) p.id,
    };
    final TripMemory m = tripMemory(
      widget.trip,
      facts,
      visited,
      ref.watch(yatraDiaryProvider),
    );
    final Trip t = widget.trip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        RepaintBoundary(
          key: _card,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.darkMaroon,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.gold, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const GSToran(height: 24),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.memoryTitle,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.lightGold,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        t.title,
                        style: AppTextStyles.heritageH2.copyWith(
                          color: AppColors.cream,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          _Stat(
                            value: '${t.days.length}',
                            label: l10n.memoryDays(t.days.length),
                          ),
                          _Stat(
                            value: '${m.seen.length}',
                            label: l10n.memorySeen(m.seen.length),
                          ),
                          if (m.regions.isNotEmpty)
                            _Stat(
                              value: '${m.regions.length}',
                              label: l10n.memoryRegions(m.regions.length),
                            ),
                          if (m.km > 0)
                            _Stat(value: '~${m.km}', label: l10n.memoryKm),
                        ],
                      ),
                      if (m.photos.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: <Widget>[
                            for (final String p in m.photos.take(4))
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: DiaryPhoto(path: p, size: 64),
                              ),
                          ],
                        ),
                      ],
                      if (m.seen.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          m.seen
                              .take(8)
                              .map((TripStop s) => s.title.resolve(locale))
                              .join(' · '),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.lightGold,
                          ),
                        ),
                      ],
                      if (m.regions.isNotEmpty)
                        Text(
                          m.regions
                              .map((Region r) => r.label(l10n))
                              .join(' · '),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.memoryFooter,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.lightGold,
                        ),
                      ),
                    ],
                  ),
                ),
                const GSCraftBand(pattern: CraftPattern.bandhani, height: 10),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _sharing ? null : _share,
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(l10n.memoryShare),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        value,
        style: AppTextStyles.heritageH2.copyWith(
          color: AppColors.gold,
          height: 1.1,
        ),
      ),
      Text(
        label,
        style: AppTextStyles.caption.copyWith(color: AppColors.cream),
      ),
    ],
  );
}

/// Saves the trip's regions for offline use (the same packs as Profile →
/// Offline regions), one after another.
Future<void> saveTripOffline(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  Map<String, StopFacts> facts;
  try {
    facts = await ref.read(stopFactsProvider.future);
  } catch (_) {
    facts = const <String, StopFacts>{};
  }
  final List<Region> regions = <Region>[
    for (final Region r in Region.values)
      if (trip.days
          .expand((List<TripStop> d) => d)
          .any((TripStop s) => facts[s.id]?.region == r))
        r,
  ];
  if (regions.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.offlineTripNone)));
    return;
  }
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        l10n.offlineTripStarted(
          regions.map((Region r) => r.label(l10n)).join(', '),
        ),
      ),
    ),
  );
  int ok = 0;
  for (final Region r in regions) {
    if (await ref.read(offlinePacksProvider.notifier).download(r)) ok++;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          ok == regions.length
              ? l10n.offlineTripDone
              : l10n.offlineTripSome(ok, regions.length),
        ),
      ),
    );
}
