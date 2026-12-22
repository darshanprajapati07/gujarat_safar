import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../auth/application/auth_controller.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../profile/application/app_version_provider.dart';
import '../application/suggestions_providers.dart';
import '../domain/suggestion.dart';
import 'suggest_widgets.dart';

/// Send the team a correction to [target], or (without a target) a place,
/// tradition or artisan to add. Needs a signed-in user.
class SuggestScreen extends ConsumerStatefulWidget {
  const SuggestScreen({
    super.key,
    this.target,
    this.initialKind,
    this.initialText,
  });

  /// Words already written in the message (the user can change them).
  final String? initialText;

  final SuggestionTarget? target;

  /// Which kind is picked when the form opens (not for corrections).
  final SuggestionKind? initialKind;

  @override
  ConsumerState<SuggestScreen> createState() => _SuggestScreenState();
}

class _SuggestScreenState extends ConsumerState<SuggestScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _place = TextEditingController();
  late final TextEditingController _text = TextEditingController(
    text: widget.initialText,
  );
  final TextEditingController _source = TextEditingController();
  late SuggestionKind _kind = widget.target != null
      ? SuggestionKind.correction
      : (widget.initialKind == SuggestionKind.correction
                ? null
                : widget.initialKind) ??
            SuggestionKind.place;
  CorrectionIssue? _issue;
  Region? _region;
  SuggestionBasis? _basis;
  bool _sending = false;
  bool _sent = false;
  String? _error;

  bool get _correction => widget.target != null;
  bool get _named =>
      _kind == SuggestionKind.place ||
      _kind == SuggestionKind.tradition ||
      _kind == SuggestionKind.artisan;

  /// Something typed that would be lost by leaving.
  bool get _dirty =>
      !_sent &&
      (<TextEditingController>[
            _name,
            _place,
            _source,
          ].any((TextEditingController c) => c.text.trim().isNotEmpty) ||
          _text.text.trim() != (widget.initialText ?? '').trim());

  @override
  void initState() {
    super.initState();
    bool was = false;
    for (final TextEditingController c in <TextEditingController>[
      _name,
      _place,
      _text,
      _source,
    ]) {
      c.addListener(() {
        if (_dirty != was) setState(() => was = _dirty);
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    _text.dispose();
    _source.dispose();
    super.dispose();
  }

  void _reset() {
    _form.currentState?.reset();
    for (final TextEditingController c in <TextEditingController>[
      _name,
      _place,
      _text,
      _source,
    ]) {
      c.clear();
    }
    setState(() {
      _sent = false;
      _issue = null;
      _region = null;
      _basis = null;
      _error = null;
    });
  }

  Future<void> _send(User user) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final Set<FormFieldState<Object?>> bad =
        _form.currentState?.validateGranularly() ?? <FormFieldState<Object?>>{};
    if (bad.isNotEmpty) {
      // Bring the first problem into view.
      final FormFieldState<Object?> first = bad.reduce(
        (FormFieldState<Object?> a, FormFieldState<Object?> b) =>
            _top(a) <= _top(b) ? a : b,
      );
      await Scrollable.ensureVisible(
        first.context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }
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
            details: SuggestionDetails(
              name: _named ? _name.text : null,
              region: _named ? _region?.name : null,
              place: _named ? _place.text : null,
              issue: _correction ? _issue : null,
              basis: _basis,
            ),
            lang: lang,
            appVersion: version,
          )
          .timeout(const Duration(seconds: 20));
      ref.invalidate(mySuggestionsProvider);
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sent = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = l10n.suggestFailed;
      });
    }
  }

  static double _top(FormFieldState<Object?> f) {
    final RenderObject? r = f.context.findRenderObject();
    return r is RenderBox && r.attached
        ? r.localToGlobal(Offset.zero).dy
        : double.infinity;
  }

  Future<void> _confirmLeave() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(l10n.suggestLeaveTitle),
        content: Text(l10n.suggestLeaveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l10n.suggestLeaveStay),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l10n.suggestLeaveGo),
          ),
        ],
      ),
    );
    if (leave == true && mounted) _leave();
  }

  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final SuggestionTarget? target = widget.target;

    final Widget hero = SuggestHero(
      title: _correction ? l10n.suggestFixHeroTitle : l10n.suggestHeroTitle,
      body: _correction ? l10n.suggestFixHeroBody : l10n.suggestHeroBody,
      subject: target?.title,
    );

    final Widget body;
    if (user == null) {
      body = _SignedOut(hero: hero);
    } else if (_sent) {
      body = _Thanks(onAnother: _correction ? null : _reset, onBack: _leave);
    } else {
      body = _buildForm(context, l10n, user, hero);
    }

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _correction ? l10n.suggestCorrectionTitle : l10n.suggestTitle,
          ),
        ),
        body: body,
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l10n,
    User user,
    Widget hero,
  ) {
    int n = 0;
    final List<Widget> sections = <Widget>[
      if (_correction)
        SuggestSection(
          number: ++n,
          title: l10n.suggestSectionIssue,
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final CorrectionIssue i in CorrectionIssue.values)
                SuggestChip(
                  label: i.label(l10n),
                  selected: _issue == i,
                  onTap: _sending
                      ? null
                      : () => setState(() => _issue = _issue == i ? null : i),
                ),
            ],
          ),
        )
      else
        SuggestSection(
          number: ++n,
          title: l10n.suggestSectionKind,
          child: _KindGrid(
            selected: _kind,
            onPick: _sending
                ? null
                : (SuggestionKind k) => setState(() => _kind = k),
          ),
        ),
      if (_named)
        SuggestSection(
          number: ++n,
          title: l10n.suggestSectionDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                key: const ValueKey<String>('suggest-name'),
                controller: _name,
                enabled: !_sending,
                maxLength: SuggestionDetails.maxName,
                buildCounter: _noCounter,
                textCapitalization: TextCapitalization.words,
                decoration: _input(switch (_kind) {
                  SuggestionKind.tradition => l10n.suggestNameTradition,
                  SuggestionKind.artisan => l10n.suggestNameArtisan,
                  _ => l10n.suggestNamePlace,
                }, icon: _kind.icon),
                validator: (String? v) =>
                    (v ?? '').trim().length < 2 ? l10n.suggestNameNeeded : null,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.suggestRegionLabel, style: AppTextStyles.caption),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final Region r in Region.values)
                    SuggestChip(
                      label: r.label(l10n),
                      selected: _region == r,
                      onTap: _sending
                          ? null
                          : () => setState(
                              () => _region = _region == r ? null : r,
                            ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const ValueKey<String>('suggest-place'),
                controller: _place,
                enabled: !_sending,
                maxLength: SuggestionDetails.maxName,
                buildCounter: _noCounter,
                textCapitalization: TextCapitalization.words,
                decoration: _input(
                  l10n.suggestPlaceLabel,
                  icon: Icons.place_outlined,
                ),
              ),
            ],
          ),
        ),
      SuggestSection(
        number: ++n,
        title: l10n.suggestSectionText,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Tips(text: _kind.tips(l10n)),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              key: const ValueKey<String>('suggest-text'),
              controller: _text,
              enabled: !_sending,
              minLines: 5,
              maxLines: 12,
              maxLength: Suggestion.maxText,
              textCapitalization: TextCapitalization.sentences,
              decoration: _input(
                l10n.suggestTextLabel,
                hint: _correction
                    ? l10n.suggestTextHintCorrection
                    : l10n.suggestTextHint,
              ).copyWith(alignLabelWithHint: true),
              validator: (String? v) =>
                  (v ?? '').trim().length < Suggestion.minText
                  ? l10n.suggestTextShort
                  : null,
            ),
          ],
        ),
      ),
      SuggestSection(
        number: ++n,
        title: l10n.suggestSectionBasis,
        optional: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final SuggestionBasis b in SuggestionBasis.values)
                  SuggestChip(
                    label: b.label(l10n),
                    icon: switch (b) {
                      SuggestionBasis.seen => Icons.visibility_outlined,
                      SuggestionBasis.local => Icons.groups_outlined,
                      SuggestionBasis.online => Icons.link_rounded,
                    },
                    selected: _basis == b,
                    onTap: _sending
                        ? null
                        : () => setState(() => _basis = _basis == b ? null : b),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const ValueKey<String>('suggest-source'),
              controller: _source,
              enabled: !_sending,
              keyboardType: TextInputType.url,
              decoration: _input(
                l10n.suggestSourceLabel,
                hint: l10n.suggestSourceHint,
                icon: Icons.link_rounded,
              ),
              validator: (String? v) =>
                  isValidSourceLink(v ?? '') ? null : l10n.suggestSourceInvalid,
            ),
          ],
        ),
      ),
    ];

    // A Column, not a lazy list: fields scrolled out of view must stay
    // alive so the form still checks them before sending.
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            hero,
            for (final Widget s in sections) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              s,
            ],
            const SizedBox(height: AppSpacing.md),
            _PrivacyNote(text: l10n.suggestPrivacy),
            if (_error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _sending ? null : () => _send(user),
                icon: _sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_sending ? l10n.suggestSending : l10n.suggestSend),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;

  InputDecoration _input(String label, {String? hint, IconData? icon}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon == null ? null : Icon(icon, size: 20),
        filled: true,
        fillColor: AppColors.cream,
        border: const OutlineInputBorder(borderRadius: AppRadius.buttonBorder),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: AppColors.border),
        ),
      );
}

/// Four big tiles, each in its own craft colour, for what to suggest.
class _KindGrid extends StatelessWidget {
  const _KindGrid({required this.selected, required this.onPick});

  final SuggestionKind selected;
  final ValueChanged<SuggestionKind>? onPick;

  @override
  Widget build(BuildContext context) {
    const List<SuggestionKind> kinds = <SuggestionKind>[
      SuggestionKind.place,
      SuggestionKind.tradition,
      SuggestionKind.artisan,
      SuggestionKind.other,
    ];
    Widget row(int a) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: _tile(context, kinds[a])),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _tile(context, kinds[a + 1])),
        ],
      ),
    );
    return Column(
      children: <Widget>[
        row(0),
        const SizedBox(height: AppSpacing.sm),
        row(2),
      ],
    );
  }

  Widget _tile(BuildContext context, SuggestionKind k) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool on = k == selected;
    final Color c = k.color;
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: on ? c : c.withValues(alpha: 0.07),
        borderRadius: AppRadius.cardBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPick == null ? null : () => onPick!(k),
          child: CustomPaint(
            foregroundPainter: on
                ? const StitchedBorderPainter(radius: AppRadius.large, inset: 4)
                : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 112),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: AppRadius.cardBorder,
                border: Border.all(color: on ? c : c.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: on
                              ? AppColors.warmWhite.withValues(alpha: 0.18)
                              : c.withValues(alpha: 0.14),
                        ),
                        child: Icon(
                          k.icon,
                          size: 21,
                          color: on ? AppColors.gold : c,
                        ),
                      ),
                      const Spacer(),
                      if (on) const GSAbhla(size: 16, ring: AppColors.gold),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    k.label(l10n),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: on ? AppColors.warmWhite : AppColors.deepBrown,
                    ),
                  ),
                  Text(
                    k.hint(l10n),
                    style: AppTextStyles.caption.copyWith(
                      color: on
                          ? AppColors.warmWhite.withValues(alpha: 0.85)
                          : AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What to write, as a short list with kairi buds.
class _Tips extends StatelessWidget {
  const _Tips({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.buttonBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.tips_and_updates_outlined,
                size: 16,
                color: AppColors.terracotta,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Text(
                  l10n.suggestTipsTitle,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          for (final String line in text.split('\n'))
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: GSKairi(size: 11),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(line, style: AppTextStyles.bodySmall)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: const StitchedBorderPainter(
        color: AppColors.border,
        radius: AppRadius.large,
        inset: 4,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: AppRadius.cardBorder,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.lock_outline_rounded,
              size: 20,
              color: AppColors.green,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppLocalizations.of(context).suggestPrivacyTitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut({required this.hero});

  final Widget hero;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
      children: <Widget>[
        hero,
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.warmWhite,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(
                child: Icon(
                  Icons.account_circle_outlined,
                  size: 40,
                  color: AppColors.maroon,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.suggestSignInTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.heritageH3,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.suggestSignIn,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => context.push(AppRoutes.login),
                child: Text(l10n.suggestSignInButton),
              ),
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton(
                onPressed: () => context.push(AppRoutes.register),
                child: Text(l10n.suggestRegister),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shown once a suggestion is sent: a mirror-glint thank-you and what
/// happens next.
class _Thanks extends StatefulWidget {
  const _Thanks({required this.onAnother, required this.onBack});

  final VoidCallback? onAnother;
  final VoidCallback onBack;

  @override
  State<_Thanks> createState() => _ThanksState();
}

class _ThanksState extends State<_Thanks> {
  bool _shine = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shine = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VoidCallback? another = widget.onAnother;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        Center(
          child: GSMirrorShine(
            active: _shine,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[AppColors.maroon, AppColors.darkMaroon],
                ),
                border: Border.all(color: AppColors.gold, width: 3),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.maroon.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 52,
                color: AppColors.gold,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(
            l10n.suggestThanksTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.heritageH1,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.suggestThanksBody,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.warmWhite,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: const SuggestSteps(reached: 1),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton.icon(
          onPressed: () => context.pushReplacement(AppRoutes.mySuggestions),
          icon: const Icon(Icons.forum_outlined),
          label: Text(l10n.suggestThanksMine),
        ),
        if (another != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: another,
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.suggestThanksAnother),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        TextButton(
          onPressed: widget.onBack,
          child: Text(l10n.suggestThanksBack),
        ),
      ],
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
