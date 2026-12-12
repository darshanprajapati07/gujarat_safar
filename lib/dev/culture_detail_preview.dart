import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/widgets/gs_textile_background.dart';
import '../features/culture/presentation/culture_detail_view.dart';
import 'test_culture_item.dart';

/// DEBUG ONLY. The router registers this route only when `kDebugMode` is true.
/// Strings are hard-coded English on purpose; this file never ships.
class CultureDetailPreview extends StatelessWidget {
  const CultureDetailPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const GSTextileBackground(
      child: CultureDetailView(
        item: testCultureItem,
        banner: _TestBanner(),
      ),
    );
  }
}

class _TestBanner extends StatelessWidget {
  const _TestBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: AppRadius.smallBorder,
        border: Border.all(color: AppColors.error),
      ),
      child: Text(
        'TEST DATA · placeholder content, not real culture. '
            'Debug builds only.',
        style: AppTextStyles.caption.copyWith(color: AppColors.error),
      ),
    );
  }
}