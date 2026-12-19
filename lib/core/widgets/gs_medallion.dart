import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A thin gold ring around a Light Maroon disc, like a bangle. Decorative,
/// so it is hidden from screen readers.
class GSMedallion extends StatelessWidget {
  const GSMedallion({
    super.key,
    required this.icon,
    required this.size,
    this.inset = 8,
    this.iconFraction = 0.4,
  });

  final IconData icon;
  final double size;
  final double inset;
  final double iconFraction;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(inset),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gold, width: 1.5),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.lightMaroon,
          ),
          child: Center(
            child: Icon(
              icon,
              size: size * iconFraction,
              color: AppColors.maroon,
            ),
          ),
        ),
      ),
    );
  }
}
