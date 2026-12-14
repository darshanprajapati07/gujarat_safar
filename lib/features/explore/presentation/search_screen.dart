import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_loading.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../domain/search_index.dart';
import '../application/explore_providers.dart';
import '../explore_constants.dart';
import '../../../core/theme/app_radius.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  /// What the user has typed (drives the clear button).
  String _text = '';

  /// The trimmed query actually being searched, after the debounce.
  String _query = '';

  SearchFilter _filter = SearchFilter.all;

  void _useRecent(String query) {
    _debounce?.cancel();
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    setState(() {
      _text = query;
      _query = query;
    });
  }

  void _remember() => ref.read(recentSearchesProvider.notifier).add(_query);

  void _onChanged(String value) {
    setState(() => _text = value);
    _debounce?.cancel();
    _debounce = Timer(ExploreConstants.searchDebounce, () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  void _submit(String value) {
    _debounce?.cancel();
    setState(() => _query = value.trim());
    _remember();
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _text = '';
      _query = '';
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: _submit,
          decoration: InputDecoration(
            hintText: l10n.searchFieldHint,
            suffixIcon: _text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.searchClear,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _clear,
                  ),
          ),
        ),
        actions: const <Widget>[SizedBox(width: AppSpacing.screenHorizontal)],
      ),
      body: _body(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_query.isEmpty) return _SearchPrompt(onRecent: _useRecent);

    final AsyncValue<SearchIndex> index = ref.watch(searchIndexProvider);

    return index.when(
      loading: () => Padding(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        child: Semantics(
          container: true,
          label: l10n.commonLoading,
          child: const Column(
            children: <Widget>[
              GSLoading(height: 72),
              SizedBox(height: AppSpacing.sm),
              GSLoading(height: 72),
              SizedBox(height: AppSpacing.sm),
              GSLoading(height: 72),
            ],
          ),
        ),
      ),
      error: (Object error, StackTrace stackTrace) => _Centered(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.searchError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(searchIndexProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      ),
      data: (SearchIndex index) {
        final List<SearchEntry> all = index.search(_query);
        final List<SearchEntry> shown = all
            .where((SearchEntry e) => e.passes(_filter))
            .toList();
        final Locale locale = Localizations.localeOf(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (all.isNotEmpty)
              _FilterBar(
                selected: _filter,
                available: <SearchFilter>{
                  SearchFilter.all,
                  for (final SearchFilter f in SearchFilter.values)
                    if (all.any((SearchEntry e) => e.passes(f))) f,
                },
                onSelected: (SearchFilter f) => setState(() => _filter = f),
              ),
            Expanded(
              child: shown.isEmpty
                  ? _Centered(
                      child: GSEmptyState(
                        icon: Icons.search_off_rounded,
                        title: l10n.searchNoResultsTitle,
                        message: l10n.searchNoResultsBody(_query),
                      ),
                    )
                  : ListView.separated(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.xs,
                        AppSpacing.screenHorizontal,
                        AppSpacing.xxl,
                      ),
                      itemCount: shown.length + 1,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (BuildContext context, int i) => i == 0
                          ? Semantics(
                              liveRegion: true,
                              child: Text(
                                l10n.searchResultCount(shown.length),
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.mutedBrown,
                                ),
                              ),
                            )
                          : _ResultTile(
                              entry: shown[i - 1],
                              locale: locale,
                              onOpen: _remember,
                            ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

String searchFilterLabel(AppLocalizations l10n, SearchFilter f) => switch (f) {
  SearchFilter.all => l10n.searchFilterAll,
  SearchFilter.places => l10n.searchFilterPlaces,
  SearchFilter.culture => l10n.searchFilterCulture,
  SearchFilter.artisans => l10n.searchFilterArtisans,
  SearchFilter.products => l10n.searchFilterProducts,
  SearchFilter.stories => l10n.searchFilterStories,
};

/// Kind label on a result ("Place", "Artisan", ...).
String searchKindLabel(AppLocalizations l10n, SearchEntry e) =>
    switch (e.item.kind) {
      FeaturedKind.culture when e.isPlace => l10n.journeyKindPlace,
      FeaturedKind.place => l10n.journeyKindPlace,
      FeaturedKind.artisan => l10n.artisanOverline,
      FeaturedKind.product => l10n.productOverline,
      FeaturedKind.story => l10n.storyOverline,
      FeaturedKind.video => l10n.videoOverline,
      FeaturedKind.culture || null => l10n.journeyKindCulture,
    };

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.available,
    required this.onSelected,
  });

  final SearchFilter selected;
  final Set<SearchFilter> available;
  final ValueChanged<SearchFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          for (final SearchFilter f in SearchFilter.values)
            if (available.contains(f))
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: ChoiceChip(
                  label: Text(searchFilterLabel(l10n, f)),
                  selected: selected == f,
                  onSelected: (_) => onSelected(f),
                ),
              ),
        ],
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: child,
      ),
    );
  }
}

/// Shown before anything is typed: recent searches, a hint, and a
/// shortcut to every category.
class _SearchPrompt extends ConsumerWidget {
  const _SearchPrompt({required this.onRecent});

  final ValueChanged<String> onRecent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> recent = ref.watch(recentSearchesProvider);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (recent.isNotEmpty) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.searchRecentTitle,
                      style: AppTextStyles.title,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(recentSearchesProvider.notifier).clear(),
                  child: Text(l10n.searchRecentClear),
                ),
              ],
            ),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final String q in recent)
                  ActionChip(
                    avatar: const Icon(Icons.history_rounded, size: 18),
                    label: Text(q),
                    onPressed: () => onRecent(q),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          GSEmptyState(
            icon: Icons.search_rounded,
            title: l10n.searchPromptTitle,
            message: l10n.searchPromptBody,
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final CultureCategory c in CultureCategory.values)
                ActionChip(
                  label: Text(c.label(l10n)),
                  onPressed: () => context.go(AppRoutes.exploreCategory(c)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A result with its photo, kind and subtitle.
class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.entry,
    required this.locale,
    required this.onOpen,
  });

  final SearchEntry entry;
  final Locale locale;
  final VoidCallback onOpen;

  static const double _thumb = 64;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FeaturedItem item = entry.item;
    final String? subtitle = item.subtitle?.resolve(locale);
    final String? route = AppRoutes.featuredItem(item);
    final String? image = item.imageUrl;
    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: route == null
              ? null
              : () {
                  onOpen();
                  context.push(route);
                },
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: _thumb,
                    child: image == null
                        ? const ColoredBox(
                            color: AppColors.lightMaroon,
                            child: Icon(
                              Icons.image_outlined,
                              color: AppColors.maroon,
                            ),
                          )
                        : GSNetworkImage(url: image, decodeWidth: 192),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        searchKindLabel(l10n, entry).toUpperCase(),
                        style: AppTextStyles.overline.copyWith(
                          color: AppColors.maroon,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.title.resolve(locale),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (route != null)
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
