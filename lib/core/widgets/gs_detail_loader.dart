import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../models/verification_status.dart';
import '../theme/app_spacing.dart';
import '../utils/content_policy.dart';
import 'gs_empty_state.dart';
import 'gs_loading.dart';
import 'gs_status_page.dart';
import 'gs_textile_background.dart';
import 'motifs/garba_loader.dart';

/// Loading, error and not-found handling for a full-screen detail page,
/// including the publishing rule (release builds show verified content only).
class GSDetailLoader<T> extends ConsumerWidget {
  const GSDetailLoader({
    super.key,
    required this.value,
    required this.statusOf,
    required this.onRetry,
    required this.builder,
    this.skeletonHeight = 240,
  });

  final AsyncValue<T?> value;
  final VerificationStatus Function(T item) statusOf;
  final VoidCallback onRetry;
  final Widget Function(T item) builder;
  final double skeletonHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool showDrafts = ref.watch(showDraftContentProvider);

    return GSTextileBackground(
      child: value.when(
        loading: () => GSStatusPage(
          center: false,
          child: Semantics(
            container: true,
            label: l10n.commonLoading,
            child: Column(
              children: <Widget>[
                Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    GSLoading(height: skeletonHeight),
                    const GSGarbaLoader(size: 80),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const GSLoading(height: 28, width: 200),
                const SizedBox(height: AppSpacing.sm),
                const GSLoading(height: 20),
              ],
            ),
          ),
        ),
        error: (Object error, StackTrace stackTrace) => GSStatusPage(
          child: GSEmptyState(
            icon: Icons.cloud_off_outlined,
            title: l10n.homeLoadError,
            action: OutlinedButton(
              onPressed: onRetry,
              child: Text(l10n.homeRetry),
            ),
          ),
        ),
        data: (T? data) {
          if (data == null ||
              !ContentPolicy.isVisible(
                statusOf(data),
                showDrafts: showDrafts,
              )) {
            return GSStatusPage(
              child: GSEmptyState(
                icon: Icons.search_off_rounded,
                title: l10n.cultureNotFoundTitle,
                message: l10n.cultureNotFoundBody,
              ),
            );
          }
          return builder(data);
        },
      ),
    );
  }
}
