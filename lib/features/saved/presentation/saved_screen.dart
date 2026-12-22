import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/saved_item.dart';
import '../../festivals/presentation/festival_presentation.dart'
    show localDigits;
import '../../shop/application/shop_providers.dart';
import '../../sync/presentation/sync_widgets.dart';
import '../application/saved_details_provider.dart';
import '../application/saved_ids_controller.dart';
import '../application/saved_items_provider.dart';
import 'saved_art.dart';

/// What a saved item is filed under on this page: an Explore category for
/// traditions (once its details load), else its kind.
sealed class SavedShelf {
  const SavedShelf();
}

class CategoryShelf extends SavedShelf {
  const CategoryShelf(this.category);
  final CultureCategory category;

  @override
  bool operator ==(Object other) =>
      other is CategoryShelf && other.category == category;
  @override
  int get hashCode => category.hashCode;
}

class KindShelf extends SavedShelf {
  const KindShelf(this.kind);
  final SavedKind kind;

  @override
  bool operator ==(Object other) => other is KindShelf && other.kind == kind;
  @override
  int get hashCode => kind.hashCode;
}

enum SavedSort { newest, name }

String savedRoute(SavedItem item) => switch (item.kind) {
  SavedKind.culture => AppRoutes.cultureItem(item.id),
  SavedKind.artisan => AppRoutes.artisanItem(item.id),
  SavedKind.product => AppRoutes.productItem(item.id),
  SavedKind.story => AppRoutes.storyItem(item.id),
  SavedKind.video => AppRoutes.videoItem(item.id),
};

String kindLabel(AppLocalizations l10n, SavedKind kind) => switch (kind) {
  SavedKind.culture => l10n.journeyKindCulture,
  SavedKind.artisan => l10n.artisanOverline,
  SavedKind.product => l10n.productOverline,
  SavedKind.story => l10n.storyOverline,
  SavedKind.video => l10n.videoOverline,
};

IconData kindIcon(SavedKind kind) => switch (kind) {
  SavedKind.culture => Icons.auto_awesome_outlined,
  SavedKind.artisan => Icons.person_outline,
  SavedKind.product => Icons.inventory_2_outlined,
  SavedKind.story => Icons.menu_book_outlined,
  SavedKind.video => Icons.play_circle_outline,
};

Color kindColour(SavedKind kind) => switch (kind) {
  SavedKind.culture => AppColors.maroon,
  SavedKind.artisan => AppColors.green,
  SavedKind.product => AppColors.terracotta,
  SavedKind.story => AppColors.blue,
  SavedKind.video => AppColors.darkMaroon,
};

/// The Saved tab: "my treasure chest".
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  String _query = '';
  SavedShelf? _shelf;
  SavedSort _sort = SavedSort.newest;

  void _remove(SavedItem item) {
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

  SavedShelf _shelfOf(SavedItem i) {
    if (i.kind == SavedKind.culture) {
      final CultureCategory? c = ref
          .watch(savedDetailProvider((i.kind, i.id)))
          .value
          ?.category;
      if (c != null) return CategoryShelf(c);
    }
    return KindShelf(i.kind == SavedKind.video ? SavedKind.story : i.kind);
  }

  String _shelfLabel(AppLocalizations l10n, SavedShelf s) => switch (s) {
    CategoryShelf(:final CultureCategory category) => category.label(l10n),
    KindShelf(kind: SavedKind.artisan) => l10n.savedSectionArtisans,
    KindShelf(kind: SavedKind.product) => l10n.savedSectionProducts,
    KindShelf(kind: SavedKind.story || SavedKind.video) =>
      l10n.savedSectionStories,
    KindShelf() => l10n.savedSectionCrafts,
  };

  Future<void> _share(List<SavedItem> items, BuildContext anchor) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String text = <String>[
      l10n.savedShareIntro,
      for (final SavedItem i in items)
        if (i.title != null) '• ${i.title!.resolve(locale)}',
    ].join('\n');
    return shareContent(anchor, text: text, subject: l10n.savedShareSubject);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<SavedItem> all = ref.watch(savedItemsProvider);
    final Map<SavedShelf, int> shelves = <SavedShelf, int>{};
    for (final SavedItem i in all) {
      final SavedShelf s = _shelfOf(i);
      shelves[s] = (shelves[s] ?? 0) + 1;
    }
    if (_shelf != null && !shelves.containsKey(_shelf)) _shelf = null;
    final String q = _query.trim().toLowerCase();
    final List<SavedItem> shown = <SavedItem>[
      for (final SavedItem i in all)
        if ((_shelf == null || _shelfOf(i) == _shelf) &&
            (q.isEmpty ||
                '${i.title?.gu ?? ''} ${i.title?.en ?? ''}'
                    .toLowerCase()
                    .contains(q)))
          i,
    ];
    if (_sort == SavedSort.name) {
      shown.sort(
        (SavedItem a, SavedItem b) => (a.title?.resolve(locale) ?? '~')
            .compareTo(b.title?.resolve(locale) ?? '~'),
      );
    }

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: _Hero(count: all.length, kinds: shelves.length),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              child: SyncSignInHint(),
            ),
          ),
          SliverToBoxAdapter(child: _MineRow()),
          if (all.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: GSEmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: l10n.savedEmptyTitle,
                  message: l10n.savedEmptyBody,
                  action: FilledButton(
                    onPressed: () => context.go(AppRoutes.explore),
                    child: Text(l10n.savedExplore),
                  ),
                ),
              ),
            )
          else ...<Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(child: GSSectionHeader(title: l10n.savedTitle)),
                    PopupMenuButton<SavedSort>(
                      tooltip: _sort == SavedSort.newest
                          ? l10n.savedSortNewest
                          : l10n.savedSortName,
                      icon: const Icon(Icons.sort),
                      initialValue: _sort,
                      onSelected: (SavedSort v) => setState(() => _sort = v),
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<SavedSort>>[
                            PopupMenuItem<SavedSort>(
                              value: SavedSort.newest,
                              child: Text(l10n.savedSortNewest),
                            ),
                            PopupMenuItem<SavedSort>(
                              value: SavedSort.name,
                              child: Text(l10n.savedSortName),
                            ),
                          ],
                    ),
                    Builder(
                      builder: (BuildContext anchor) => IconButton(
                        tooltip: l10n.savedShare,
                        icon: const Icon(Icons.ios_share),
                        onPressed: () => _share(shown, anchor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                child: TextField(
                  onChanged: (String v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.savedSearchHint,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.xs,
                    AppSpacing.screenHorizontal,
                    0,
                  ),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(
                          '${l10n.savedFilterAll} · ${localDigits(all.length, locale)}',
                        ),
                        selected: _shelf == null,
                        onSelected: (_) => setState(() => _shelf = null),
                      ),
                    ),
                    for (final MapEntry<SavedShelf, int> e in shelves.entries)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(
                            '${_shelfLabel(l10n, e.key)} · ${localDigits(e.value, locale)}',
                          ),
                          selected: _shelf == e.key,
                          onSelected: (bool on) =>
                              setState(() => _shelf = on ? e.key : null),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    l10n.savedNoMatch,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  0,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: <Widget>[
                    SliverList.builder(
                      itemCount: shown.length,
                      itemBuilder: (BuildContext context, int i) => _SavedTile(
                        key: ValueKey<String>(shown[i].key),
                        item: shown[i],
                        shelfLabel: _shelfLabel(l10n, _shelfOf(shown[i])),
                        onRemove: () => _remove(shown[i]),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Text(
                        l10n.savedSwipeHint,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.count, required this.kinds});

  final int count;
  final int kinds;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        color: AppColors.darkMaroon,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 132,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSPataroScene(empty: count == 0),
                const Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 24),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.sankheda, height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.savedChestTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                if (count == 0)
                  Text(
                    l10n.savedChestBody,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.lightGold,
                    ),
                  ),
                if (count > 0) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      _Stat(
                        icon: Icons.bookmark_rounded,
                        text: l10n.savedCount(count),
                      ),
                      _Stat(
                        icon: Icons.category_outlined,
                        text: l10n.savedKindsCount(kinds),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.gold,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.darkMaroon),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.darkMaroon,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// Shortcuts to the rest of what is the user's own: cart, orders, trips,
/// music and the journey.
class _MineRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int cart = ref.watch(cartCountProvider);
    final List<(IconData, String, String?, Color, VoidCallback)> tiles =
        <(IconData, String, String?, Color, VoidCallback)>[
          (
            Icons.shopping_bag_outlined,
            l10n.shopCartTitle,
            cart > 0 ? localDigits(cart, locale) : null,
            AppColors.maroon,
            () => context.push(AppRoutes.cart),
          ),
          (
            Icons.receipt_long_outlined,
            l10n.shopOrdersTitle,
            null,
            AppColors.terracotta,
            () => context.push(AppRoutes.orders),
          ),
          (
            Icons.luggage_outlined,
            l10n.tripsTitle,
            null,
            AppColors.blue,
            () => context.push(AppRoutes.trips),
          ),
          (
            Icons.library_music_outlined,
            l10n.musicLibrary,
            null,
            AppColors.green,
            () => context.push(AppRoutes.musicLibrary),
          ),
          (
            Icons.route_outlined,
            l10n.homeJourneyTitle,
            null,
            AppColors.darkMaroon,
            () => context.go(AppRoutes.journey),
          ),
        ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
            AppSpacing.screenHorizontal,
            AppSpacing.xxs,
          ),
          child: GSSectionHeader(title: l10n.savedMine),
        ),
        SizedBox(
          height: 78 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.8),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            itemCount: tiles.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int i) {
              final (
                IconData icon,
                String label,
                String? badge,
                Color colour,
                VoidCallback onTap,
              ) = tiles[i];
              return SizedBox(
                width: 92,
                child: Material(
                  color: Color.lerp(colour, Colors.white, 0.88),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.cardBorder,
                    side: BorderSide(color: colour.withValues(alpha: 0.35)),
                  ),
                  child: InkWell(
                    borderRadius: AppRadius.cardBorder,
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Badge(
                            isLabelVisible: badge != null,
                            label: Text(badge ?? ''),
                            backgroundColor: AppColors.maroon,
                            child: Icon(icon, color: colour, size: 26),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            label,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.deepBrown,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SavedTile extends ConsumerWidget {
  const _SavedTile({
    super.key,
    required this.item,
    required this.shelfLabel,
    required this.onRemove,
  });

  final SavedItem item;
  final String shelfLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final SavedDetail? detail = ref
        .watch(savedDetailProvider((item.kind, item.id)))
        .value;
    final CultureCategory? cat = detail?.category;
    final Color colour = cat?.accent ?? kindColour(item.kind);
    final IconData icon = cat?.icon ?? kindIcon(item.kind);
    final String? title = item.title?.resolve(locale);
    final String? sub = detail?.subtitle?.resolve(locale);
    final DateTime? at = item.savedAt;
    final String? date = at == null
        ? null
        : localDigits(
            '${at.day.toString().padLeft(2, '0')}/'
            '${at.month.toString().padLeft(2, '0')}/${at.year}',
            locale,
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Dismissible(
        key: ValueKey<String>('d-${item.key}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onRemove(),
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: const BoxDecoration(
            color: AppColors.lightMaroon,
            borderRadius: AppRadius.cardBorder,
          ),
          child: const Icon(Icons.bookmark_remove, color: AppColors.maroon),
        ),
        child: Material(
          color: AppColors.warmWhite,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.cardBorder,
            side: BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            onTap: () => context.push(savedRoute(item)),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(width: 5, color: colour),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      child: SizedBox.square(
                        dimension: 64,
                        child: detail?.imageUrl == null
                            ? ColoredBox(
                                color: Color.lerp(colour, Colors.white, 0.85)!,
                                child: Icon(icon, color: colour, size: 30),
                              )
                            : GSNetworkImage(
                                url: detail!.imageUrl!,
                                fit: BoxFit.cover,
                                decodeWidth: 160,
                              ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            shelfLabel,
                            style: AppTextStyles.overline.copyWith(
                              color: colour,
                            ),
                          ),
                          Text(
                            title ?? kindLabel(l10n, item.kind),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (title == null)
                            Text(
                              l10n.savedDetailsUnavailable,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            )
                          else if (sub != null || date != null)
                            Text(
                              <String?>[
                                sub,
                                if (date != null) l10n.savedOn(date),
                              ].whereType<String>().join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                        ],
                      ),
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
      ),
    );
  }
}
