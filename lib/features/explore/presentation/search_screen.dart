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
import '../../../models/featured_item.dart';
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
    if (_query.isEmpty) return const _SearchPrompt();

    final AsyncValue<List<FeaturedItem>> results =
    ref.watch(searchResultsProvider(_query));

    return results.when(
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
            onPressed: () => ref.invalidate(searchResultsProvider(_query)),
            child: Text(l10n.homeRetry),
          ),
        ),
      ),
      data: (List<FeaturedItem> items) {
        if (items.isEmpty) {
          return _Centered(
            child: GSEmptyState(
              icon: Icons.search_off_rounded,
              title: l10n.searchNoResultsTitle,
              message: l10n.searchNoResultsBody(_query),
            ),
          );
        }
        final Locale locale = Localizations.localeOf(context);
        return ListView.separated(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          itemCount: items.length,
          separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: AppSpacing.sm),
          itemBuilder: (BuildContext context, int index) =>
              _ResultTile(item: items[index], locale: locale),
        );
      },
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

/// Shown before anything is typed: a hint plus a shortcut to every category.
class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: <Widget>[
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

/// Tappable when the item has a page (culture items today).
class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.item, required this.locale});

  final FeaturedItem item;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final String? subtitle = item.subtitle?.resolve(locale);
    final String? route = AppRoutes.featuredItem(item);
    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: route == null ? null : () => context.push(route),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title.resolve(locale),
                  style:
                  AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.mutedBrown),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}