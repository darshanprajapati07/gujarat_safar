import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gs_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../core/widgets/gs_detail_scaffold.dart';
import '../../../core/widgets/gs_draft_badge.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_icon_line.dart';
import '../../../core/widgets/gs_medallion.dart';
import '../../../core/widgets/gs_references.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/story_item.dart';
import '../../saved/application/saved_story_controller.dart';
import '../story_constants.dart';
import '../../../core/widgets/gs_photo_gallery.dart';
import '../../../core/utils/share_content.dart';
import '../../audio/presentation/audio_tracks.dart';
import '../../audio/presentation/listen_widgets.dart';
import '../../audio/domain/audio_track.dart';
import '../../suggestions/domain/suggestion.dart';

// import '../../../models/saved_item.dart';
// import '../../saved/presentation/saved_backfill.dart';
/// The detail page for one [StoryItem]. No loading or publishing checks here
/// (see StoryDetailScreen), so the debug preview can reuse it. The caller
/// supplies the textile background.
class StoryDetailView extends ConsumerWidget {
  const StoryDetailView({super.key, required this.item, this.banner});

  final StoryItem item;
  final Widget? banner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved = ref.watch(
      savedStoryIdsProvider.select((Set<String> ids) => ids.contains(item.id)),
    );
    final double heroHeight =
        (MediaQuery.sizeOf(context).width * StoryConstants.heroAspect).clamp(
          StoryConstants.heroMinHeight,
          StoryConstants.heroMaxHeight,
        );

    return GSDetailScaffold(
      suggestTarget: SuggestionTarget(
        collection: 'stories',
        id: item.id,
        title: item.title.resolve(Localizations.localeOf(context)),
      ),
      shareText: buildShareText(
        context,
        title: item.title,
        subtitle: item.location,
        excerpt: item.summary,
      ),
      shareSubject: item.title.resolve(Localizations.localeOf(context)),
      hero: _Hero(item: item),
      heroHeight: heroHeight,
      saved: saved,
      onToggleSave: () => ref
          .read(savedStoryIdsProvider.notifier)
          .toggle(item.id, title: item.title),
      body: _Body(item: item, banner: banner),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.item});

  final StoryItem item;

  @override
  Widget build(BuildContext context) {
    final String? url = item.imageUrl;
    final String? description = item.imageDescription?.resolve(
      Localizations.localeOf(context),
    );

    final Widget image = url == null
        ? const ColoredBox(
            color: AppColors.lightMaroon,
            child: Center(
              child: GSMedallion(icon: Icons.auto_stories_outlined, size: 96),
            ),
          )
        : GSNetworkImage(
            url: url,
            decodeWidth: StoryConstants.heroDecodeWidth,
            width: double.infinity,
          );

    if (description == null) return image;
    return Semantics(image: true, label: description, child: image);
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.item, required this.banner});

  final StoryItem item;
  final Widget? banner;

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

    final String? alternate = item.title.alternate(locale);
    final String? location = text(item.location);
    final String? summary = text(item.summary);
    final bool isDraft = !ContentPolicy.isPublishable(item.status);
    final List<String> paragraphs = <String>[
      for (final LocalizedText p in item.body)
        if (text(p) != null) text(p)!,
    ];

    final AudioTrack? listen = storyTrack(context, item);
    final List<Widget> blocks = <Widget>[
      if (listen != null) ListenCard(track: listen),
      if (summary != null || paragraphs.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (summary != null)
              Text(
                summary,
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            for (final String p in paragraphs) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(p, style: AppTextStyles.bodyLarge),
            ],
          ],
        ),
      if (item.photos.isNotEmpty)
        GSPhotoGallery(title: l10n.productSectionPhotos, images: item.photos),
      if (item.videos.isNotEmpty)
        GSFeaturedSection(title: l10n.storySectionVideos, items: item.videos),
      if (item.crafts.isNotEmpty)
        GSFeaturedSection(title: l10n.catCrafts, items: item.crafts),
      if (item.artisans.isNotEmpty)
        GSFeaturedSection(
          title: l10n.regionSectionArtisans,
          items: item.artisans,
        ),
      if (item.places.isNotEmpty)
        GSFeaturedSection(title: l10n.cultureSectionPlaces, items: item.places),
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
            l10n.storyOverline,
            style: AppTextStyles.overline.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Semantics(
            header: true,
            child: Text(
              item.title.resolve(locale),
              style: AppTextStyles.heritageDisplay,
            ),
          ),
          if (alternate != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              alternate,
              style: AppTextStyles.title.copyWith(color: AppColors.mutedBrown),
            ),
          ],
          if (location != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            GSIconLine(icon: Icons.place_outlined, text: location),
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
