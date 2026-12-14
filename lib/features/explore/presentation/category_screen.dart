import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_loading.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/paged_result.dart';
import '../application/explore_providers.dart';
import 'widgets/explore_empty_page.dart';
import '../../../core/widgets/motifs/garba_loader.dart';

/// Lists the verified items of one category, 20 at a time. More load as the
/// user nears the end of the list.
class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key, required this.category});

  final CultureCategory category;

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  static const double _loadMoreDistance = 400;

  final ScrollController _scroll = ScrollController();
  final List<FeaturedItem> _items = <FeaturedItem>[];
  Object? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;
  bool _firstPageDone = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_failed || !_scroll.hasClients) return;
    final ScrollPosition p = _scroll.position;
    if (p.pixels >= p.maxScrollExtent - _loadMoreDistance) _load();
  }

  Future<void> _load() async {
    if (_loading || !_hasMore || !mounted) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final PagedResult<FeaturedItem> page = await ref
          .read(categoryRepositoryProvider)
          .load(widget.category, after: _cursor);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _cursor = page.cursor;
        _hasMore = page.hasMore;
        _loading = false;
        _firstPageDone = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Widget _scaffold(String title, Widget body) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(title: Text(title)),
    body: body,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = widget.category.label(l10n);

    if (!_firstPageDone) {
      if (_failed) {
        return _scaffold(
          title,
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: GSEmptyState(
                icon: Icons.cloud_off_outlined,
                title: l10n.homeLoadError,
                action: OutlinedButton(
                  onPressed: _load,
                  child: Text(l10n.homeRetry),
                ),
              ),
            ),
          ),
        );
      }
      return _scaffold(
        title,
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Semantics(
            container: true,
            label: l10n.commonLoading,
            child: const Column(
              children: <Widget>[
                GSLoading(height: 80),
                SizedBox(height: AppSpacing.sm),
                GSLoading(height: 80),
              ],
            ),
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return ExploreEmptyPage(
        title: title,
        icon: widget.category.icon,
        message: l10n.categoryEmptyBody,
      );
    }

    final Locale locale = Localizations.localeOf(context);
    final bool showFooter = _loading || _failed;
    return _scaffold(
      title,
      ListView.separated(
        controller: _scroll,
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        itemCount: _items.length + (showFooter ? 1 : 0),
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          if (index >= _items.length) {
            return _failed
                ? Center(
                    child: OutlinedButton(
                      onPressed: _load,
                      child: Text(l10n.homeRetry),
                    ),
                  )
                : Semantics(
                    label: l10n.commonLoading,
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.sm),
                        child: GSGarbaLoader(size: 52),
                      ),
                    ),
                  );
          }
          return _ItemRow(item: _items[index], locale: locale);
        },
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.locale});

  static const double _thumb = 64;
  static const int _thumbDecodeWidth = 200;

  final FeaturedItem item;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final String? route = AppRoutes.featuredItem(item);
    final String? subtitle = item.subtitle?.resolve(locale);
    final String? image = item.imageUrl;
    const Widget placeholder = ColoredBox(
      color: AppColors.lightMaroon,
      child: Center(
        child: Icon(Icons.image_outlined, color: AppColors.mutedBrown),
      ),
    );

    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: route == null ? null : () => context.push(route),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: AppRadius.smallBorder,
                  child: SizedBox(
                    width: _thumb,
                    height: _thumb,
                    child: image == null
                        ? placeholder
                        : GSNetworkImage(
                            url: image,
                            decodeWidth: _thumbDecodeWidth,
                            placeholder: placeholder,
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.title.resolve(locale),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                    ],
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
