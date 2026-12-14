import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/application/locale_controller.dart';
import '../../profile/application/profile_name_controller.dart';
import '../../profile/presentation/privacy_screen.dart';
import '../../profile/presentation/widgets/profile_form_fields.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_widgets.dart';

/// Sign-up in three short steps: account, about you, interests. The account
/// is created only at the end, so nothing is stored for someone who stops
/// half way.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  static const int steps = 3;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final List<GlobalKey<FormState>> _forms = List<GlobalKey<FormState>>.generate(
    RegisterScreen.steps,
    (_) => GlobalKey<FormState>(),
  );
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  late final ProfileFormData _data = ProfileFormData(
    language: ref.read(localeProvider).languageCode,
  );

  int _step = 0;
  bool _obscure = true;
  bool _consent = false;
  bool _consentError = false;
  String? _error;
  bool _emailError = false;

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _back() {
    FocusScope.of(context).unfocus();
    if (_step > 0) {
      setState(() {
        _step--;
        _error = null;
      });
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    if (!_forms[_step].currentState!.validate()) return;
    if (_step < RegisterScreen.steps - 1) {
      setState(() {
        _step++;
        _error = null;
      });
      return;
    }
    if (!_consent) {
      setState(() => _consentError = true);
      return;
    }
    await _create();
  }

  Future<void> _create() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() {
      _error = null;
      _emailError = false;
    });
    _data.fullName = _name.text.trim();
    final AuthController auth = ref.read(authControllerProvider.notifier);
    final bool ok = await auth.register(
      email: _email.text,
      password: _password.text,
      profile: _data.toProfile(),
    );
    if (!mounted) return;
    if (!ok) {
      final Object? e = ref.read(authControllerProvider).error;
      final String code = AuthController.errorCode(e);
      setState(() {
        _error = AuthController.parseAuthError(e, l10n);
        _emailError = code == 'email-already-in-use' || code == 'invalid-email';
      });
      return;
    }
    await ref.read(profileNameProvider.notifier).setName(_data.fullName);
    if (_data.language != ref.read(localeProvider).languageCode) {
      await ref.read(localeProvider.notifier).set(Locale(_data.language));
    }
    if (!mounted) return;
    final AppLocalizations now = AppLocalizations.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          auth.lastProfileSaveFailed
              ? now.signupProfileSaveFailed
              : '${now.signupWelcome(_data.toProfile().firstName)} '
                    '${now.signupVerifySent}',
        ),
        duration: const Duration(seconds: 6),
      ),
    );
    context.go(AppRoutes.profile);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(authControllerProvider).isLoading;
    final List<String> titles = <String>[
      l10n.signupStepAccount,
      l10n.signupStepAbout,
      l10n.signupStepInterests,
    ];
    final List<String> intros = <String>[
      l10n.signupAccountIntro,
      l10n.signupAboutIntro,
      l10n.signupInterestsIntro,
    ];
    final bool last = _step == RegisterScreen.steps - 1;

    return PopScope(
      canPop: _step == 0 && !loading,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && !loading) _back();
      },
      child: GSTextileBackground(
        showPattern: true,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: loading ? null : _back,
            ),
            title: Text(l10n.authRegisterTitle),
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  child: SignupStepper(step: _step, titles: titles),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.md,
                      AppSpacing.screenHorizontal,
                      AppSpacing.xl,
                    ),
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      child: KeyedSubtree(
                        key: ValueKey<int>(_step),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                titles[_step],
                                style: AppTextStyles.heritageH2,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              intros[_step],
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (_error != null) ...<Widget>[
                              AuthErrorBox(
                                message: _error!,
                                action: _emailError
                                    ? TextButton(
                                        onPressed: () => setState(() {
                                          _step = 0;
                                          _error = null;
                                        }),
                                        child: Text(l10n.signupEditEmail),
                                      )
                                    : null,
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: AppDecorations.card(),
                              child: Form(
                                key: _forms[_step],
                                child: switch (_step) {
                                  0 => _accountStep(l10n, loading),
                                  1 => AboutYouFields(
                                    data: _data,
                                    enabled: !loading,
                                  ),
                                  _ => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      InterestsFields(
                                        data: _data,
                                        enabled: !loading,
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      _consentTile(l10n, loading),
                                    ],
                                  ),
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _BottomBar(
                  step: _step,
                  loading: loading,
                  nextLabel: last ? l10n.authRegisterButton : l10n.signupNext,
                  backLabel: l10n.signupBack,
                  onNext: _next,
                  onBack: _back,
                  footer: _step == 0
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                l10n.authAlreadyHaveAccountPrompt,
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.mutedBrown,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: loading
                                  ? null
                                  : () => context.pushReplacement(
                                      AppRoutes.login,
                                    ),
                              child: Text(l10n.authLoginLink),
                            ),
                          ],
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _accountStep(AppLocalizations l10n, bool loading) {
    final int strength = AuthController.strength(_password.text);
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextFormField(
            controller: _name,
            enabled: !loading,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.name],
            validator: (String? v) => ProfileValidators.name(v, l10n),
            decoration: InputDecoration(
              labelText: l10n.authFullNameLabel,
              hintText: l10n.authFullNameHint,
              prefixIcon: const Icon(Icons.person_outline_rounded),
              counterText: '',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _email,
            enabled: !loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            validator: (String? v) => AuthValidators.email(v, l10n),
            decoration: InputDecoration(
              labelText: l10n.authEmailLabel,
              hintText: l10n.authEmailHint,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _password,
            enabled: !loading,
            obscureText: _obscure,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.newPassword],
            validator: (String? v) {
              if (v == null || v.isEmpty) return l10n.authValPasswordRequired;
              if (!AuthController.isStrongEnough(v)) {
                return l10n.authValPasswordRule;
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: l10n.authPasswordLabel,
              helperText: l10n.authPasswordHelp,
              helperMaxLines: 2,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: ShowPasswordButton(
                obscured: _obscure,
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          if (_password.text.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            PasswordStrengthBar(strength: strength),
          ],
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _confirm,
            enabled: !loading,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _next(),
            validator: (String? v) {
              if (v == null || v.isEmpty) return l10n.authValPasswordRequired;
              if (v != _password.text) return l10n.authValPasswordMatch;
              return null;
            },
            decoration: InputDecoration(
              labelText: l10n.authConfirmPasswordLabel,
              prefixIcon: const Icon(Icons.lock_reset_outlined),
            ),
          ),
        ],
      ),
    );
  }

  Widget _consentTile(AppLocalizations l10n, bool loading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Material(
          color: AppColors.lightGold.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.cardBorder,
            side: BorderSide(
              color: _consentError ? AppColors.error : AppColors.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: CheckboxListTile(
            value: _consent,
            onChanged: loading
                ? null
                : (bool? v) => setState(() {
                    _consent = v ?? false;
                    if (_consent) _consentError = false;
                  }),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.maroon,
            title: Text(l10n.signupConsent, style: AppTextStyles.body),
            subtitle: _consentError
                ? Text(
                    l10n.signupConsentRequired,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.error,
                    ),
                  )
                : null,
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const GSTextileBackground(child: PrivacyScreen()),
                fullscreenDialog: true,
              ),
            ),
            icon: const Icon(Icons.privacy_tip_outlined, size: 18),
            label: Text(l10n.signupReadPrivacy),
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.step,
    required this.loading,
    required this.nextLabel,
    required this.backLabel,
    required this.onNext,
    required this.onBack,
    this.footer,
  });

  final int step;
  final bool loading;
  final String nextLabel;
  final String backLabel;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.warmWhite,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (step > 0) ...<Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: loading ? null : onBack,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.maroon,
                      side: const BorderSide(color: AppColors.maroon),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonBorder,
                      ),
                    ),
                    child: Text(backLabel),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                flex: 2,
                child: AuthPrimaryButton(
                  label: nextLabel,
                  loading: loading,
                  onPressed: onNext,
                ),
              ),
            ],
          ),
          ?footer,
        ],
      ),
    );
  }
}

/// Three stitched steps joined by a thread, with a toran-coloured mirror on
/// the current one.
class SignupStepper extends StatelessWidget {
  const SignupStepper({super.key, required this.step, required this.titles});

  final int step;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: '${l10n.signupStepOf(step + 1, titles.length)}: ${titles[step]}',
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          const GSToran(height: 22),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              for (int i = 0; i < titles.length; i++) ...<Widget>[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: i <= step ? AppColors.maroon : AppColors.border,
                    ),
                  ),
                _StepDot(
                  index: i,
                  title: titles[i],
                  state: i < step
                      ? _DotState.done
                      : (i == step ? _DotState.current : _DotState.todo),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 6),
        ],
      ),
    );
  }
}

enum _DotState { done, current, todo }

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.index,
    required this.title,
    required this.state,
  });

  final int index;
  final String title;
  final _DotState state;

  @override
  Widget build(BuildContext context) {
    final bool filled = state != _DotState.todo;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? AppColors.maroon : AppColors.warmWhite,
            border: Border.all(
              color: state == _DotState.current
                  ? AppColors.gold
                  : (filled ? AppColors.maroon : AppColors.border),
              width: state == _DotState.current ? 3 : 1.5,
            ),
          ),
          child: state == _DotState.done
              ? const Icon(Icons.check_rounded, size: 16, color: AppColors.gold)
              : Text(
                  '${index + 1}',
                  style: AppTextStyles.caption.copyWith(
                    color: filled ? AppColors.warmWhite : AppColors.mutedBrown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: AppTextStyles.caption.copyWith(
            color: filled ? AppColors.maroon : AppColors.mutedBrown,
            fontWeight: state == _DotState.current
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
