import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../application/library_sync_controller.dart';

/// "Backed up to your account" under the signed-in user's name.
class SyncStatusLine extends ConsumerWidget {
  const SyncStatusLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SyncStatus status = ref.watch(librarySyncProvider);
    final (IconData icon, String text, Color color) = switch (status.phase) {
      SyncPhase.synced => (
        Icons.cloud_done_outlined,
        l10n.syncBackedUp,
        AppColors.green,
      ),
      SyncPhase.failed => (
        Icons.cloud_off_outlined,
        l10n.syncFailed,
        AppColors.maroon,
      ),
      SyncPhase.syncing || SyncPhase.off => (
        Icons.cloud_upload_outlined,
        l10n.syncSyncing,
        AppColors.mutedBrown,
      ),
    };
    final Widget line = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
    if (status.phase != SyncPhase.failed) {
      return Semantics(liveRegion: true, child: line);
    }
    return InkWell(
      onTap: () => ref.read(librarySyncProvider.notifier).retry(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Align(alignment: Alignment.centerLeft, child: line),
      ),
    );
  }
}

/// A gentle note on the Saved tab for guests: sign in to keep it safe.
class SyncSignInHint extends ConsumerWidget {
  const SyncSignInHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(firebaseAvailableProvider)) return const SizedBox.shrink();
    if (ref.watch(syncUserIdProvider) != null) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push(AppRoutes.login),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppDecorations.card(),
            child: Row(
              children: <Widget>[
                const Icon(Icons.cloud_outlined, color: AppColors.maroon),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.syncSignInHint,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.deepBrown,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.mutedBrown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
