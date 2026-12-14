import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/category_presentation.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/motifs/abhla.dart';
import '../../../../core/widgets/motifs/craft_bands.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/culture_category.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../sync/presentation/sync_widgets.dart';
import '../../domain/user_profile.dart';
import 'profile_form_fields.dart';

/// "Kutch, Gujarat", "Pune, Maharashtra", or null when nothing was given.
String? profileLocation(UserProfile p, AppLocalizations l10n, String lang) {
  final List<String> parts = <String>[
    if (p.city != null) p.city!,
    if (p.homeArea == HomeArea.gujarat) ...<String>[
      if (GujaratDistrict.byId(p.district) case final GujaratDistrict d)
        d.label(lang),
      l10n.homeAreaGujarat,
    ] else if (p.place != null)
      p.place!,
  ];
  // "Bhuj, Kutch, Gujarat" reads fine; drop repeats such as "Surat, Surat".
  final List<String> unique = <String>[];
  for (final String s in parts) {
    if (!unique.any((String u) => u.toLowerCase() == s.toLowerCase())) {
      unique.add(s);
    }
  }
  return unique.isEmpty ? null : unique.join(', ');
}

/// The signed-in user's card: avatar, name, email and its verification,
/// where they're from, member since, and Edit profile.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.profile,
    required this.fallbackName,
  });

  final User user;
  final UserProfile? profile;
  final String? fallbackName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final UserProfile? p = profile;
    final String name = p?.fullName ?? fallbackName ?? (user.email ?? '');
    final String initials =
        (p ?? UserProfile(fullName: name, homeArea: HomeArea.gujarat)).initials;
    final String? where = p == null ? null : profileLocation(p, l10n, lang);
    final DateTime? since = p?.createdAt ?? user.metadata.creationTime;

    return Container(
      decoration: AppDecorations.card(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 8),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _Avatar(initials: initials),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(name, style: AppTextStyles.heritageH2),
                          if (where != null)
                            _IconLine(Icons.place_outlined, where),
                          if (since != null)
                            _IconLine(
                              Icons.event_available_outlined,
                              l10n.profileMemberSince(
                                _monthYear(context, since),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _EmailLine(user: user),
                const SizedBox(height: AppSpacing.xs),
                const SyncStatusLine(),
                if (p != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () => context.go(AppRoutes.profileEdit),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      foregroundColor: AppColors.maroon,
                      side: const BorderSide(color: AppColors.maroon),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonBorder,
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l10n.profileEdit),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _monthYear(BuildContext context, DateTime d) {
    final String tag = Localizations.localeOf(context).toLanguageTag();
    try {
      return DateFormat.yMMM(tag).format(d);
    } catch (_) {
      return DateFormat.yMMM().format(d);
    }
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: <Widget>[
        Icon(icon, size: 15, color: AppColors.mutedBrown),
        const SizedBox(width: AppSpacing.xxs),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.mutedBrown,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Initials inside a maroon disc with a gold ring and a small mirror.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 72,
        height: 72,
        child: Stack(
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.maroon,
                border: Border.all(color: AppColors.gold, width: 3),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.maroon.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                initials.toUpperCase(),
                style: AppTextStyles.heritageH2.copyWith(
                  color: AppColors.warmWhite,
                  height: 1.1,
                ),
              ),
            ),
            const Positioned(right: 0, bottom: 2, child: GSAbhla(size: 20)),
          ],
        ),
      ),
    );
  }
}

/// The email, with "Verified" or a way to verify it.
class _EmailLine extends ConsumerStatefulWidget {
  const _EmailLine({required this.user});

  final User user;

  @override
  ConsumerState<_EmailLine> createState() => _EmailLineState();
}

class _EmailLineState extends ConsumerState<_EmailLine> {
  late bool _verified = widget.user.emailVerified;
  bool _busy = false;

  Future<void> _check() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState m = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final bool ok = await ref
        .read(authControllerProvider.notifier)
        .refreshEmailVerified();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _verified = ok;
    });
    m.showSnackBar(
      SnackBar(
        content: Text(ok ? l10n.profileVerifyDone : l10n.profileVerifyStill),
      ),
    );
  }

  Future<void> _resend() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState m = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final bool ok = await ref
        .read(authControllerProvider.notifier)
        .resendVerification();
    if (!mounted) return;
    setState(() => _busy = false);
    m.showSnackBar(
      SnackBar(
        content: Text(ok ? l10n.signupVerifySent : l10n.authErrorTooMany),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String email = widget.user.email ?? '';
    final bool verified = _verified || widget.user.emailVerified;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: verified
            ? AppColors.green.withValues(alpha: 0.07)
            : AppColors.lightGold,
        borderRadius: AppRadius.smallBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.email_outlined,
                size: 18,
                color: AppColors.mutedBrown,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  email,
                  style: AppTextStyles.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                verified ? Icons.verified_rounded : Icons.error_outline_rounded,
                size: 16,
                color: verified ? AppColors.green : AppColors.terracotta,
              ),
              const SizedBox(width: 2),
              Text(
                verified
                    ? l10n.profileEmailVerified
                    : l10n.profileEmailNotVerified,
                style: AppTextStyles.caption.copyWith(
                  color: verified ? AppColors.green : AppColors.terracotta,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (!verified)
            Wrap(
              alignment: WrapAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: _busy ? null : _resend,
                  child: Text(l10n.profileVerifyResend),
                ),
                TextButton(
                  onPressed: _busy ? null : _check,
                  child: Text(l10n.profileVerifyCheck),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// "My details": every profile field in one card, with "Not added" for
/// the optional ones left empty, and interests as chips.
class ProfileDetailsCard extends StatelessWidget {
  const ProfileDetailsCard({super.key, required this.profile, this.email});

  final UserProfile profile;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final UserProfile p = profile;
    final String from = switch (p.homeArea) {
      HomeArea.gujarat =>
        GujaratDistrict.byId(p.district) == null
            ? l10n.homeAreaGujarat
            : '${GujaratDistrict.byId(p.district)!.label(lang)}, '
                  '${l10n.homeAreaGujarat}',
      HomeArea.india =>
        p.place == null
            ? l10n.homeAreaIndia
            : '${p.place}, ${l10n.homeAreaIndia}',
      HomeArea.abroad => p.place ?? l10n.homeAreaAbroad,
    };
    final List<(IconData, String, String?)> rows =
        <(IconData, String, String?)>[
          (Icons.badge_outlined, l10n.authFullNameLabel, p.fullName),
          (Icons.phone_iphone_rounded, l10n.profileFieldPhone, p.phone),
          (Icons.public_rounded, l10n.profileFieldFrom, from),
          (Icons.location_city_outlined, l10n.profileFieldCity, p.city),
          (
            Icons.cake_outlined,
            l10n.profileFieldAge,
            p.ageGroup == null ? null : ageGroupLabel(p.ageGroup!),
          ),
          (
            Icons.translate_rounded,
            l10n.profileFieldLanguage,
            languageLabel(p.language),
          ),
        ];
    return Container(
      decoration: AppDecorations.card(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.profileDetails,
                    style: AppTextStyles.heritageH3,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.profileEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => context.go(AppRoutes.profileEdit),
              ),
            ],
          ),
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: 1),
            _DetailRow(icon: rows[i].$1, label: rows[i].$2, value: rows[i].$3),
          ],
          if (p.about != null) ...<Widget>[
            const Divider(height: 1),
            _DetailRow(
              icon: Icons.format_quote_rounded,
              label: l10n.profileFieldAbout,
              value: p.about,
            ),
          ],
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.profileFieldInterests,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (p.interests.isEmpty)
                  Text(
                    l10n.profileNotAdded,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                else
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      for (final CultureCategory c in p.interests)
                        Chip(
                          avatar: Icon(
                            c.icon,
                            size: 16,
                            color: AppColors.maroon,
                          ),
                          label: Text(c.label(l10n)),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: '$label: ${value ?? l10n.profileNotAdded}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 20, color: AppColors.terracotta),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                  Text(
                    value ?? l10n.profileNotAdded,
                    style: value == null
                        ? AppTextStyles.body.copyWith(
                            color: AppColors.mutedBrown,
                            fontStyle: FontStyle.italic,
                          )
                        : AppTextStyles.bodyLarge,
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
