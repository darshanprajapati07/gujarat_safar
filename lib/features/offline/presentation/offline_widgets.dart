import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/offline_packs_controller.dart';
import '../domain/offline_pack.dart';

String formatPackDate(BuildContext context, DateTime d) {
  final String l = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat('d MMM', l).format(d);
  } catch (_) {
    return DateFormat('d MMM').format(d);
  }
}

/// Save [region] for offline, or see / update / remove the saved copy.
/// [compact] drops the explanation (for the list of all regions).
class OfflinePackCard extends ConsumerWidget {
  const OfflinePackCard({
    super.key,
    required this.region,
    this.compact = false,
  });

  final Region region;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OfflinePack? pack = ref.watch(offlinePacksProvider)[region];
    final PackProgress? progress = ref.watch(packDownloadsProvider)[region];
    final bool failed = ref.watch(packErrorsProvider).contains(region);
    final bool offline = ref.watch(offlineProvider).value ?? false;
    final OfflinePacksController packs = ref.read(
      offlinePacksProvider.notifier,
    );
    final String name = region.label(l10n);

    Future<void> download() => packs.download(region);

    Future<void> remove() async {
      await packs.remove(region);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.offlineRemoved(name))));
    }

    final bool saved = pack != null;
    final String title = compact
        ? name
        : (saved ? l10n.offlineSaved : l10n.offlineSaveTitle);

    final List<Widget> lines = <Widget>[
      if (progress != null)
        Text(
          progress.fetchingContent
              ? l10n.offlineSaving
              : l10n.offlineSavingPhotos(
                  progress.photosDone,
                  progress.photosTotal,
                ),
          style: AppTextStyles.bodySmall,
        )
      else if (saved) ...<Widget>[
        Text(
          l10n.offlineSavedInfo(
            formatPackDate(context, pack.savedAt),
            pack.items.length,
            formatBytes(pack.bytes),
          ),
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
        ),
        if (pack.failedImages > 0)
          Text(
            l10n.offlinePhotosMissed(pack.failedImages),
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
      ] else if (!compact)
        Text(
          l10n.offlineSaveBody(name),
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
        ),
      if (failed && progress == null)
        Text(
          l10n.offlineFailed,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
        ),
      if (offline && progress == null && !saved)
        Text(
          l10n.offlineNeedsNetwork,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                saved
                    ? Icons.offline_pin_rounded
                    : Icons.download_for_offline_outlined,
                color: saved ? AppColors.green : AppColors.maroon,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.title.copyWith(color: AppColors.maroon),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ...lines,
          if (progress != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              value: progress.fraction,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
              color: AppColors.maroon,
              backgroundColor: AppColors.lightMaroon,
            ),
          ] else ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                if (!saved)
                  FilledButton.icon(
                    onPressed: offline ? null : download,
                    icon: const Icon(Icons.download_rounded),
                    label: Text(l10n.offlineDownload),
                  )
                else ...<Widget>[
                  OutlinedButton.icon(
                    onPressed: offline ? null : download,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.offlineUpdate),
                  ),
                  TextButton.icon(
                    onPressed: remove,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l10n.offlineRemove),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A thin notice while the phone has no network.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool offline = ref.watch(offlineProvider).value ?? false;
    if (!offline) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Material(
        color: AppColors.deepBrown,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.cloud_off_rounded,
                size: 16,
                color: AppColors.cream,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).offlineNow,
                  style: AppTextStyles.caption.copyWith(color: AppColors.cream),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
