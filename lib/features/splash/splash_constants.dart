abstract final class SplashConstants {
  /// The splash never disappears before this, even if warm-up is instant.
  static const Duration minimumDisplay = Duration(milliseconds: 2000);

  /// Warm-up is abandoned after this so a failure can't trap the user here.
  static const Duration maxWarmUp = Duration(seconds: 4);

  /// Logo fade + scale-in.
  static const Duration logoReveal = Duration(milliseconds: 500);
  static const double logoStartScale = 0.96;

  /// Logo width: 60% of screen width, capped for tablets.
  static const double logoWidthFraction = 0.6;
  static const double logoMaxWidth = 280;
}
