import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/presentation/category_presentation.dart';
import '../../../models/artisan_item.dart';
import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/crafts_providers.dart';
import '../domain/craft.dart';

/// Explore → Handicrafts: every published craft, with the people who make
/// them, what can be bought from them, and the user's own progress.
class CraftsScreen extends ConsumerStatefulWidget {
  const CraftsScreen({super.key});

  @override
  ConsumerState<CraftsScreen> createState() => _CraftsScreenState();
}

class _CraftsScreenState extends ConsumerState<CraftsScreen> {
  String? _tag; // Gujarati form of the chosen tag; null = all.

  Future<void> _refresh() async {
    ref
      ..invalidate(craftsProvider)
      ..invalidate(craftMakersProvider)
      ..invalidate(craftProductsProvider);
    await ref.read(craftsProvider.future).catchError((_) => <Craft>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<Craft>> async = ref.watch(craftsProvider);
    final List<Craft>? crafts = async.value;

    Widget body;
    if (crafts == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(craftsProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (crafts == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      body = GSKiteRefresh(
        onRefresh: _refresh,
        child: _CraftsBody(
          crafts: crafts,
          tag: _tag,
          onTag: (String? t) => setState(() => _tag = t),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(CultureCategory.crafts.label(l10n))),
      body: body,
    );
  }
}

class _CraftsBody extends ConsumerWidget {
  const _CraftsBody({
    required this.crafts,
    required this.tag,
    required this.onTag,
  });

  final List<Craft> crafts;
  final String? tag;
  final ValueChanged<String?> onTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<ArtisanItem> makers =
        ref.watch(craftMakersProvider).value ?? const <ArtisanItem>[];
    final List<FeaturedItem> products =
        ref.watch(craftProductsProvider).value ?? const <FeaturedItem>[];
    final Set<String> seen = ref.watch(discoveredCultureIdsProvider);
    const EdgeInsets side = EdgeInsets.symmetric(
      horizontal: AppSpacing.screenHorizontal,
    );

    final List<LocalizedText> tags = craftTags(crafts);
    final List<Craft> shown = tag == null
        ? crafts
        : <Craft>[
            for (final Craft c in crafts)
              if (c.item.tags.any((LocalizedText t) => t.gu == tag)) c,
          ];
    final Craft? spotlight = crafts.isEmpty ? null : crafts.first;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          crafts: crafts.length,
          makers: makers.length,
          products: products.length,
        ),
        if (crafts.isEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: Icons.back_hand_outlined,
              title: l10n.craftsEmptyTitle,
              message: l10n.craftsEmptyBody,
            ),
          ),
          const Padding(padding: side, child: _SuggestCard()),
        ] else ...<Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.md,
              AppSpacing.screenHorizontal,
              0,
            ),
            child: _Progress(
              seen: crafts.where((Craft c) => seen.contains(c.id)).length,
              total: crafts.length,
            ),
          ),
          if (spotlight != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GSSectionHeader(title: l10n.craftsSpotlight),
                  _Spotlight(
                    craft: spotlight,
                    seen: seen.contains(spotlight.id),
                  ),
                ],
              ),
            ),
          if (crafts.length > 1) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: GSSectionHeader(title: l10n.craftsAll),
            ),
            if (tags.length > 1)
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: side,
                  children: <Widget>[
                    _TagChip(
                      label: l10n.craftsAllChip,
                      on: tag == null,
                      onTap: () => onTag(null),
                    ),
                    for (final LocalizedText t in tags)
                      _TagChip(
                        label: t.resolve(Localizations.localeOf(context)),
                        on: tag == t.gu,
                        onTap: () => onTag(tag == t.gu ? null : t.gu),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            Padding(
              padding: side,
              child: shown.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        l10n.craftsNoMatch,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    )
                  : _Grid(crafts: shown, seen: seen),
            ),
          ],
          if (makers.isNotEmpty) _Makers(makers: makers),
          if (products.isNotEmpty) _Products(products: products),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.xl,
              AppSpacing.screenHorizontal,
              0,
            ),
            child: _SuggestCard(),
          ),
        ],
      ],
    );
  }
}

/// Maroon banner with a toran, a mirror-work band and live counts.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.crafts,
    required this.makers,
    required this.products,
  });

  final int crafts;
  final int makers;
  final int products;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
        AppSpacing.screenHorizontal,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.maroon, AppColors.darkMaroon],
        ),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSToran(height: 26),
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
                Row(
                  children: <Widget>[
                    const GSAbhla(size: 16, ring: AppColors.gold),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.craftsHeroTitle,
                          style: AppTextStyles.heritageH1.copyWith(
                            color: AppColors.warmWhite,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.craftsHeroBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.lightGold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    _Stat(
                      Icons.back_hand_outlined,
                      l10n.craftsStatCrafts(crafts),
                    ),
                    if (makers > 0)
                      _Stat(
                        Icons.people_outline,
                        l10n.craftsStatMakers(makers),
                      ),
                    if (products > 0)
                      _Stat(
                        Icons.shopping_bag_outlined,
                        l10n.craftsStatProducts(products),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 14),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.warmWhite.withValues(alpha: 0.12),
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: AppColors.gold),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.warmWhite,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// "You've discovered 1 of 3 crafts", with a link to the passport.
class _Progress extends StatelessWidget {
  const _Progress({required this.seen, required this.total});

  final int seen;
  final int total;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String text = seen == 0
        ? l10n.craftsProgressNone
        : seen >= total
        ? l10n.craftsProgressAll
        : l10n.craftsProgress(seen, total);
    return Material(
      color: AppColors.lightGold,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => context.push(AppRoutes.passport),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              SizedBox.square(
                dimension: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    CircularProgressIndicator(
                      value: total == 0 ? 0 : seen / total,
                      strokeWidth: 4,
                      backgroundColor: AppColors.border,
                      color: AppColors.maroon,
                    ),
                    Text(
                      '$seen/$total',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.maroon,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.craftsPassport,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.maroon,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.maroon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A big photo card for the first (featured) craft.
class _Spotlight extends StatelessWidget {
  const _Spotlight({required this.craft, required this.seen});

  final Craft craft;
  final bool seen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? image = craft.item.imageUrl ?? craft.thumbUrl;
    final String? about = craft.item.about?.resolve(locale);
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.cultureItem(craft.id)),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (image != null)
                      Semantics(
                        image: true,
                        label: craft.item.imageDescription?.resolve(locale),
                        child: GSNetworkImage(url: image, decodeWidth: 1000),
                      )
                    else
                      const ColoredBox(color: AppColors.lightMaroon),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[Color(0x00000000), Color(0xB8000000)],
                          stops: <double>[0.45, 1],
                        ),
                      ),
                    ),
                    if (seen)
                      Positioned(
                        top: AppSpacing.sm,
                        right: AppSpacing.sm,
                        child: _SeenBadge(label: l10n.craftsDiscovered),
                      ),
                    Positioned(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      bottom: AppSpacing.sm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (craft.item.location != null)
                            Text(
                              craft.item.location!.resolve(locale),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          Text(
                            craft.title.resolve(locale),
                            style: AppTextStyles.heritageH2.copyWith(
                              color: AppColors.warmWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const GSCraftBand(pattern: CraftPattern.kairi, height: 12),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (about != null)
                      Text(
                        about,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body,
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        if (craft.makerCount > 0) ...<Widget>[
                          const Icon(
                            Icons.people_outline,
                            size: 16,
                            color: AppColors.mutedBrown,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.craftsMakersCount(craft.makerCount),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          l10n.craftsLearnMore,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.maroon,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: AppColors.maroon,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeenBadge extends StatelessWidget {
  const _SeenBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: AppColors.warmWhite, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.check_rounded, size: 13, color: AppColors.warmWhite),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.warmWhite,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: ChoiceChip(
        label: Text(label),
        selected: on,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.maroon,
        backgroundColor: AppColors.warmWhite,
        side: BorderSide(color: on ? AppColors.maroon : AppColors.border),
        labelStyle: AppTextStyles.bodySmall.copyWith(
          color: on ? AppColors.warmWhite : AppColors.deepBrown,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Two photo cards per row; one per row on very narrow screens.
class _Grid extends StatelessWidget {
  const _Grid({required this.crafts, required this.seen});

  final List<Craft> crafts;
  final Set<String> seen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int cols = c.maxWidth < 320 ? 1 : 2;
        final double w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final Craft cr in crafts)
              SizedBox(
                width: w,
                child: _CraftCard(craft: cr, seen: seen.contains(cr.id)),
              ),
          ],
        );
      },
    );
  }
}

class _CraftCard extends StatelessWidget {
  const _CraftCard({required this.craft, required this.seen});

  final Craft craft;
  final bool seen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? image = craft.image;
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.cultureItem(craft.id)),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1.15,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (image != null)
                      GSNetworkImage(url: image, decodeWidth: 500)
                    else
                      const ColoredBox(
                        color: AppColors.lightMaroon,
                        child: Icon(
                          Icons.back_hand_outlined,
                          color: AppColors.maroon,
                          size: 36,
                        ),
                      ),
                    if (seen)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Semantics(
                          label: l10n.craftsDiscovered,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.warmWhite,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: AppColors.warmWhite,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      craft.title.resolve(locale),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (craft.item.location != null)
                      Text(
                        craft.item.location!.resolve(locale),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (craft.makerCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.craftsMakersCount(craft.makerCount),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.terracotta,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round portraits of the makers, sideways.
class _Makers extends StatelessWidget {
  const _Makers({required this.makers});

  final List<ArtisanItem> makers;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: GSSectionHeader(
              title: l10n.craftsMakersTitle,
              actionLabel: l10n.craftsSeeAll,
              onAction: () => context.push(AppRoutes.artisans),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: Text(
              l10n.craftsMakersBody,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              itemCount: makers.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (BuildContext context, int i) {
                final ArtisanItem a = makers[i];
                return SizedBox(
                  width: 96,
                  child: InkWell(
                    borderRadius: AppRadius.cardBorder,
                    onTap: () => context.push(AppRoutes.artisanItem(a.id)),
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 84,
                          height: 84,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(
                              colors: <Color>[
                                AppColors.gold,
                                AppColors.terracotta,
                                AppColors.maroon,
                                AppColors.gold,
                              ],
                            ),
                          ),
                          child: ClipOval(
                            child: a.photoUrl == null
                                ? const ColoredBox(
                                    color: AppColors.lightMaroon,
                                    child: Icon(
                                      Icons.person_outline,
                                      color: AppColors.maroon,
                                      size: 36,
                                    ),
                                  )
                                : GSNetworkImage(
                                    url: a.photoUrl!,
                                    decodeWidth: 250,
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          a.name.resolve(locale),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepBrown,
                          ),
                        ),
                        if (a.craft != null)
                          Text(
                            a.craft!.resolve(locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Products, with the note that the app sells nothing.
class _Products extends StatelessWidget {
  const _Products({required this.products});

  final List<FeaturedItem> products;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: GSSectionHeader(title: l10n.craftsBuyTitle),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.handshake_outlined,
                  size: 16,
                  color: AppColors.green,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.craftsBuyBody,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (BuildContext context, int i) {
                final FeaturedItem p = products[i];
                return SizedBox(
                  width: 150,
                  child: Material(
                    color: AppColors.warmWhite,
                    borderRadius: AppRadius.cardBorder,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push(AppRoutes.productItem(p.id)),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.cardBorder,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(
                              height: 120,
                              child: p.imageUrl == null
                                  ? const ColoredBox(
                                      color: AppColors.lightGold,
                                      child: Icon(
                                        Icons.shopping_bag_outlined,
                                        color: AppColors.terracotta,
                                      ),
                                    )
                                  : GSNetworkImage(
                                      url: p.imageUrl!,
                                      decodeWidth: 350,
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.xs),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    p.title.resolve(locale),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (p.subtitle != null)
                                    Text(
                                      p.subtitle!.resolve(locale),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.mutedBrown,
                                      ),
                                    ),
                                ],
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
      ),
    );
  }
}

/// Asks users for the crafts the app is still missing.
class _SuggestCard extends StatelessWidget {
  const _SuggestCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightMaroon,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const GSAbhla(size: 16),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.craftsSuggestTitle,
                  style: AppTextStyles.heritageH3.copyWith(
                    color: AppColors.maroon,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.craftsSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.craftsSuggestButton),
          ),
        ],
      ),
    );
  }
}
