import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radius.dart';

/// A softly pulsing skeleton block. Holds still when the user has turned
/// animations off. Hidden from screen readers; wrap a group in a labelled
/// Semantics instead.
class GSLoading extends StatefulWidget {
  const GSLoading({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = AppRadius.cardBorder,
  });

  static const Duration pulse = Duration(milliseconds: 900);

  final double height;
  final double? width;
  final BorderRadius borderRadius;

  @override
  State<GSLoading> createState() => _GSLoadingState();
}

class _GSLoadingState extends State<GSLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GSLoading.pulse,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.curveInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _opacity,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: widget.borderRadius,
          ),
        ),
      ),
    );
  }
}
