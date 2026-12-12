import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../application/offline_packs_controller.dart';
import '../domain/offline_pack.dart';
import 'offline_widgets.dart';

/// Every region, saved or not: download, update, remove, and space used.
class OfflinePacksScreen extends ConsumerWidget {
  const OfflinePacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<Region, OfflinePack> packs = ref.watch(offlinePacksProvider);
    final int total = packs.values.fold<int>(
      0,
      (int n, OfflinePack p) => n + p.bytes,
    );
    // Saved regions first, then the rest in their usual order.
    final List<Region> order = <Region>[
      ...Region.values.where(packs.containsKey),
      ...Region.values.where((Region r) => !packs.containsKey(r)),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.offlineTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          Text(
            l10n.offlineNote,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.mutedBrown,
            ),
          ),
          if (packs.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.offlineTotal(formatBytes(total)),
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          for (final Region r in order) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            OfflinePackCard(region: r, compact: true),
          ],
        ],
      ),
    );
  }
}
