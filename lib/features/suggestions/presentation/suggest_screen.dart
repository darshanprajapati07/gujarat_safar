import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../profile/application/app_version_provider.dart';
import '../application/suggestions_providers.dart';
import '../domain/suggestion.dart';

/// Send the team a correction to [target], or (without a target) a place,
/// tradition or artisan to add. Needs a signed-in user.
class SuggestScreen extends ConsumerStatefulWidget {
  const SuggestScreen({super.key, this.target});

  final SuggestionTarget? target;

  @override
  ConsumerState<SuggestScreen> createState() => _SuggestScreenState();
}

class _SuggestScreenState extends ConsumerState<SuggestScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _text = TextEditingController();
  final TextEditingController _source = TextEditingController();
  late SuggestionKind _kind = widget.target != null
      ? SuggestionKind.correction
      : SuggestionKind.place;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    _source.dispose();
    super.dispose();
  }

  Future<void> _send(User user) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    final SuggestionsRepository? repo = ref.read(suggestionsRepositoryProvider);
    if (repo == null) {
      setState(() => _error = l10n.suggestFailed);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final String lang = Localizations.localeOf(context).languageCode;
    String? version;
    try {
      version = await ref
          .read(appVersionProvider.future)
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      // Sent without it.
    }
    try {
      await repo
          .send(
            uid: user.uid,
            kind: _kind,
            text: _text.text,
            source: _source.text,
            target: widget.target,
            lang: lang,
            appVersion: version,
          )
          .timeout(const Duration(seconds: 20));
      ref.invalidate(mySuggestionsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.suggestThanks)));
      context.canPop() ? context.pop() : context.go(AppRoutes.home);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = l10n.suggestFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final SuggestionTarget? target = widget.target;
    final bool correction = target != null;

    final Map<SuggestionKind, String> kinds = <SuggestionKind, String>{
      SuggestionKind.place: l10n.suggestKindPlace,
      SuggestionKind.tradition: l10n.suggestKindTradition,
      SuggestionKind.artisan: l10n.suggestKindArtisan,
      SuggestionKind.other: l10n.suggestKindOther,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          correction ? l10n.suggestCorrectionTitle : l10n.suggestTitle,
        ),
      ),
      body: user == null
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(l10n.suggestSignIn, style: AppTextStyles.body),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => context.push(AppRoutes.login),
                    child: Text(l10n.suggestSignInButton),
                  ),
                ],
              ),
            )
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  if (correction && target.title != null)
                    Text(
                      l10n.suggestAbout(target.title!),
                      style: AppTextStyles.title,
                    ),
                  if (!correction) ...<Widget>[
                    Text(l10n.suggestKindQuestion, style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        for (final MapEntry<SuggestionKind, String> k
                            in kinds.entries)
                          ChoiceChip(
                            label: Text(k.value),
                            selected: _kind == k.key,
                            onSelected: _sending
                                ? null
                                : (_) => setState(() => _kind = k.key),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _text,
                    enabled: !_sending,
                    minLines: 5,
                    maxLines: 12,
                    maxLength: Suggestion.maxText,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.suggestTextLabel,
                      hintText: correction
                          ? l10n.suggestTextHintCorrection
                          : l10n.suggestTextHint,
                      alignLabelWithHint: true,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (String? v) =>
                        (v ?? '').trim().length < Suggestion.minText
                        ? l10n.suggestTextShort
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _source,
                    enabled: !_sending,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: l10n.suggestSourceLabel,
                      hintText: l10n.suggestSourceHint,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (String? v) => isValidSourceLink(v ?? '')
                        ? null
                        : l10n.suggestSourceInvalid,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.suggestPrivacy,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _error!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: _sending ? null : () => _send(user),
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(
                      _sending ? l10n.suggestSending : l10n.suggestSend,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The link at the bottom of a detail page.
class SuggestCorrectionLink extends StatelessWidget {
  const SuggestCorrectionLink({super.key, required this.target});

  final SuggestionTarget target;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Center(
        child: TextButton.icon(
          onPressed: () => context.push(AppRoutes.suggestFor(target)),
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(AppLocalizations.of(context).suggestFixLink),
        ),
      ),
    );
  }
}
