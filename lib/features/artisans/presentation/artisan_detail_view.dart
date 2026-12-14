import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gs_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../core/widgets/gs_draft_badge.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_medallion.dart';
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
import '../../../core/widgets/gs_icon_line.dart';
import '../../../core/widgets/video/gs_video_section.dart';
import '../../../core/widgets/gs_photo_gallery.dart';
import '../../../core/widgets/gs_detail_scaffold.dart';
import '../../../core/utils/share_content.dart';
import '../../trips/presentation/add_to_trip.dart';
import '../../../models/trip.dart';
import '../../suggestions/domain/suggestion.dart';

// import '../../../models/saved_item.dart';
// import '../../saved/presentation/saved_backfill.dart';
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

    final Widget image = url == null
        ? const _HeroPlaceholder()
        : GSNetworkImage(
            url: url,
            decodeWidth: ArtisanConstants.heroDecodeWidth,
            width: double.infinity,
            alignment: Alignment.topCenter,
            placeholder: const _HeroPlaceholder(),
          );
    if (description == null) return image;
    return Semantics(image: true, label: description, child: image);
  }
}

class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.lightMaroon,
      child: Center(
        child: GSMedallion(icon: Icons.person_outline_rounded, size: 96),
      ),
    );
  }
}

class _Body extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Widget? topBanner = banner;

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
      if (item.crafts.isNotEmpty)
        GSFeaturedSection(title: l10n.artisanSectionCrafts, items: item.crafts),
      if (item.products.isNotEmpty)
        GSFeaturedSection(
          title: l10n.artisanSectionProducts,
          items: item.products,
        ),
      // Like contact details, shown only on a verified profile.
      if (item.hasSupportInfo && !isDraft) ArtisanSupportCard(item: item),
      if (actions.isNotEmpty)
        ArtisanContactSection(actions: actions, enabled: consented),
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
            const SizedBox(height: AppSpacing.sm),
            GSIconLine(icon: Icons.brush_outlined, text: craft),
          ],
          if (location != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            GSIconLine(icon: Icons.place_outlined, text: location),
          ],
          if (years != null || generations != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                if (years != null) Chip(label: Text(l10n.artisanYears(years))),
                if (generations != null)
                  Chip(label: Text(l10n.artisanGenerations(generations))),
              ],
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
