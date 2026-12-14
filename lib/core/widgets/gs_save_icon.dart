import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import 'motifs/abhla.dart';

/// The bookmark icon. Switching state plays a small scale-and-fade at the
/// standard 200 ms, and does nothing when animations are turned off.
class GSSaveIcon extends StatelessWidget {
  const GSSaveIcon({super.key, required this.saved});

  final bool saved;

  @override
  Widget build(BuildContext context) {
    return GSMirrorShine(
      active: saved,
      child: AnimatedSwitcher(
        duration: AppMotion.resolve(context, AppMotion.fast),
        switchInCurve: AppMotion.curve,
        transitionBuilder: (Widget child, Animation<double> animation) =>
            FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
                child: child,
              ),
            ),
        child: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          key: ValueKey<bool>(saved),
          color: saved ? AppColors.maroon : null,
        ),
      ),
    );
  }
}
