import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/suggestions_providers.dart';
import '../domain/suggestion.dart';
import 'suggest_widgets.dart';

class MySuggestionsScreen extends ConsumerWidget {
  const MySuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<Suggestion>> list = ref.watch(mySuggestionsProvider);
    final bool hasItems = list.value?.isNotEmpty ?? false;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.mySuggestionsTitle)),
      floatingActionButton: hasItems
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.suggest),
              icon: const Icon(Icons.add_comment_outlined),
              label: Text(l10n.suggestTitle),
            )
          : null,
      body: GSKiteRefresh(
        semanticsLabel: l10n.commonLoading,
        onRefresh: () => ref.refresh(mySuggestionsProvider.future),
        child: list.when(
          loading: () =>
              Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading)),
          error: (Object e, StackTrace s) => ListView(
            children: <Widget>[
              GSEmptyState(
                icon: Icons.cloud_off_outlined,
                title: l10n.mySuggestionsLoadError,
                action: OutlinedButton(
                  onPressed: () => ref.invalidate(mySuggestionsProvider),
                  child: Text(l10n.homeRetry),
                ),
              ),
            ],
          ),
          data: (List<Suggestion> items) => items.isEmpty
              ? ListView(
                  children: <Widget>[
                    GSEmptyState(
                      icon: Icons.forum_outlined,
                      title: l10n.mySuggestionsEmpty,
                      message: l10n.mySuggestionsEmptyBody,
                      action: FilledButton.icon(
                        onPressed: () => context.push(AppRoutes.suggest),
                        icon: const Icon(Icons.add_comment_outlined),
                        label: Text(l10n.mySuggestionsFirst),
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.sm,
                    AppSpacing.screenHorizontal,
                    96,
                  ),
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const GSKairi(size: 16),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            l10n.mySuggestionsCount(
                              items.length,
                              items
                                  .where(
                                    (Suggestion s) =>
                                        s.status == SuggestionStatus.done,
                                  )
                                  .length,
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                          ),
                        ),
                      ],
                    ),
                    for (final Suggestion s in items) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      _SuggestionCard(s: s),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends ConsumerWidget {
  const _SuggestionCard({required this.s});

  final Suggestion s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (String label, Color color) = switch (s.status) {
      SuggestionStatus.newOne => (l10n.suggestStatusNew, AppColors.mutedBrown),
      SuggestionStatus.accepted => (l10n.suggestStatusAccepted, AppColors.blue),
      SuggestionStatus.declined => (
        l10n.suggestStatusDeclined,
        AppColors.terracotta,
      ),
      SuggestionStatus.done => (l10n.suggestStatusDone, AppColors.green),
    };
    final int reached = switch (s.status) {
      SuggestionStatus.newOne => 1,
      SuggestionStatus.accepted => 2,
      SuggestionStatus.declined => 2,
      SuggestionStatus.done => 3,
    };
    String? date;
    if (s.createdAt != null) {
      try {
        date = DateFormat(
          'd MMM y',
          Localizations.localeOf(context).toLanguageTag(),
        ).format(s.createdAt!);
      } catch (_) {
        date = DateFormat('d MMM y').format(s.createdAt!);
      }
    }
    final SuggestionDetails d = s.details;
    final String? region = Region.values.asNameMap()[d.region]?.label(l10n);
    final String title = d.name ?? s.target?.title ?? s.kind.label(l10n);
    final String meta = <String>[
      if (d.name != null || s.target != null) s.kind.label(l10n),
      if (d.issue != null) d.issue!.label(l10n),
      ?d.place,
      ?region,
      ?date,
    ].join(' · ');

    Future<void> delete() async {
      final bool? ok = await showDialog<bool>(
        context: context,
        builder: (BuildContext c) => AlertDialog(
          title: Text(l10n.suggestDeleteConfirm),
          content: Text(l10n.suggestDeleteBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: Text(l10n.suggestCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(l10n.suggestDelete),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await ref.read(suggestionsRepositoryProvider)?.delete(s.id);
      ref.invalidate(mySuggestionsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.suggestDeleted)));
    }

    return Container(
      decoration: AppDecorations.card(),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // A strip in the kind's craft colour down the left edge.
            Container(width: 5, color: s.kind.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.xxs,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: s.kind.color.withValues(alpha: 0.12),
                          ),
                          child: Icon(
                            s.kind.icon,
                            size: 19,
                            color: s.kind.color,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (meta.isNotEmpty)
                                Text(
                                  meta,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.mutedBrown,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.suggestDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                          ),
                          color: AppColors.mutedBrown,
                          onPressed: delete,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Text(
                        s.text,
                        style: AppTextStyles.bodySmall,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Text(
                        label,
                        style: AppTextStyles.caption.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: SuggestSteps(
                        reached: reached,
                        declined: s.status == SuggestionStatus.declined,
                      ),
                    ),
                    if (s.reviewNote != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.lightGold,
                          borderRadius: AppRadius.buttonBorder,
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 14,
                                  color: AppColors.maroon,
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Text(
                                  l10n.suggestTeamFrom,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.maroon,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(s.reviewNote!, style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
