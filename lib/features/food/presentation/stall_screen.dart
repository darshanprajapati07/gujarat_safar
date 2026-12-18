import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../core/widgets/gs_detail_loader.dart';
import '../../../core/widgets/gs_detail_scaffold.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_photo_gallery.dart';
import '../../../core/widgets/gs_references.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/gs_text_section.dart';
import '../../../core/widgets/video/gs_youtube_player.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/food_stall.dart';
import '../../../models/localized_text.dart';
import '../../../models/trip.dart';
import '../../events/application/events_providers.dart' show todayProvider;
import '../../suggestions/domain/suggestion.dart';
import '../../trips/presentation/add_to_trip.dart';
import '../application/stall_providers.dart';
import 'stall_widgets.dart';

class StallScreen extends ConsumerWidget {
  const StallScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      GSDetailLoader<FoodStall>(
        value: ref.watch(stallProvider(id)),
        statusOf: (FoodStall s) => s.status,
        onRetry: () => ref.invalidate(stallProvider(id)),
        skeletonHeight: 240,
        builder: (FoodStall s) => StallDetailView(stall: s),
      );
}

class StallDetailView extends ConsumerWidget {
  const StallDetailView({super.key, required this.stall});

  final FoodStall stall;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final FoodStall s = stall;
    String? text(LocalizedText? t) => t?.resolve(locale);
    final String name = s.name.resolve(locale);
    final String? alternate = s.name.alternate(locale);
    final String? city = text(s.city);
    final int years = s.since == null
        ? 0
        : ref.watch(todayProvider).year - s.since!;
    final List<(IconData, String, String)> facts = <(IconData, String, String)>[
      if (text(s.address) ?? city case final String v)
        (Icons.place_outlined, l10n.stallAddress, v),
      if (text(s.timings) case final String v)
        (Icons.schedule_rounded, l10n.placeTimings, v),
      if (s.since case final int v)
        (
          Icons.history_rounded,
          l10n.stallSinceLabel,
          years > 1 ? '$v · ${l10n.stallYears(years)}' : '$v',
        ),
      if (text(s.founder) case final String v)
        (Icons.emoji_events_outlined, l10n.stallFounder, v),
      if (text(s.runBy) case final String v)
        (Icons.person_outline_rounded, l10n.stallRunBy, v),
      if (text(s.branches) case final String v)
        (Icons.store_mall_directory_outlined, l10n.stallBranches, v),
    ];
    final List<FoodStall> nearby = <FoodStall>[
      for (final FoodStall o
          in ref.watch(stallsProvider).value ?? const <FoodStall>[])
        if (o.id != s.id && s.city != null && o.city?.gu == s.city!.gu) o,
    ].take(8).toList();

    return GSDetailScaffold(
      suggestTarget: SuggestionTarget(
        collection: 'stalls',
        id: s.id,
        title: name,
      ),
      hero: StallPicture(stall: s, large: true, animate: true),
      heroHeight: (MediaQuery.sizeOf(context).width * 0.72).clamp(240.0, 380.0),
      onAddToTrip: () => showAddToTrip(
        context,
        ref,
        TripStop(
          kind: TripStopKind.stall,
          id: s.id,
          title: s.name,
          location: s.city,
          mapQuery: s.mapsText,
          image: s.image,
        ),
      ),
      shareText: buildShareText(
        context,
        title: s.name,
        subtitle: s.address ?? s.city,
        excerpt: s.famousFor,
      ),
      shareSubject: name,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xl,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              <String>[l10n.stallKind, ?city].join(' · ').toUpperCase(),
              style: AppTextStyles.overline.copyWith(
                color: AppColors.terracotta,
              ),
            ),
            Semantics(
              header: true,
              child: Text(name, style: AppTextStyles.heritageDisplay),
            ),
            if (alternate != null)
              Text(
                alternate,
                style: AppTextStyles.title.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            if (text(s.famousFor) case final String famous) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _Famous(text: famous),
            ],
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                onPressed: () => openExternal(
                  context,
                  mapsSearchUri(s.mapsText),
                  failedMessage: l10n.placeMapsFailed,
                ),
                icon: const Icon(Icons.directions_rounded),
                label: Text(l10n.stallDirections),
              ),
            ),
            if (facts.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              _Facts(facts: facts),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.stallNote,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
            for (final (String title, String? body) in <(String, String?)>[
              (l10n.cultureSectionAbout, text(s.about)),
              (l10n.stallStory, text(s.story)),
            ])
              if (body != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const GSCulturalDivider(),
                const SizedBox(height: AppSpacing.xl),
                GSTextSection(title: title, body: body),
              ],
            if (s.dishes.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSFeaturedSection(title: l10n.stallDishes, items: s.dishes),
            ],
            if (s.watchVideos.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSWatchSection(
                title: l10n.stallWatch,
                videos: s.watchVideos,
                label: name,
              ),
            ],
            if (s.photos.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSPhotoGallery(title: l10n.stallPhotos, images: s.photos),
            ],
            if (nearby.isNotEmpty && city != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSSectionHeader(title: l10n.stallNearby(city)),
              const SizedBox(height: AppSpacing.sm),
              StallShelf(stalls: nearby),
            ],
            if (s.references.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSReferences(references: s.references),
            ],
          ],
        ),
      ),
    );
  }
}

/// What people come for, like a menu slate at the door.
class _Famous extends StatelessWidget {
  const _Famous({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.lightGold,
      borderRadius: AppRadius.cardBorder,
      border: Border.all(color: AppColors.gold),
    ),
    child: MergeSemantics(
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.restaurant_rounded,
            color: AppColors.maroon,
            size: 28,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppLocalizations.of(context).stallFamous,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                Text(
                  text,
                  style: AppTextStyles.title.copyWith(color: AppColors.maroon),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<(IconData, String, String)> facts;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: <Widget>[
        for (int i = 0; i < facts.length; i++) ...<Widget>[
          if (i > 0)
            const Divider(height: 1, indent: 52, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(facts[i].$1, size: 24, color: AppColors.maroon),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          facts[i].$2,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                        Text(
                          facts[i].$3,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
