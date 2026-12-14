import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/contact_links.dart';

/// "Get in touch". Buttons are disabled when [enabled] is false, which only
/// the debug preview uses.
class ArtisanContactSection extends StatelessWidget {
  const ArtisanContactSection({
    super.key,
    required this.actions,
    required this.enabled,
  });

  final List<ContactAction> actions;
  final bool enabled;

  static IconData _icon(ContactKind kind) => switch (kind) {
    ContactKind.call => Icons.call_outlined,
    ContactKind.whatsApp => Icons.chat_outlined,
    ContactKind.email => Icons.mail_outline_rounded,
    ContactKind.website => Icons.language_rounded,
  };

  static String _label(AppLocalizations l10n, ContactKind kind) =>
      switch (kind) {
        ContactKind.call => l10n.artisanCall,
        ContactKind.whatsApp => l10n.artisanWhatsApp,
        ContactKind.email => l10n.artisanEmail,
        ContactKind.website => l10n.artisanWebsite,
      };

  Future<void> _open(BuildContext context, Uri uri) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String failed = AppLocalizations.of(context).artisanContactFailed;
    bool opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l10n.artisanSectionContact,
              style: AppTextStyles.heritageH3,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.artisanContactNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final ContactAction action in actions)
                OutlinedButton.icon(
                  onPressed: enabled ? () => _open(context, action.uri) : null,
                  icon: Icon(_icon(action.kind)),
                  label: Text(_label(l10n, action.kind)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // The app sells nothing: say so where people are about to buy.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.handshake_outlined,
                size: 18,
                color: AppColors.green,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.supportBuyDirect,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
