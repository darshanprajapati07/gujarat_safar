import 'package:flutter/painting.dart';

/// Tunable values for the woven-fabric background (spec sections 9-10, 45).
/// Adjust these to change the look; the painting code has no magic numbers.
abstract final class TextileConstants {
  /// Distance between threads, in logical pixels. Smaller = finer cloth.
  static const double threadPitch = 3.0;

  /// The tile is [cellsPerTile] x [cellsPerTile] threads before it repeats.
  /// At 3 px pitch that is 240 logical px; irregularities repeat that often.
  static const int cellsPerTile = 80;

  /// Fraction of each pitch left as the gap between threads.
  static const double gapRatio = 0.22;

  /// Never let a thread pitch drop below this many device pixels.
  static const int minPhysicalPitch = 3;

  /// Fixed seed so every launch draws the same cloth (Gujarat was formed in
  /// 1960).
  static const int seed = 1960;

  /// About 1 in N thread crossings is a slightly uneven, "slubbed" thread.
  static const int slubOdds = 70;

  // Colours are all within a few percent of Cream (#FFF8E8) so the cloth
  // reads as texture rather than pattern.
  static const Color gap = Color(0xFFF0E4CC);
  static const Color threadLight = Color(0xFFFFFCF0);
  static const Color threadDeep = Color(0xFFFAF1DC);
  static const Color highlight = Color(0x59FFFFFF);

  /// How far the thread passing *under* a crossing is shaded toward [gap].
  static const double underThreadShade = 0.6;

  /// Selvedge (woven border) stripe positions, in logical px from each edge.
  static const double selvedgeMaroonInset = 4;
  static const double selvedgeGoldInset = 8;

  /// Bandhani corner dots: lattice spacing and how far they reach.
  static const double bandhaniStep = 10;
  static const double bandhaniReach = 150;
}
