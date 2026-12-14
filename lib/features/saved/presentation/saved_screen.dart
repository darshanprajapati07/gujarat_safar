import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../sync/presentation/sync_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/saved_item.dart';
import '../application/saved_ids_controller.dart';
import '../application/saved_items_provider.dart';
import '../../../core/widgets/motifs/craft_bands.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  void _remove(BuildContext context, WidgetRef ref, SavedItem item) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    // Captured now so Undo still works after this widget rebuilds.
    final SavedIdsController controller = savedControllerFor(ref, item.kind);

    controller.setSaved(item.id, false);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.savedRemoved),
          action: SnackBarAction(
            label: l10n.savedUndo,
            onPressed: () =>
                controller.setSaved(item.id, true, title: item.title),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SavedItem> items = ref.watch(savedItemsProvider);

    final List<(String, Set<SavedKind>)> groups = <(String, Set<SavedKind>)>[
      (l10n.savedSectionCrafts, <SavedKind>{SavedKind.culture}),
      (l10n.savedSectionArtisans, <SavedKind>{SavedKind.artisan}),
      (l10n.savedSectionStories, <SavedKind>{SavedKind.story, SavedKind.video}),
      (l10n.savedSectionProducts, <SavedKind>{SavedKind.product}),
    ];

    final List<Widget> sections = <Widget>[];
    for (final (String title, Set<SavedKind> kinds) in groups) {
      final List<SavedItem> inGroup = items
          .where((SavedItem i) => kinds.contains(i.kind))
          .toList();
      if (inGroup.isEmpty) continue;
      sections
        ..add(const SizedBox(height: AppSpacing.xxl))
        ..add(
          _SavedSection(
            title: title,
            items: inGroup,
            onRemove: (SavedItem item) => _remove(context, ref, item),
          ),
        );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          // Each tab wears a different Gujarati craft border.
          const GSCraftBand(pattern: CraftPattern.ajrakh, height: 12),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(l10n.savedTitle, style: AppTextStyles.heritageH1),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.savedCount(items.length),
            style: AppTextStyles.title.copyWith(color: AppColors.maroon),
          ),
          const SyncSignInHint(),
          if (items.isEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: AppDecorations.card(),
              child: GSEmptyState(
                icon: Icons.bookmark_border_rounded,
                title: l10n.savedEmptyTitle,
                message: l10n.savedEmptyBody,
              ),
            ),
          ] else
            ...sections,
        ],
      ),
    );
  }
}

String _route(SavedItem item) => switch (item.kind) {
  SavedKind.culture => AppRoutes.cultureItem(item.id),
  SavedKind.artisan => AppRoutes.artisanItem(item.id),
  SavedKind.product => AppRoutes.productItem(item.id),
  SavedKind.story => AppRoutes.storyItem(item.id),
  SavedKind.video => AppRoutes.videoItem(item.id),
};

String _kindLabel(AppLocalizations l10n, SavedKind kind) => switch (kind) {
  SavedKind.culture => l10n.journeyKindCulture,
  SavedKind.artisan => l10n.artisanOverline,
  SavedKind.product => l10n.productOverline,
  SavedKind.story => l10n.storyOverline,
  SavedKind.video => l10n.videoOverline,
};

class _SavedSection extends StatelessWidget {
  const _SavedSection({
    required this.title,
    required this.items,
    required this.onRemove,
  });

  final String title;
  final List<SavedItem> items;
  final ValueChanged<SavedItem> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: title),
        const SizedBox(height: AppSpacing.sm),
        for (final SavedItem item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _SavedTile(item: item, onRemove: () => onRemove(item)),
          ),
      ],
    );
  }
}

class _SavedTile extends StatelessWidget {
  const _SavedTile({required this.item, required this.onRemove});

  final SavedItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String kind = _kindLabel(l10n, item.kind);
    final String? title = item.title?.resolve(Localizations.localeOf(context));

    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(_route(item)),
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              top: AppSpacing.xs,
              bottom: AppSpacing.xs,
              right: AppSpacing.xxs,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title ?? kind,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        title == null ? l10n.savedDetailsUnavailable : kind,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.cultureUnsave,
                  icon: const Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.maroon,
                  ),
                  onPressed: onRemove,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
