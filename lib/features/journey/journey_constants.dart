abstract final class JourneyConstants {
  /// Thread drawing time on the journey map. Longer than the standard
  /// 300-400 ms because it is a special branded animation (spec section 29).
  static const Duration threadDraw = Duration(milliseconds: 900);

  static const int maxListed = 20;
}
