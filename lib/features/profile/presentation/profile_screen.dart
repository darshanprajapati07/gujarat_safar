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
import '../../../core/widgets/gs_medallion.dart';
import '../../sync/application/library_sync_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../auth/application/auth_controller.dart';
import '../../journey/application/journey_controller.dart';
import '../../saved/application/saved_items_provider.dart';
import '../application/profile_name_controller.dart';
import 'widgets/profile_row.dart';
import 'widgets/profile_header.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import '../../journey/application/visited_places_controller.dart';
import '../application/user_profile_providers.dart';
import '../domain/user_profile.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../core/widgets/motifs/craft_bands.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// Lets tests scroll the page.
  static const Key listKey = Key('profile-list');

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String? current,
    User? user,
  ) async {
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialog) => _NameDialog(initial: current ?? ''),
    );
    if (result != null) {
      await ref.read(profileNameProvider.notifier).setName(result);
      if (user != null && result.isNotEmpty) {
        try {
          await user.updateDisplayName(result);
          await user.reload();
        } catch (_) {}
      }
    }
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.authSignOutConfirmTitle),
        content: Text(l10n.authSignOutConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.authSignOut,
              style: const TextStyle(color: AppColors.maroon),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.accountDeleteTitle),
        content: Text(l10n.accountDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.accountDelete,
              style: const TextStyle(color: AppColors.maroon),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final AccountDeleteResult result = await ref
        .read(librarySyncProvider.notifier)
        .deleteAccount();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          AccountDeleteResult.deleted => l10n.accountDeleted,
          AccountDeleteResult.needsRecentLogin => l10n.accountDeleteRelogin,
          AccountDeleteResult.failed => l10n.accountDeleteFailed,
        }),
      ),
    );
  }

  Future<void> _changePassword(
    BuildContext context,
    WidgetRef ref,
    String email,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext d) => AlertDialog(
        title: Text(l10n.profileChangePassword),
        content: Text(l10n.profileChangePasswordBody(email)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l10n.profileSend),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final bool sent = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(email: email);
    messenger.showSnackBar(
      SnackBar(
        content: Text(sent ? l10n.authResetEmailSent : l10n.authErrorDefault),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final String? localName = ref.watch(profileNameProvider);
    final AsyncValue<UserProfile?> profileState = ref.watch(
      userProfileProvider,
    );
    final UserProfile? profile = profileState.value;

    final int explored = ref.watch(exploredRegionsProvider).length;
    final int saved = ref.watch(savedItemsProvider).length;
    final int visited = ref.watch(visitedPlacesProvider).length;

    return SafeArea(
      bottom: false,
      child: ListView(
        key: ProfileScreen.listKey,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          // Each tab wears a different Gujarati craft border.
          const GSCraftBand(pattern: CraftPattern.sankheda, height: 12),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(l10n.profileTitle, style: AppTextStyles.heritageH1),
          ),
          const SizedBox(height: AppSpacing.md),
          if (user == null)
            _JoinCard(
              localName: localName,
              onEditName: () => _editName(context, ref, localName, null),
            )
          else ...<Widget>[
            ProfileHeaderCard(
              user: user,
              profile: profile,
              fallbackName: user.displayName ?? localName,
            ),
            if (profile == null && !profileState.isLoading) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              const _CompleteProfileCard(),
            ],
          ],
          const SizedBox(height: AppSpacing.md),
          _StatsRow(explored: explored, saved: saved, visited: visited),
          if (profile != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            ProfileDetailsCard(profile: profile, email: user?.email),
          ],
          const SizedBox(height: AppSpacing.lg),
          _GroupTitle(l10n.profileSectionActivity),
          ProfileGroup(
            rows: <Widget>[
              ProfileRow(
                icon: Icons.route_outlined,
                title: l10n.homeJourneyTitle,
                subtitle: l10n.journeyProgress(explored, Region.values.length),
                onTap: () => context.go(AppRoutes.journey),
              ),
              ProfileRow(
                icon: Icons.bookmark_border_rounded,
                title: l10n.savedTitle,
                subtitle: l10n.savedCount(saved),
                onTap: () => context.go(AppRoutes.saved),
              ),
              ProfileRow(
                icon: Icons.receipt_long_outlined,
                title: l10n.shopOrdersTitle,
                onTap: () => context.push(AppRoutes.orders),
              ),
              ProfileRow(
                icon: Icons.shopping_bag_outlined,
                title: l10n.shopCartTitle,
                onTap: () => context.push(AppRoutes.cart),
              ),
              ProfileRow(
                icon: Icons.forum_outlined,
                title: l10n.mySuggestionsTitle,
                onTap: () => context.push(AppRoutes.mySuggestions),
              ),
              ProfileRow(
                icon: Icons.download_for_offline_outlined,
                title: l10n.offlineTitle,
                subtitle: l10n.offlineRowSubtitle,
                onTap: () => context.go(AppRoutes.profileOffline),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _GroupTitle(l10n.profileSectionApp),
          ProfileGroup(
            rows: <Widget>[
              ProfileRow(
                icon: Icons.settings_outlined,
                title: l10n.profileSettings,
                onTap: () => context.go(AppRoutes.profileSettings),
              ),
              ProfileRow(
                icon: Icons.notifications_none_rounded,
                title: l10n.profileNotifications,
              ),
              ProfileRow(
                icon: Icons.lock_outline_rounded,
                title: l10n.profilePrivacy,
                onTap: () => context.go(AppRoutes.profilePrivacy),
              ),
              ProfileRow(
                icon: Icons.info_outline_rounded,
                title: l10n.profileAbout,
                onTap: () => context.go(AppRoutes.profileAbout),
              ),
              ProfileRow(
                icon: Icons.mail_outline_rounded,
                title: l10n.profileContact,
                subtitle: l10n.profileContactSoon,
              ),
            ],
          ),
          if (user != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            _GroupTitle(l10n.profileSectionAccount),
            ProfileGroup(
              rows: <Widget>[
                if (user.email != null)
                  ProfileRow(
                    icon: Icons.password_rounded,
                    title: l10n.profileChangePassword,
                    onTap: () => _changePassword(context, ref, user.email!),
                  ),
                ProfileRow(
                  icon: Icons.logout_rounded,
                  title: l10n.authSignOut,
                  onTap: () => _confirmSignOut(context, ref),
                ),
                ProfileRow(
                  icon: Icons.person_remove_outlined,
                  title: l10n.accountDelete,
                  onTap: () => _confirmDeleteAccount(context, ref),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.xxs, bottom: AppSpacing.xs),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.overline.copyWith(color: AppColors.mutedBrown),
      ),
    ),
  );
}

/// Shown when signed out: what an account gives, with sign-up and log-in.
class _JoinCard extends StatelessWidget {
  const _JoinCard({required this.localName, required this.onEditName});

  final String? localName;
  final VoidCallback onEditName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget benefit(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: AppColors.green),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
    return Container(
      decoration: AppDecorations.card(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            color: AppColors.lightMaroon,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const GSToran(height: 26),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    const GSMedallion(
                      icon: Icons.person_outline_rounded,
                      size: 56,
                      inset: 5,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.profileJoinTitle,
                            style: AppTextStyles.heritageH3,
                          ),
                          if (localName != null)
                            Text(
                              localName!,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.profileEditName,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEditName,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                benefit(
                  Icons.cloud_done_outlined,
                  l10n.profileJoinBenefitBackup,
                ),
                benefit(
                  Icons.favorite_border_rounded,
                  l10n.profileJoinBenefitInterests,
                ),
                benefit(
                  Icons.edit_note_rounded,
                  l10n.profileJoinBenefitSuggest,
                ),
                const SizedBox(height: AppSpacing.sm),
                AuthPrimaryButton(
                  label: l10n.authRegisterButton,
                  loading: false,
                  onPressed: () => context.push(AppRoutes.register),
                ),
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton(
                  onPressed: () => context.push(AppRoutes.login),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: AppColors.maroon,
                    side: const BorderSide(color: AppColors.maroon),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonBorder,
                    ),
                  ),
                  child: Text(l10n.authLoginButton),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompleteProfileCard extends StatelessWidget {
  const _CompleteProfileCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGold,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.profileCompleteTitle, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.profileCompleteBody,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => context.go(AppRoutes.profileEdit),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.maroon,
                foregroundColor: AppColors.warmWhite,
              ),
              icon: const Icon(Icons.edit_note_rounded),
              label: Text(l10n.profileCompleteButton),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.explored,
    required this.saved,
    required this.visited,
  });

  final int explored;
  final int saved;
  final int visited;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget tile(int n, String label, IconData icon, VoidCallback onTap) =>
        Expanded(
          child: Semantics(
            button: true,
            label: '$n $label',
            excludeSemantics: true,
            child: Material(
              color: AppColors.warmWhite,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.cardBorder,
                side: BorderSide(color: AppColors.border),
              ),
              child: InkWell(
                borderRadius: AppRadius.cardBorder,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Column(
                    children: <Widget>[
                      Icon(icon, size: 20, color: AppColors.terracotta),
                      const SizedBox(height: 2),
                      Text(
                        '$n',
                        style: AppTextStyles.heritageH2.copyWith(height: 1.1),
                      ),
                      Text(
                        label,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    return Row(
      children: <Widget>[
        tile(
          explored,
          l10n.profileStatRegions,
          Icons.map_outlined,
          () => context.go(AppRoutes.journey),
        ),
        const SizedBox(width: AppSpacing.xs),
        tile(
          saved,
          l10n.profileStatSaved,
          Icons.bookmark_border_rounded,
          () => context.go(AppRoutes.saved),
        ),
        const SizedBox(width: AppSpacing.xs),
        tile(
          visited,
          l10n.profileStatVisited,
          Icons.where_to_vote_outlined,
          () => context.go(AppRoutes.journey),
        ),
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.profileNameLabel),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: ProfileNameController.maxLength,
            textInputAction: TextInputAction.done,
            onSubmitted: (String value) => Navigator.of(context).pop(value),
            decoration: InputDecoration(hintText: l10n.profileNameFieldHint),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.profileNameHelp,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.cultureSave),
        ),
      ],
    );
  }
}
