import 'package:flutter/material.dart';

import '../../../models/food_stall.dart';
import '../../food/application/stall_providers.dart';
import '../../food/presentation/stall_widgets.dart' show WhereToEat;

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
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../saved/application/saved_culture_controller.dart';
import '../culture_constants.dart';
import '../../../core/widgets/gs_references.dart';
import '../../../core/widgets/gs_text_section.dart';
import '../../../core/widgets/video/gs_video_section.dart';
import '../../../core/widgets/video/gs_youtube_player.dart';
import '../../../core/widgets/gs_detail_scaffold.dart';
import '../../../core/utils/share_content.dart';
import '../../journey/presentation/visited_button.dart';
import 'place_visit_card.dart';
import '../../trips/presentation/add_to_trip.dart';
import '../../../models/trip.dart';
import '../../audio/presentation/audio_tracks.dart';
import '../../audio/presentation/listen_widgets.dart';
import '../../audio/domain/audio_track.dart';
import '../../suggestions/domain/suggestion.dart';
import '../../dance/presentation/dance_art.dart';
import '../../dance/presentation/dance_detail_sections.dart';
import '../../food/presentation/food_art.dart';
import '../../food/presentation/food_detail_sections.dart';
import '../../literature/presentation/literature_detail_sections.dart';
import '../../festivals/presentation/festival_detail_sections.dart';
import '../../heritage/presentation/heritage_detail_sections.dart';
import '../../local_products/presentation/lp_detail_sections.dart';
import '../../people/presentation/people_detail_sections.dart';
import '../../places/presentation/places_detail_sections.dart';

// import '../../../models/saved_item.dart';
// import '../../saved/presentation/saved_backfill.dart';
/// The detail page for one [CultureItem]. It does no loading or publishing
/// checks itself (see CultureDetailScreen), so it can also render the debug
/// preview. The caller supplies the textile background.
class CultureDetailView extends ConsumerWidget {
  const CultureDetailView({super.key, required this.item, this.banner});

  final CultureItem item;

  /// Shown above the title. Used by the debug preview's TEST DATA banner.
  final Widget? banner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved = ref.watch(
      savedCultureIdsProvider.select(
        (Set<String> ids) => ids.contains(item.id),
      ),
    );
    final double heroHeight =
        (MediaQuery.sizeOf(context).width * CultureConstants.heroAspect).clamp(
          CultureConstants.heroMinHeight,
          CultureConstants.heroMaxHeight,
        );

    return GSDetailScaffold(
      suggestTarget: SuggestionTarget(
        collection: 'culture',
        id: item.id,
        title: item.title.resolve(Localizations.localeOf(context)),
      ),
      shareText: buildShareText(
        context,
        title: item.title,
        subtitle: item.location,
        excerpt: item.about,
      ),
      shareSubject: item.title.resolve(Localizations.localeOf(context)),
      onAddToTrip: () => showAddToTrip(
        context,
        ref,
        TripStop(
          kind: TripStopKind.culture,
          id: item.id,
          title: item.title,
          location: item.location,
          mapQuery: item.mapQuery,
          isPlace: item.isVisitable,
          image: item.imageUrl,
        ),
      ),
      hero: _Hero(item: item),
      heroHeight: heroHeight,
      saved: saved,
      onToggleSave: () => ref
          .read(savedCultureIdsProvider.notifier)
          .toggle(item.id, title: item.title),
      body: _Body(item: item, banner: banner),
    );
  }
}

/// Round button with a light backing so it stays visible over any photo.
// /// The 48 px size is also the tap target.
// class _RoundButton extends StatelessWidget {
//   const _RoundButton({
//     required this.tooltip,
//     required this.icon,
//     required this.onPressed,
//   });
//
//   final String tooltip;
//   final Widget icon;
//   final VoidCallback onPressed;
//
//   @override
//   Widget build(BuildContext context) {
//     return IconButton(
//       tooltip: tooltip,
//       icon: icon,
//       onPressed: onPressed,
//       style: IconButton.styleFrom(
//         backgroundColor: AppColors.warmWhite.withValues(alpha: 0.92),
//         foregroundColor: AppColors.deepBrown,
//       ),
//     );
//   }
// }

class _Hero extends StatelessWidget {
  const _Hero({required this.item});

  final CultureItem item;

  @override
  Widget build(BuildContext context) {
    final String? url = item.imageUrl;
    final String? description = item.imageDescription?.resolve(
      Localizations.localeOf(context),
    );

    final Widget placeholder = item.dance != null
        ? GSDanceScene(info: item.dance!, animate: url == null)
        : item.food != null
        ? GSDishScene(info: item.food!, animate: url == null)
        : item.literature != null
        ? GSLitHeroArt(item: item)
        : item.festival != null
        ? GSFestHeroArt(item: item)
        : item.heritage != null
        ? GSHerHeroArt(item: item)
        : item.place != null
        ? GSPlaceHeroArt(item: item)
        : item.people != null
        ? GSPeopleHeroArt(item: item)
        : item.localProduct != null
        ? GSLpHeroArt(item: item)
        : const _HeroPlaceholder();
    final Widget image = url == null
        ? placeholder
        : GSNetworkImage(
            url: url,
            fit: BoxFit.cover,
            width: double.infinity,
            decodeWidth: CultureConstants.heroDecodeWidth,
            placeholder: placeholder,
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
      child: Center(child: GSMedallion(icon: Icons.image_outlined, size: 96)),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.item, required this.banner});

  final CultureItem item;
  final Widget? banner;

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

    String? text(LocalizedText? value) {
      final String? resolved = value?.resolve(locale);
      return (resolved == null || resolved.trim().isEmpty) ? null : resolved;
    }

    final String? alternateTitle = item.title.alternate(locale);
    final String? location = text(item.location);
    final bool isDance = item.dance != null;
    final bool isFood = item.food != null;
    final bool isLit = item.literature != null;
    final bool isFest = item.festival != null;
    final bool isHer = item.heritage != null;
    final bool isPl = item.place != null;
    final bool isPs = item.people != null;
    final bool isLp = item.localProduct != null;
    final List<FoodStall> stalls = isFood
        ? ref.watch(stallsOfFoodProvider(item.id)).value ?? const <FoodStall>[]
        : const <FoodStall>[];
    final bool isDraft = !ContentPolicy.isPublishable(item.status);

    final List<(String, String?)> texts = <(String, String?)>[
      (l10n.cultureSectionAbout, text(item.about)),
      (l10n.cultureSectionHistory, text(item.history)),
      (
        item.isVisitable
            ? l10n.placeSectionHighlights
            : isDance
            ? l10n.danceSectionHow
            : l10n.cultureSectionHowMade,
        text(item.howItsMade),
      ),
      (l10n.cultureSectionSignificance, text(item.significance)),
    ];
    final List<(String, List<FeaturedItem>)> related =
        <(String, List<FeaturedItem>)>[
          (
            isDance
                ? l10n.danceSectionPeople
                : isFood
                ? l10n.foodSectionCooks
                : l10n.cultureSectionMaker,
            item.makers,
          ),
          (l10n.cultureSectionProducts, item.products),
          (l10n.cultureSectionPlaces, item.places),
          // People & stories list their tales in their own section.
          if (!isPs) (l10n.cultureSectionStories, item.stories),
        ];

    final List<Widget> textSections = <Widget>[
      for (final (String title, String? body) in texts)
        if (body != null) GSTextSection(title: title, body: body),
    ];
    final List<Widget> relatedSections = <Widget>[
      for (final (String title, List<FeaturedItem> items) in related)
        if (items.isNotEmpty) GSFeaturedSection(title: title, items: items),
    ];

    Widget watch(String title) => GSWatchSection(
      title: title,
      videos: item.watchVideos,
      label: item.title.resolve(locale),
    );
    final AudioTrack? listen = cultureTrack(context, item);
    final List<Widget> blocks = <Widget>[
      // A dance is best understood by watching it.
      if (isDance && item.watchVideos.isNotEmpty) watch(l10n.danceWatchTitle),
      if (listen != null) ListenCard(track: listen),
      if ((isDance ||
              isFood ||
              isLit ||
              isFest ||
              isHer ||
              isPl ||
              isPs ||
              isLp) &&
          textSections.isNotEmpty)
        textSections.first,
      if (isPs) ?peopleFacts(context, ref, item),
      if (isPs) ...peopleSections(item),
      if (isLit) ?litFacts(context, item),
      if (isFest) ?festFacts(context, item),
      if (isHer) ?herFacts(context, item, herThisYear(ref)),
      if (isHer) ...herSections(item),
      if (isPl) ?placeFacts(context, item, placeThisMonth(ref)),
      if (isPl) ...placeSections(item),
      if (isLp) ?lpFacts(context, item),
      if (isLp) ...lpSections(item),
      // How it is kept comes before its history.
      if (isFest) ...festSections(item),
      if (isDance) ?danceFacts(context, item),
      if (isFood) ?foodFacts(context, item),
      // The kitchen comes before the history book.
      if (isFood) ...foodSections(item),
      if (isFood && item.watchVideos.isNotEmpty) watch(l10n.foodWatchTitle),
      if (isFood && stalls.isNotEmpty) WhereToEat(stalls: stalls),
      if (isLit) ...litSections(item),
      ...textSections.skip(
        isDance || isFood || isLit || isFest || isHer || isPl || isPs || isLp
            ? 1
            : 0,
      ),
      if (isPs) ...peopleMore(item),
      if (isFest) ...festMore(item),
      if (isHer) ...herMore(item),
      if (isPl) ...placeMore(item),
      if (isLp) ...lpMore(item),
      if (isDance) ...danceSections(item),
      if (!isDance && !isFood && item.watchVideos.isNotEmpty)
        watch(item.isVisitable ? l10n.placeWatchVideo : l10n.videoWatchProcess),
    ];
    final String? videoUrl = item.videoUrl;
    if (videoUrl != null && videoUrl.trim().isNotEmpty) {
      blocks.add(
        GSVideoSection(
          title: item.isVisitable
              ? l10n.placeWatchVideo
              : isDance
              ? l10n.danceWatch
              : l10n.videoWatchProcess,
          learning: isDance,
          videoUrl: videoUrl,
          label: item.title.resolve(locale),
        ),
      );
    }
    if (textSections.isNotEmpty && relatedSections.isNotEmpty) {
      blocks.add(const GSCulturalDivider());
    }
    blocks.addAll(relatedSections);
    if (item.references.isNotEmpty) {
      blocks.add(GSReferences(references: item.references));
    }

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
          Semantics(
            header: true,
            child: Text(
              item.title.resolve(locale),
              style: AppTextStyles.heritageDisplay,
            ),
          ),
          if (alternateTitle != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              alternateTitle,
              style: AppTextStyles.title.copyWith(color: AppColors.mutedBrown),
            ),
          ],
          if (location != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.place_outlined,
                  size: 20,
                  color: AppColors.maroon,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    location,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (item.isVisitable) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PlaceMarkButtons(
                placeId: item.id,
                title: item.title,
                location: item.location,
                region: item.place?.region ?? item.heritage?.region,
                lat: item.place?.lat ?? item.heritage?.lat,
                lng: item.place?.lng ?? item.heritage?.lng,
                placeKind: item.place?.kind,
                heritageKind: item.heritage?.kind,
              ),
            ),
          ],
          if (isDance) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LearnedButton(danceId: item.id),
            ),
          ],
          if (isFood) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            FoodMarkButtons(foodId: item.id),
          ],
          if (isLit) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            LitTopBar(item: item),
          ],
          if (item.tags.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final LocalizedText tag in item.tags)
                  Chip(label: Text(tag.resolve(locale))),
              ],
            ),
          ],
          if (item.isVisitable) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            PlaceVisitCard(item: item),
          ],
          if (blocks.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            const GSCulturalDivider(),
            const SizedBox(height: AppSpacing.xl),
            ..._spaced(blocks),
          ],
          if (isDance) ...<Widget>[
            DanceLinks(danceId: item.id),
            MoreDances(item: item),
          ],
          if (isFood) FoodLinks(item: item),
        ],
      ),
    );
  }
}
//
// class _TextSection extends StatelessWidget {
//   const _TextSection({required this.title, required this.body});
//
//   final String title;
//   final String body;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: <Widget>[
//         Semantics(
//           header: true,
//           child: Text(title, style: AppTextStyles.heritageH3),
//         ),
//         const SizedBox(height: AppSpacing.xs),
//         Text(body, style: AppTextStyles.bodyLarge),
//       ],
//     );
//   }
// }

// class _References extends StatelessWidget {
//   const _References({required this.references});
//
//   final List<String> references;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: <Widget>[
//         Semantics(
//           header: true,
//           child: Text(
//             AppLocalizations.of(context).cultureSectionReferences,
//             style: AppTextStyles.title,
//           ),
//         ),
//         const SizedBox(height: AppSpacing.xs),
//         for (final String reference in references)
//           Padding(
//             padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
//             child: Text(
//               reference,
//               style:
//               AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
//             ),
//           ),
//       ],
//     );
//   }
// }
