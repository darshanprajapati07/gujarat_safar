import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// "Sources" list shown at the bottom of detail pages. Web links open in the
/// browser and show their site name; other references (books, interviews)
/// stay plain text.
class GSReferences extends StatelessWidget {
  const GSReferences({super.key, required this.references});

  final List<String> references;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            AppLocalizations.of(context).cultureSectionReferences,
            style: AppTextStyles.title,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final String reference in references)
          _ReferenceRow(reference: reference.trim()),
      ],
    );
  }
}

/// The https link inside [reference], or `null` if it is plain text.
Uri? referenceLink(String reference) {
  final Uri? uri = Uri.tryParse(reference);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
  return uri;
}

/// "kachchh.nic.in" for "https://www.kachchh.nic.in/tourist-place/…".
String referenceSiteName(Uri uri) =>
    uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    final Uri? link = referenceLink(reference);
    final TextStyle muted = AppTextStyles.bodySmall.copyWith(
      color: AppColors.mutedBrown,
    );
    if (link == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Text(reference, style: muted),
      );
    }
    final String path = Uri.decodeFull(link.path)
        .split('/')
        .where((String part) => part.isNotEmpty)
        .join(' › ');
    return Semantics(
      link: true,
      label: referenceSiteName(link),
      excludeSemantics: true,
      child: InkWell(
        onTap: () async {
          final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
            context,
          );
          final String failed = AppLocalizations.of(context)
              .artisanContactFailed;
          final bool opened = await launchUrl(
            link,
            mode: LaunchMode.externalApplication,
          ).catchError((Object _) => false);
          if (!opened) {
            messenger?.showSnackBar(SnackBar(content: Text(failed)));
          }
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: <Widget>[
              const Icon(Icons.link_rounded, size: 20, color: AppColors.maroon),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      referenceSiteName(link),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.maroon,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (path.isNotEmpty)
                      Text(
                        path,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                  ],
                ),
              ),
              const Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: AppColors.mutedBrown,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
