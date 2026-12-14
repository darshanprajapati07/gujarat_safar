import 'package:flutter/painting.dart';

import '../../theme/app_colors.dart';

/// Festive colours for Gujarati motifs: the toran, mirror work, Bandhani
/// and kites. Brand colours stay in [AppColors]; these only decorate.
abstract final class MotifColors {
  /// Marigold (genda) orange of torans and garlands.
  static const Color marigold = Color(0xFFE8832A);

  /// Peacock green used in embroidery and Patola.
  static const Color peacock = Color(0xFF1F7A5A);

  /// Kumkum red of Bandhani and wedding cloth.
  static const Color kumkum = Color(0xFFC0392B);

  /// Indigo of Ajrakh and block prints.
  static const Color indigo = Color(0xFF233C6E);

  /// Turmeric yellow.
  static const Color haldi = Color(0xFFE9B949);

  /// Mirror (abhla) glass: a cool silver with a light rim.
  static const Color mirror = Color(0xFFD6DEE3);
  static const Color mirrorLight = Color(0xFFF6F9FB);

  /// White mud relief of Lippan work.
  static const Color lippanWhite = Color(0xFFFBF5EA);

  /// Terracotta mud wall.
  static const Color mud = Color(0xFFB5653A);

  static const Color maroon = AppColors.maroon;
  static const Color gold = AppColors.gold;
  static const Color cream = AppColors.cream;

  /// Pennant colours of a toran, in order.
  static const List<Color> toran = <Color>[
    marigold,
    peacock,
    maroon,
    haldi,
    kumkum,
  ];
}
