abstract final class JourneyConstants {
  /// Thread drawing time. Longer than the standard 300-400 ms because it is
  /// a special branded animation (spec section 29).
  static const Duration threadDraw = Duration(milliseconds: 900);

  static const double rowMinHeight = 88;

  /// Row height also grows with the user's text-size setting.
  static const double rowTextReference = 84;

  static const double nodeRadius = 12;
  static const double ringRadius = 17;
  static const double innerDotRadius = 4;

  static const double leftFraction = 0.18;
  static const double rightFraction = 0.82;

  static const double baseStroke = 2;
  static const double threadStroke = 3;
  static const double labelGap = 12;

  static const int maxListed = 20;
}