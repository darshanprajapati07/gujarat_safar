import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../application/reading_progress.dart';
import '../domain/people.dart';
import 'people_art.dart';
import 'people_presentation.dart';

/// A row for one tale: a small leaf of paper, the title, the book, how long
/// it takes and how far it has been read.
class TaleTile extends ConsumerWidget {
  const TaleTile({super.key, required this.tale, this.showBook = true});

  final TaleRef tale;
  final bool showBook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final TaleProgress? p = ref.watch(
      readingProgressProvider.select((ReadingState s) => s.tales[tale.id]),
    );
    final String sub = <String>[
      if (showBook && tale.bookTitle != null) tale.bookTitle!.resolve(locale),
      if (tale.minutes case final int m) l10n.psMinutes(m),
    ].join(' · ');
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => context.push(AppRoutes.storyItem(tale.id)),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              _Leaf(done: p?.finished ?? false),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      tale.title.resolve(locale),
                      style: AppTextStyles.heritageH3.copyWith(fontSize: 16),
                    ),
                    if (sub.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          sub,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      ),
                    if (p != null && !p.finished && p.fraction > 0.02)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxs),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: p.fraction,
                            minHeight: 4,
                            color: AppColors.terracotta,
                            backgroundColor: AppColors.lightGold,
                            semanticsLabel: l10n.psPercentRead(
                              (p.fraction * 100).round(),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (p?.finished ?? false)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.xs),
                  child: Text(
                    l10n.psFinishedMark,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.green,
                    ),
                  ),
                ),
              const Icon(Icons.chevron_right, color: AppColors.mutedBrown),
            ],
          ),
        ),
      ),
    );
  }
}

/// A leaf of handmade paper; a red tick once the tale is read.
class _Leaf extends StatelessWidget {
  const _Leaf({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 46,
    decoration: BoxDecoration(
      color: AppColors.lightGold,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                width: i == 3 ? 14 : 22,
                height: 2,
                color: AppColors.mutedBrown.withValues(alpha: 0.45),
              ),
          ],
        ),
        if (done)
          const Positioned(
            right: 1,
            bottom: 1,
            child: Icon(Icons.check_circle, size: 16, color: AppColors.green),
          ),
      ],
    ),
  );
}

/// A person: their seal, name, what they're remembered for and their years.
class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.entry});

  final PsEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String sub = personSubtitle(context, entry);
    final String? place = entry.info.birthplace?.resolve(locale);
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => context.push(AppRoutes.cultureItem(entry.id)),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              GSPersonSeal(entry: entry, size: 52),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      entry.title.resolve(locale),
                      style: AppTextStyles.heritageH3.copyWith(fontSize: 16),
                    ),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (place != null)
                      Text(
                        place,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (entry.info.legend)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.psLegendBadge,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.maroon,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.mutedBrown),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small card for a horizontal row of people.
class PersonCard extends StatelessWidget {
  const PersonCard({super.key, required this.entry, this.width = 140});

  final PsEntry entry;
  final double width;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final String sub = personSubtitle(context, entry);
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.cultureItem(entry.id)),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: <Widget>[
                GSPersonSeal(entry: entry, size: 60),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  entry.title.resolve(locale),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.heritageH3.copyWith(fontSize: 14),
                ),
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A short tale as a card: a page with its title and reading time.
class TaleCard extends StatelessWidget {
  const TaleCard({super.key, required this.tale, this.width = 168});

  final TaleRef tale;
  final double width;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.storyItem(tale.id)),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.auto_stories_outlined,
                  color: AppColors.maroon,
                  size: 20,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  tale.title.resolve(locale),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.heritageH3.copyWith(fontSize: 15),
                ),
                const Spacer(),
                if (tale.bookTitle != null)
                  Text(
                    tale.bookTitle!.resolve(locale),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                if (tale.minutes case final int m)
                  Text(
                    l10n.psMinutes(m),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.terracotta,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
