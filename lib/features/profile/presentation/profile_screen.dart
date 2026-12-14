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
import '../../sync/presentation/sync_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../auth/application/auth_controller.dart';
import '../../journey/application/journey_controller.dart';
import '../../saved/application/saved_items_provider.dart';
import '../application/profile_name_controller.dart';
import 'widgets/profile_row.dart';
import '../../../core/widgets/motifs/craft_bands.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final String? localName = ref.watch(profileNameProvider);
    final String? displayName = user?.displayName?.isNotEmpty == true
        ? user!.displayName
        : localName;

    final int explored = ref.watch(exploredRegionsProvider).length;
    final int saved = ref.watch(savedItemsProvider).length;

    return SafeArea(
      bottom: false,
      child: ListView(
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
          const SizedBox(height: AppSpacing.lg),

          // User Account / Authentication Header Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppDecorations.card(),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const GSMedallion(
                      icon: Icons.person_outline_rounded,
                      size: 64,
                      inset: 5,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            user != null
                                ? (user.email ?? '')
                                : l10n.profileNameLabel,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.mutedBrown,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            displayName ?? l10n.profileNameAdd,
                            style: AppTextStyles.title.copyWith(
                              color: displayName == null
                                  ? AppColors.mutedBrown
                                  : AppColors.deepBrown,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.profileEditName,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          _editName(context, ref, displayName, user),
                    ),
                  ],
                ),
                if (user != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  const SyncStatusLine(),
                ],
                if (user == null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.xs),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l10n.authLoginSubtitle,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () => context.push(AppRoutes.login),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.maroon,
                            foregroundColor: AppColors.warmWhite,
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.buttonBorder,
                            ),
                          ),
                          child: Text(l10n.authLoginButton),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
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
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ProfileGroup(
            rows: <Widget>[
              ProfileRow(
                icon: Icons.notifications_none_rounded,
                title: l10n.profileNotifications,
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
              ProfileRow(
                icon: Icons.settings_outlined,
                title: l10n.profileSettings,
                onTap: () => context.go(AppRoutes.profileSettings),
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
              if (user != null)
                ProfileRow(
                  icon: Icons.logout_rounded,
                  title: l10n.authSignOut,
                  onTap: () => _confirmSignOut(context, ref),
                ),
              if (user != null)
                ProfileRow(
                  icon: Icons.person_remove_outlined,
                  title: l10n.accountDelete,
                  onTap: () => _confirmDeleteAccount(context, ref),
                ),
            ],
          ),
        ],
      ),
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
