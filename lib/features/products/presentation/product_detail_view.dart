import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shop/presentation/buy_bar.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../core/widgets/gs_draft_badge.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_icon_line.dart';
import '../../../core/widgets/gs_medallion.dart';
import '../../../core/widgets/gs_references.dart';
import '../../../core/widgets/gs_text_section.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/artisan_contact.dart';
import '../../../models/artisan_item.dart';
import '../../../models/gallery_image.dart';
import '../../../models/localized_text.dart';
import '../../../models/product_availability.dart';
import '../../../models/product_item.dart';
import '../../artisans/domain/contact_links.dart';
import '../../artisans/presentation/widgets/artisan_contact_section.dart';
import '../../saved/application/saved_product_controller.dart';
import '../product_constants.dart';
import '../../../models/featured_item.dart';
import '../../../core/widgets/gs_photo_gallery.dart';
import '../../../core/widgets/gs_detail_scaffold.dart';
import '../../../core/utils/share_content.dart';
import '../../suggestions/domain/suggestion.dart';
import '../../shop/presentation/shop_widgets.dart';

// import '../../../models/saved_item.dart';
// import '../../saved/presentation/saved_backfill.dart';
// /// The detail page for one [ProductItem]. It does no loading or publishing
/// checks itself (see ProductDetailScreen), so the debug preview can reuse
/// it. The caller supplies the textile background.
class ProductDetailView extends ConsumerWidget {
  const ProductDetailView({
    super.key,
    required this.item,
    this.contactArtisan,
    this.banner,
    this.previewCommerce = false,
  });

  final ProductItem item;

  /// The maker's record, used only for the consent-gated contact card.
  final ArtisanItem? contactArtisan;

  /// Shown above the name. Used by the debug preview's TEST DATA banner.
  final Widget? banner;

  /// DEBUG PREVIEW ONLY. Shows price, availability and contact even on an
  /// unverified record, with contact buttons disabled. Never set this in
  /// product code.
  final bool previewCommerce;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved = ref.watch(
      savedProductIdsProvider.select(
        (Set<String> ids) => ids.contains(item.id),
      ),
    );
    final double heroHeight =
        (MediaQuery.sizeOf(context).width * ProductConstants.heroAspect).clamp(
          ProductConstants.heroMinHeight,
          ProductConstants.heroMaxHeight,
        );

    return GSDetailScaffold(
      suggestTarget: SuggestionTarget(
        collection: 'products',
        id: item.id,
        title: item.name.resolve(Localizations.localeOf(context)),
      ),
      shareText: buildShareText(
        context,
        title: item.name,
        subtitle: item.location,
        excerpt: item.description,
      ),
      shareSubject: item.name.resolve(Localizations.localeOf(context)),
      hero: _Hero(image: item.images.firstOrNull),
      heroHeight: heroHeight,
      saved: saved,
      onToggleSave: () => ref
          .read(savedProductIdsProvider.notifier)
          .toggle(item.id, title: item.name),
      body: _Body(
        item: item,
        contactArtisan: contactArtisan,
        banner: banner,
        previewCommerce: previewCommerce,
      ),
      // Kept in reach while reading: only for a verified item the maker sells.
      bottomBar:
          ContentPolicy.canShowPrice(item.status) &&
              (item.canBuy || item.buyElsewhere)
          ? ProductBuyBar(product: item)
          : null,
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.image});

  final GalleryImage? image;

  @override
  Widget build(BuildContext context) {
    final String? url = image?.url;
    final String? description = image?.description?.resolve(
      Localizations.localeOf(context),
    );

    final Widget picture = url == null
        ? const _HeroPlaceholder()
        : GSNetworkImage(
            url: url,
            decodeWidth: ProductConstants.heroDecodeWidth,
            width: double.infinity,
            placeholder: const _HeroPlaceholder(),
          );

    if (description == null) return picture;
    return Semantics(image: true, label: description, child: picture);
  }
}

class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.lightMaroon,
      child: Center(
        child: GSMedallion(icon: Icons.inventory_2_outlined, size: 96),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.item,
    required this.contactArtisan,
    required this.banner,
    required this.previewCommerce,
  });

  final ProductItem item;
  final ArtisanItem? contactArtisan;
  final Widget? banner;
  final bool previewCommerce;

  static List<Widget> _spaced(List<Widget> widgets) => <Widget>[
    for (int i = 0; i < widgets.length; i++) ...<Widget>[
      if (i > 0) const SizedBox(height: AppSpacing.xxl),
      widgets[i],
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Widget? topBanner = banner;

    String? text(LocalizedText? value) {
      final String? resolved = value?.resolve(locale);
      return (resolved == null || resolved.trim().isEmpty) ? null : resolved;
    }

    final String? alternateName = item.name.alternate(locale);
    final String? category = text(item.craftCategory);
    final String? location = text(item.location);
    final bool isDraft = !ContentPolicy.isPublishable(item.status);

    // Price and availability: verified products only (preview aside).
    final bool commerceVisible =
        ContentPolicy.canShowPrice(item.status) || previewCommerce;
    final bool buyable = commerceVisible && item.priceInr != null;
    final String? price = (commerceVisible && !buyable)
        ? text(item.price)
        : null;
    final ProductAvailability? availability =
        (commerceVisible && item.availability != ProductAvailability.unknown)
        ? item.availability
        : null;

    // Contact comes from the maker's record: consent AND verification.
    final ArtisanItem? maker = contactArtisan;
    final ArtisanContact? contact = maker?.contact;
    final bool consented =
        maker != null &&
        ContentPolicy.canShowContact(
          maker.status,
          consent: maker.contactConsent,
        );
    final List<ContactAction> actions =
        (contact != null && (consented || previewCommerce))
        ? ContactLinks.actionsFor(
            contact,
            message: l10n.supportMessageProduct(
              maker!.name.resolve(locale),
              item.name.resolve(locale),
            ),
            subject: item.name.resolve(locale),
          )
        : const <ContactAction>[];

    final List<(String, String?)> texts = <(String, String?)>[
      (l10n.cultureSectionAbout, text(item.description)),
    ];
    final List<(String, String?)> laterTexts = <(String, String?)>[
      (l10n.productSectionMaking, text(item.makingProcess)),
      (l10n.productSectionBackground, text(item.culturalBackground)),
    ];
    final List<GalleryImage> morePhotos = item.images.skip(1).toList();

    final List<Widget> blocks = <Widget>[
      for (final (String title, String? body) in texts)
        if (body != null) GSTextSection(title: title, body: body),
      if (item.materials.isNotEmpty)
        _Materials(
          title: l10n.productSectionMaterials,
          materials: item.materials,
        ),
      for (final (String title, String? body) in laterTexts)
        if (body != null) GSTextSection(title: title, body: body),
      if (morePhotos.isNotEmpty)
        GSPhotoGallery(title: l10n.productSectionPhotos, images: morePhotos),
      if (item.artisan != null)
        GSFeaturedSection(
          title: l10n.productSectionMaker,
          items: <FeaturedItem>[item.artisan!],
        ),
      if (item.craft != null)
        GSFeaturedSection(
          title: l10n.productSectionCraft,
          items: <FeaturedItem>[item.craft!],
        ),
      if (maker != null && ContentPolicy.isPublishable(maker.status))
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.shopMeetTitle, style: AppTextStyles.heritageH3),
            const SizedBox(height: AppSpacing.sm),
            MakerCardBody(
              artisan: maker,
              productName: item.name.resolve(locale),
            ),
          ],
        )
      else if (actions.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.productContactHint,
              style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
            ),
            const SizedBox(height: AppSpacing.sm),
            ArtisanContactSection(actions: actions, enabled: consented),
          ],
        ),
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
            l10n.productOverline,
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
          if (category != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            GSIconLine(icon: Icons.brush_outlined, text: category),
          ],
          if (location != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            GSIconLine(icon: Icons.place_outlined, text: location),
          ],
          if (price != null || availability != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                if (price != null)
                  Text(
                    price,
                    style: AppTextStyles.h3.copyWith(color: AppColors.maroon),
                  ),
                if (availability != null)
                  _AvailabilityChip(availability: availability),
              ],
            ),
          ],
          if (buyable) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            BuyBox(product: item, maker: maker),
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

/// Text plus icon, so availability is never shown by colour alone.
class _AvailabilityChip extends StatelessWidget {
  const _AvailabilityChip({required this.availability});

  final ProductAvailability availability;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (IconData icon, String label) = switch (availability) {
      ProductAvailability.available => (
        Icons.check_circle_outline_rounded,
        l10n.productAvailable,
      ),
      ProductAvailability.madeToOrder => (
        Icons.handyman_outlined,
        l10n.productMadeToOrder,
      ),
      ProductAvailability.unavailable => (
        Icons.block_rounded,
        l10n.productUnavailable,
      ),
      // Never displayed; the caller filters it out.
      ProductAvailability.unknown => (Icons.help_outline_rounded, ''),
    };
    return Chip(
      avatar: Icon(icon, size: 18, color: AppColors.maroon),
      label: Text(label),
    );
  }
}

class _Materials extends StatelessWidget {
  const _Materials({required this.title, required this.materials});

  final String title;
  final List<LocalizedText> materials;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(title, style: AppTextStyles.heritageH3),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final LocalizedText m in materials)
              Chip(label: Text(m.resolve(locale))),
          ],
        ),
      ],
    );
  }
}
