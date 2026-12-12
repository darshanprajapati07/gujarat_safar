import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A hairline with a small gold diamond in the centre. Decorative, so it is
/// hidden from screen readers. Use it to close a heading, not between every
/// section.
class GSCulturalDivider extends StatelessWidget {
  const GSCulturalDivider({super.key});

  static const double _diamond = 7;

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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: const SizedBox(
                width: _diamond,
                height: _diamond,
                child: ColoredBox(color: AppColors.gold),
              ),
            ),
          ),
          line,
        ],
      ),
    );
  }
}