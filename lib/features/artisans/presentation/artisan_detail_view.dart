import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../models/featured_item.dart';
import '../../../models/product_item.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../passport/presentation/passport_screen.dart' show visaInk;
import '../../shop/application/shop_providers.dart';
import '../../shop/presentation/shop_widgets.dart' show ListingShelf;
import '../application/artisan_providers.dart';
import 'artisans_screen.dart';

import '../../../core/widgets/gs_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../core/widgets/gs_draft_badge.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_references.dart';
import '../../../core/widgets/gs_text_section.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/artisan_item.dart';
import '../../../models/localized_text.dart';
import '../../saved/application/saved_artisan_controller.dart';
import '../artisan_constants.dart';
import '../domain/contact_links.dart';
import 'widgets/artisan_contact_section.dart';
import 'widgets/artisan_support_card.dart';
import '../../../core/widgets/video/gs_video_section.dart';
import '../../../core/widgets/gs_photo_gallery.dart';
import '../../../core/widgets/gs_detail_scaffold.dart';
import '../../../core/utils/share_content.dart';
import '../../trips/presentation/add_to_trip.dart';
import '../../../models/trip.dart';
import '../../suggestions/domain/suggestion.dart';

/// The detail page for one [ArtisanItem]. It does no loading or publishing
/// checks itself (see ArtisanDetailScreen), so the debug preview can reuse it.
/// The caller supplies the textile background.
class ArtisanDetailView extends ConsumerWidget {
  const ArtisanDetailView({
    super.key,
    required this.item,
    this.banner,
    this.previewContact = false,
  });

  final ArtisanItem item;

  /// Shown above the name. Used by the debug preview's TEST DATA banner.
  final Widget? banner;

  /// DEBUG PREVIEW ONLY. Shows the contact section even without consent and
  /// verification, with every button disabled. Never set this in product code.
  final bool previewContact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved = ref.watch(
      savedArtisanIdsProvider.select(
        (Set<String> ids) => ids.contains(item.id),
      ),
    );
    final double heroHeight =
        (MediaQuery.sizeOf(context).width * ArtisanConstants.heroAspect).clamp(
          ArtisanConstants.heroMinHeight,
          ArtisanConstants.heroMaxHeight,
        );

    return GSDetailScaffold(
      suggestTarget: SuggestionTarget(
        collection: 'artisans',
        id: item.id,
        title: item.name.resolve(Localizations.localeOf(context)),
      ),
      shareText: buildShareText(
        context,
        title: item.name,
        subtitle: item.craft,
        excerpt: item.about,
      ),
      shareSubject: item.name.resolve(Localizations.localeOf(context)),
      onAddToTrip: () => showAddToTrip(
        context,
        ref,
        TripStop(
          kind: TripStopKind.artisan,
          id: item.id,
          title: item.name,
          location: item.location,
          image: item.photoUrl,
        ),
      ),
      hero: _Hero(item: item),
      heroHeight: heroHeight,
      saved: saved,
      onToggleSave: () => ref
          .read(savedArtisanIdsProvider.notifier)
          .toggle(item.id, title: item.name),
      body: _Body(item: item, banner: banner, previewContact: previewContact),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.item});

  final ArtisanItem item;

  @override
  Widget build(BuildContext context) {
    final String? url = item.photoUrl;
    final String? description = item.photoDescription?.resolve(
      Localizations.localeOf(context),
    );
    final CraftPattern pattern = craftPatternFor(item.craft?.en);
    final Widget cover = _PatternCover(item: item, pattern: pattern);
    if (url == null) return cover;
    final Widget image = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        GSNetworkImage(
          url: url,
          decodeWidth: ArtisanConstants.heroDecodeWidth,
          width: double.infinity,
          alignment: Alignment.topCenter,
          placeholder: cover,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: GSCraftBand(pattern: pattern, height: 12),
        ),
      ],
    );
    if (description == null) return image;
    return Semantics(image: true, label: description, child: image);
  }
}

/// For a maker without a portrait: rows of their craft's pattern, like a
/// length of their cloth, under a toran, with their initial in a ring of
/// mirrors.
class _PatternCover extends StatelessWidget {
  const _PatternCover({required this.item, required this.pattern});

  final ArtisanItem item;
  final CraftPattern pattern;

  @override
  Widget build(BuildContext context) {
    final Color ink = item.region == null
        ? AppColors.maroon
        : visaInk(item.region!);
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Column(
            children: <Widget>[
              for (int i = 0; i < 14; i++)
                Expanded(
                  child: GSCraftBand(pattern: pattern, height: double.infinity),
                ),
            ],
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[
                  AppColors.cream.withValues(alpha: 0.92),
                  AppColors.cream.withValues(alpha: 0.35),
                ],
                stops: const <double>[0.32, 1],
              ),
            ),
          ),
          // Below the status bar, so the whole toran shows.
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              child: const GSToran(height: 26),
            ),
          ),
          Center(
            child: SizedBox.square(
              dimension: 150,
              child: ArtisanMonogram(
                name: item.name.resolve(Localizations.localeOf(context)),
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.item,
    required this.banner,
    required this.previewContact,
  });

  final ArtisanItem item;
  final Widget? banner;
  final bool previewContact;

  static List<Widget> _spaced(List<Widget> widgets) => <Widget>[
    for (int i = 0; i < widgets.length; i++) ...<Widget>[
      if (i > 0) const SizedBox(height: AppSpacing.xxl),
      widgets[i],
    ],
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Widget? topBanner = banner;
    // Their works in the Haat bazaar, with prices.
    final List<ProductItem> forSale = <ProductItem>[
      for (final ProductItem p
          in ref.watch(shopListingsProvider).value ?? const <ProductItem>[])
        if (p.artisan?.id == item.id) p,
    ];
    final Set<String> saleIds = <String>{
      for (final ProductItem p in forSale) p.id,
    };
    final List<FeaturedItem> otherWorks = <FeaturedItem>[
      for (final FeaturedItem f in item.products)
        if (!saleIds.contains(f.id)) f,
    ];
    final List<ArtisanItem> others = _moreMakers(
      item,
      ref.watch(artisanDirectoryProvider).value ?? const <ArtisanItem>[],
    );

    String? text(LocalizedText? value) {
      final String? resolved = value?.resolve(locale);
      return (resolved == null || resolved.trim().isEmpty) ? null : resolved;
    }

    final String? alternateName = item.name.alternate(locale);
    final String? craft = text(item.craft);
    final String? location = text(item.location);
    final bool isDraft = !ContentPolicy.isPublishable(item.status);
    final int? years = (item.yearsActive ?? 0) > 0 ? item.yearsActive : null;
    final int? generations = (item.generations ?? 0) > 0
        ? item.generations
        : null;

    final List<(String, String?)> texts = <(String, String?)>[
      (l10n.cultureSectionAbout, text(item.about)),
      (l10n.artisanSectionStory, text(item.story)),
      (l10n.artisanSectionFamily, text(item.familyTradition)),
      (l10n.artisanSectionLearned, text(item.howTheyLearned)),
    ];

    // Contact needs consent AND a verified record. Only the debug preview
    // may display it without that, and then every button is disabled.
    final bool consented = ContentPolicy.canShowContact(
      item.status,
      consent: item.contactConsent,
    );
    final List<ContactAction> actions =
        (item.contact != null && (consented || previewContact))
        ? ContactLinks.actionsFor(
            item.contact!,
            message: l10n.supportMessageArtisan(item.name.resolve(locale)),
            subject: l10n.appName,
          )
        : const <ContactAction>[];

    final List<Widget> blocks = <Widget>[
      for (final (String title, String? body) in texts)
        if (body != null) GSTextSection(title: title, body: body),
      if (item.gallery.isNotEmpty)
        GSPhotoGallery(title: l10n.artisanSectionGallery, images: item.gallery),
      if ((item.videoUrl ?? '').trim().isNotEmpty)
        GSVideoSection(
          title: l10n.videoWatchArtisan,
          videoUrl: item.videoUrl!,
          label: item.name.resolve(locale),
        ),
      if (forSale.isNotEmpty) _ForSale(products: forSale),
      if (item.crafts.isNotEmpty)
        GSFeaturedSection(title: l10n.artisanSectionCrafts, items: item.crafts),
      if (otherWorks.isNotEmpty)
        GSFeaturedSection(
          title: forSale.isEmpty
              ? l10n.artisanSectionProducts
              : l10n.artisanMoreWorks,
          items: otherWorks,
        ),
      // Like contact details, shown only on a verified profile.
      if (item.hasSupportInfo && !isDraft) ArtisanSupportCard(item: item),
      if (actions.isNotEmpty)
        ArtisanContactSection(actions: actions, enabled: consented),
      if (item.offersVisits && !isDraft)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.artisansVisitTitle, style: AppTextStyles.heritageH2),
            const SizedBox(height: AppSpacing.sm),
            const WorkshopVisitTips(),
          ],
        ),
      if (others.isNotEmpty) _MoreMakers(makers: others),
      if (item.references.isNotEmpty) GSReferences(references: item.references),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (topBanner != null) topBanner,
          if (isDraft) ...<Widget>[
            const GSDraftBadge(),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            l10n.artisanOverline,
            style: AppTextStyles.overline.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Semantics(
            header: true,
            child: Text(
              item.name.resolve(locale),
              style: AppTextStyles.heritageDisplay,
            ),
          ),
          if (alternateName != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              alternateName,
              style: AppTextStyles.title.copyWith(color: AppColors.mutedBrown),
            ),
          ],
          if (craft != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              craft,
              style: AppTextStyles.title.copyWith(color: AppColors.maroon),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _Glance(
            item: item,
            location: location,
            years: years,
            generations: generations,
            works: item.products.length,
          ),
          if (location != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => openExternal(
                  context,
                  mapsSearchUri(location),
                  failedMessage: l10n.placeMapsFailed,
                ),
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.placeOpenMaps),
              ),
            ),
          ],
          if (blocks.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            const GSCulturalDivider(),
            const SizedBox(height: AppSpacing.xl),
            ..._spaced(blocks),
          ],
        ],
      ),
    );
  }
}

/// Up to six other makers: the same craft first, then the same region.
List<ArtisanItem> _moreMakers(ArtisanItem me, List<ArtisanItem> all) {
  final String craft = craftKeyOf(me);
  final List<ArtisanItem> same = <ArtisanItem>[
    for (final ArtisanItem a in all)
      if (a.id != me.id && craft.isNotEmpty && craftKeyOf(a) == craft) a,
  ];
  final List<ArtisanItem> near = <ArtisanItem>[
    for (final ArtisanItem a in all)
      if (a.id != me.id &&
          !same.contains(a) &&
          me.region != null &&
          a.region == me.region)
        a,
  ];
  return <ArtisanItem>[...same, ...near].take(6).toList();
}

/// The maker's facts in one card: craft, village, region, years,
/// generations, works and languages, only those that are known.
class _Glance extends StatelessWidget {
  const _Glance({
    required this.item,
    required this.location,
    required this.years,
    required this.generations,
    required this.works,
  });

  final ArtisanItem item;
  final String? location;
  final int? years;
  final int? generations;
  final int works;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? languages = item.languages?.resolve(locale);
    final List<(IconData, String, String)> rows = <(IconData, String, String)>[
      if (location != null)
        (Icons.place_outlined, l10n.artisanFactPlace, location!),
      if (item.region != null)
        (Icons.map_outlined, l10n.artisanFactRegion, item.region!.label(l10n)),
      if (years != null)
        (
          Icons.hourglass_bottom_rounded,
          l10n.artisanFactYears,
          l10n.artisanYears(years!),
        ),
      if (generations != null)
        (
          Icons.family_restroom_rounded,
          l10n.artisanFactFamily,
          l10n.artisanGenerations(generations!),
        ),
      if (works > 0)
        (
          Icons.collections_outlined,
          l10n.artisanFactWorks,
          l10n.artisansWorks(works),
        ),
      if (languages != null && languages.trim().isNotEmpty)
        (Icons.translate_rounded, l10n.artisanFactLanguages, languages),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSCraftBand(pattern: craftPatternFor(item.craft?.en), height: 8),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.artisanAtGlance,
                  style: AppTextStyles.overline.copyWith(
                    color: AppColors.maroon,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final (IconData icon, String label, String value) in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(icon, size: 20, color: AppColors.maroon),
                        const SizedBox(width: AppSpacing.sm),
                        SizedBox(
                          width: 96,
                          child: Text(
                            label,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            value,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Their works in the Haat bazaar, with prices, and a way to see them all.
class _ForSale extends StatelessWidget {
  const _ForSale({required this.products});

  final List<ProductItem> products;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(l10n.artisanForSale, style: AppTextStyles.heritageH2),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.artisanForSaleSub(products.length),
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.sm),
        ListingShelf(products: products),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => context.push(AppRoutes.shop),
            icon: const Icon(Icons.storefront_outlined),
            label: Text(l10n.artisanAllInBazaar),
          ),
        ),
      ],
    );
  }
}

/// Other makers of the same craft or region, as small cards.
class _MoreMakers extends StatelessWidget {
  const _MoreMakers({required this.makers});

  final List<ArtisanItem> makers;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(l10n.artisanMoreMakers, style: AppTextStyles.heritageH2),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: makers.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext c, int i) {
              final ArtisanItem a = makers[i];
              final String name = a.name.resolve(locale);
              return SizedBox(
                width: 140,
                child: Material(
                  color: AppColors.warmWhite,
                  borderRadius: AppRadius.cardBorder,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.artisanItem(a.id)),
                    child: Column(
                      children: <Widget>[
                        GSCraftBand(
                          pattern: craftPatternFor(a.craft?.en),
                          height: 8,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox.square(
                          dimension: 64,
                          child: ArtisanMonogram(
                            name: name,
                            color: a.region == null
                                ? AppColors.maroon
                                : visaInk(a.region!),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          child: Column(
                            children: <Widget>[
                              Text(
                                name,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (a.craft != null)
                                Text(
                                  a.craft!.resolve(locale),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.maroon,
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
            },
          ),
        ),
      ],
    );
  }
}
