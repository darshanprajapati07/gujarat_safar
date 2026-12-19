import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Round button with a light backing so it stays visible over any photo.
/// The 48 px size is also the tap target.
class GSRoundButton extends StatelessWidget {
  const GSRoundButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: icon,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.warmWhite.withValues(alpha: 0.92),
        foregroundColor: AppColors.deepBrown,
      ),
    );
  }
}
