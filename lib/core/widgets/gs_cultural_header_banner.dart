import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Traditional Gujarati Toran (decorative door hanging motif) header ornament.
class GSCulturalHeaderBanner extends StatelessWidget {
  const GSCulturalHeaderBanner({
    super.key,
    this.height = 12,
    this.accentColor = AppColors.maroon,
    this.goldColor = AppColors.gold,
  });

  final double height;
  final Color accentColor;
  final Color goldColor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ToranPainter(
            accentColor: accentColor,
            goldColor: goldColor,
          ),
        ),
      ),
    );
  }
}

class _ToranPainter extends CustomPainter {
  const _ToranPainter({
    required this.accentColor,
    required this.goldColor,
  });

  final Color accentColor;
  final Color goldColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = goldColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final Paint fillPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    // Top gold line
    canvas.drawLine(
      const Offset(0, 1),
      Offset(size.width, 1),
      linePaint,
    );

    // Repeated small arches (Toran leaves/scallops)
    const double archWidth = 24.0;
    final int count = (size.width / archWidth).ceil();

    for (int i = 0; i < count; i++) {
      final double left = i * archWidth;
      final double right = math.min(left + archWidth, size.width);
      final double mid = (left + right) / 2;

      final Path archPath = Path()
        ..moveTo(left, 1)
        ..quadraticBezierTo(mid, size.height, right, 1)
        ..close();

      canvas.drawPath(archPath, fillPaint);

      // Gold dot at the tip of each arch
      canvas.drawCircle(
        Offset(mid, size.height - 2),
        1.5,
        Paint()..color = goldColor,
      );
    }
  }

  @override
  bool shouldRepaint(_ToranPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor ||
      oldDelegate.goldColor != goldColor;
}
