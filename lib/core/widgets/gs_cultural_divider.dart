import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'motifs/abhla.dart';
import 'motifs/craft_bands.dart';
import 'motifs/motif_colors.dart';

/// A hairline with two kairi buds and a mirror in the centre, like the
/// centre of an embroidered border. Decorative, so hidden from screen
/// readers. Use it to close a heading, not between every section.
class GSCulturalDivider extends StatelessWidget {
  const GSCulturalDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const Widget line = Expanded(
      child: SizedBox(
        height: 1,
        child: ColoredBox(color: AppColors.border),
      ),
    );
    return ExcludeSemantics(
      child: Row(
        children: <Widget>[
          line,
          const SizedBox(width: AppSpacing.sm),
          Transform.flip(
            flipX: true,
            child: const GSKairi(size: 12, color: MotifColors.marigold),
          ),
          const SizedBox(width: 4),
          const GSAbhla(size: 16, ring: AppColors.maroon),
          const SizedBox(width: 4),
          const GSKairi(size: 12, color: MotifColors.marigold),
          const SizedBox(width: AppSpacing.sm),
          line,
        ],
      ),
    );
  }
}
