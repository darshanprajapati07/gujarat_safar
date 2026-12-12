import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/content_policy.dart';
import '../../../core/utils/video_source.dart';
import '../../../core/widgets/gs_draft_badge.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_references.dart';
// import '../../../core/widgets/gs_text_section.dart';
import '../../../core/widgets/video/gs_video_player.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/video_item.dart';
import '../../saved/application/saved_video_controller.dart';
import '../../../core/widgets/gs_save_icon.dart';
import '../../../core/utils/share_content.dart';
// import '../../../models/saved_item.dart';
// import '../../saved/presentation/saved_backfill.dart';
//
/// The detail page for one [VideoItem]. No loading or publishing checks here
/// (see VideoDetailScreen), so the debug preview can reuse it. The caller
/// supplies the textile background.
class VideoDetailView extends ConsumerWidget {
  const VideoDetailView({super.key, required this.item, this.banner});

  final VideoItem item;
  final Widget? banner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final bool saved = ref.watch(
      savedVideoIdsProvider.select((Set<String> ids) => ids.contains(item.id)),
    );

    String? text(LocalizedText? value) {
      final String? resolved = value?.resolve(locale);
      return (resolved == null || resolved.trim().isEmpty) ? null : resolved;
    }

    final Widget? topBanner = banner;
    final String title = item.title.resolve(locale);
    final String? alternate = item.title.alternate(locale);
    final String? description = text(item.description);
    final String? transcript = text(item.transcript);
    final Duration? duration = item.duration;
    final bool isDraft = !ContentPolicy.isPublishable(item.status);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        actions: <Widget>[
          Builder(
            builder: (BuildContext anchor) => IconButton(
              tooltip: l10n.share,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => shareContent(
                anchor,
                text: buildShareText(
                  context,
                  title: item.title,
                  excerpt: item.description,
                ),
                subject: item.title.resolve(Localizations.localeOf(context)),
              ),
            ),
          ),
          IconButton(
            tooltip: saved ? l10n.cultureUnsave : l10n.cultureSave,
            icon: GSSaveIcon(saved: saved),
            onPressed: () =>
                ref.read(savedVideoIdsProvider.notifier).toggle(item.id, title: item.title),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xs,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          if (topBanner != null) topBanner,
          GSVideoPlayer(
            videoUrl: item.videoUrl,
            posterUrl: item.posterUrl,
            label: title,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isDraft) ...<Widget>[
            const GSDraftBadge(),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            l10n.videoOverline,
            style: AppTextStyles.overline.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.heritageH1),
          ),
          if (alternate != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              alternate,
              style: AppTextStyles.title.copyWith(color: AppColors.mutedBrown),
            ),
          ],
          if (duration != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Chip(
                avatar: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(formatDuration(duration)),
              ),
            ),
          ],
          if (description != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Text(description, style: AppTextStyles.bodyLarge),
          ],
          if (transcript != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text(
                  l10n.videoTranscript,
                  style: AppTextStyles.heritageH3,
                ),
                children: <Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(transcript, style: AppTextStyles.bodyLarge),
                  ),
                ],
              ),
            ),
          ],
          if (item.related.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xxl),
            GSFeaturedSection(
              title: l10n.videoRelatedTo,
              items: item.related,
            ),
          ],
          if (item.references.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xxl),
            GSReferences(references: item.references),
          ],
        ],
      ),
    );
  }
}