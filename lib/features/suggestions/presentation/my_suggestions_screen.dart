import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../application/suggestions_providers.dart';
import '../domain/suggestion.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/garba_loader.dart';

class MySuggestionsScreen extends ConsumerWidget {
  const MySuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<Suggestion>> list = ref.watch(mySuggestionsProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.mySuggestionsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.suggest),
        icon: const Icon(Icons.add_comment_outlined),
        label: Text(l10n.suggestTitle),
      ),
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
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.sm,
                    AppSpacing.screenHorizontal,
                    96,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (BuildContext context, int i) =>
                      _SuggestionCard(s: items[i]),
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
    final String kind = switch (s.kind) {
      SuggestionKind.correction => l10n.suggestCorrectionTitle,
      SuggestionKind.place => l10n.suggestKindPlace,
      SuggestionKind.tradition => l10n.suggestKindTradition,
      SuggestionKind.artisan => l10n.suggestKindArtisan,
      SuggestionKind.other => l10n.suggestKindOther,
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

    Future<void> delete() async {
      await ref.read(suggestionsRepositoryProvider)?.delete(s.id);
      ref.invalidate(mySuggestionsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.suggestDeleted)));
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  <String>[kind, ?s.target?.title, ?date].join(' · '),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.suggestDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: AppColors.mutedBrown,
                onPressed: delete,
              ),
            ],
          ),
          Text(
            s.text,
            style: AppTextStyles.body,
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (s.reviewNote != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.suggestTeamNote(s.reviewNote!),
              style: AppTextStyles.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
