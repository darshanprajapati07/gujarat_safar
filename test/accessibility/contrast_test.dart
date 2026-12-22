import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/theme/app_colors.dart';

double _channel(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);

/// WCAG contrast ratio, 1 to 21.
double contrast(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  // Text needs 4.5:1. Icons, borders and graphics need 3:1.
  final List<(String, Color, Color, double)>
  pairs = <(String, Color, Color, double)>[
    ('body text on cream', AppColors.deepBrown, AppColors.cream, 4.5),
    ('body text on cards', AppColors.deepBrown, AppColors.warmWhite, 4.5),
    ('secondary text on cream', AppColors.mutedBrown, AppColors.cream, 4.5),
    ('secondary text on cards', AppColors.mutedBrown, AppColors.warmWhite, 4.5),
    ('body text on light gold', AppColors.deepBrown, AppColors.lightGold, 4.5),
    ('maroon text on cream', AppColors.maroon, AppColors.cream, 4.5),
    ('maroon text on cards', AppColors.maroon, AppColors.warmWhite, 4.5),
    ('chip text', AppColors.maroon, AppColors.lightMaroon, 4.5),
    ('primary button', AppColors.cream, AppColors.maroon, 4.5),
    ('gold button', AppColors.deepBrown, AppColors.gold, 4.5),
    ('error text on cream', AppColors.error, AppColors.cream, 4.5),
    ('snackbar text', AppColors.cream, AppColors.deepBrown, 4.5),
    ('snackbar action', AppColors.gold, AppColors.deepBrown, 4.5),
    ('terracotta icon on cream', AppColors.terracotta, AppColors.cream, 3.0),
    ('green icon on cream', AppColors.green, AppColors.cream, 3.0),
    ('blue icon on cream', AppColors.blue, AppColors.cream, 3.0),
    ('input border on cards', AppColors.mutedBrown, AppColors.warmWhite, 3.0),
  ];

  group('colour contrast', () {
    for (final (String name, Color fg, Color bg, double min) in pairs) {
      test(name, () {
        final double ratio = contrast(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(min),
          reason: '$name is ${ratio.toStringAsFixed(2)}:1, needs $min:1',
        );
      });
    }
  });
}
