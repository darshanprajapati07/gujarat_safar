import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

/// The Gujarat Safar logo.
///
/// Reads `assets/logo/gujarat_safar_logo.png`. If that file fails to load,
/// a refined cultural emblem with traditional Gujarati typography is shown.
class GSLogo extends StatelessWidget {
  const GSLogo({super.key, required this.width});

  static const String assetPath = 'assets/logo/gujarat_safar_logo.png';

  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      fit: BoxFit.contain,
      semanticLabel: AppLocalizations.of(context).appName,
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) => _LogoPlaceholder(width: width),
    );
  }
}

class _LogoPlaceholder extends StatelessWidget {
  const _LogoPlaceholder({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final double height = width * 0.55;
    return Semantics(
      label: AppLocalizations.of(context).appName,
      image: true,
      child: Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: AppColors.gold, width: 1.5),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x102D1F17),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'ગુજરાત સફર',
                  style: AppTextStyles.heritageH2.copyWith(
                    color: AppColors.maroon,
                    fontSize: (width * 0.13).clamp(16.0, 26.0),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'GUJARAT SAFAR',
              style: AppTextStyles.overline.copyWith(
                color: AppColors.mutedBrown,
                letterSpacing: 1.5,
                fontSize: (width * 0.05).clamp(8.0, 11.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
