import 'package:firebase_auth/firebase_auth.dart';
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
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import '../application/locale_controller.dart';
import '../application/profile_name_controller.dart';
import '../application/user_profile_providers.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';
import 'privacy_screen.dart';
import 'widgets/profile_form_fields.dart';

/// Edits the signed-in user's profile, or creates it when they signed up
/// before profiles existed ("Complete your profile").
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final AsyncValue<UserProfile?> profile = ref.watch(userProfileProvider);
    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            profile.value == null
                ? l10n.profileCompleteTitle
                : l10n.profileEdit,
          ),
        ),
        body: user == null
            ? const SizedBox.shrink()
            : profile.when(
                loading: () => Center(
                  child: GSGarbaLoader(semanticsLabel: l10n.commonLoading),
                ),
                error: (Object e, StackTrace _) =>
                    Center(child: Text(l10n.profileLoadFailed)),
                data: (UserProfile? p) => _EditForm(
                  // Rebuild the form only when switching between creating
                  // and editing, not on every saved change.
                  key: ValueKey<bool>(p == null),
                  uid: user.uid,
                  existing: p,
                  initialName:
                      p?.fullName ??
                      user.displayName ??
                      ref.read(profileNameProvider) ??
                      '',
                ),
              ),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({
    super.key,
    required this.uid,
    required this.existing,
    required this.initialName,
  });

  final String uid;
  final UserProfile? existing;
  final String initialName;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final ProfileFormData _data = widget.existing == null
      ? ProfileFormData(
          fullName: widget.initialName,
          language: ref.read(localeProvider).languageCode,
        )
      : ProfileFormData.from(widget.existing!);
  late final TextEditingController _name = TextEditingController(
    text: _data.fullName,
  );
  bool _saving = false;
  bool _consent = false;
  bool _consentError = false;

  bool get _creating => widget.existing == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    if (_creating && !_consent) {
      setState(() => _consentError = true);
      return;
    }
    final ProfileRepository? repo = ref.read(profileRepositoryProvider);
    if (repo == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaveFailed)));
      return;
    }
    setState(() => _saving = true);
    _data.fullName = _name.text.trim();
    final UserProfile profile = _data.toProfile();
    try {
      if (_creating) {
        await repo.create(widget.uid, profile);
      } else {
        await repo.update(widget.uid, profile);
      }
      try {
        await ref
            .read(firebaseAuthProvider)
            .currentUser
            ?.updateDisplayName(profile.fullName);
      } catch (_) {}
      await ref.read(profileNameProvider.notifier).setName(profile.fullName);
      if (profile.language != ref.read(localeProvider).languageCode) {
        await ref.read(localeProvider.notifier).set(Locale(profile.language));
      }
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileSaved)),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.profile);
      }
    } catch (e) {
      debugPrint('Profile save failed: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              children: <Widget>[
                if (_creating) ...<Widget>[
                  Text(
                    l10n.profileCompleteBody,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                _Section(
                  title: l10n.signupStepAccount,
                  child: TextFormField(
                    controller: _name,
                    enabled: !_saving,
                    maxLength: ProfileLimits.nameMax,
                    textCapitalization: TextCapitalization.words,
                    validator: (String? v) => ProfileValidators.name(v, l10n),
                    decoration: InputDecoration(
                      labelText: l10n.authFullNameLabel,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Section(
                  title: l10n.signupStepAbout,
                  child: AboutYouFields(data: _data, enabled: !_saving),
                ),
                const SizedBox(height: AppSpacing.md),
                _Section(
                  title: l10n.signupStepInterests,
                  child: InterestsFields(
                    data: _data,
                    showAbout: true,
                    enabled: !_saving,
                  ),
                ),
                if (_creating) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Material(
                    color: AppColors.lightGold.withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.cardBorder,
                      side: BorderSide(
                        color: _consentError
                            ? AppColors.error
                            : AppColors.border,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CheckboxListTile(
                      value: _consent,
                      onChanged: _saving
                          ? null
                          : (bool? v) => setState(() {
                              _consent = v ?? false;
                              if (_consent) _consentError = false;
                            }),
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.maroon,
                      title: Text(
                        l10n.signupConsent,
                        style: AppTextStyles.body,
                      ),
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
              ],
            ),
          ),
          Container(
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
            child: SafeArea(
              top: false,
              child: AuthPrimaryButton(
                label: l10n.profileSave,
                loading: _saving,
                onPressed: _save,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.heritageH3),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}
