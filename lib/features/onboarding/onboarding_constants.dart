abstract final class OnboardingConstants {
  static const String completeKey = 'onboarding_complete';
  static const int pageCount = 3;

  /// Medallion diameter as a fraction of the page height, with limits so it
  /// stays sensible on small phones and tablets.
  static const double medallionHeightFraction = 0.28;
  static const double medallionMinSize = 96;
  static const double medallionMaxSize = 176;
  static const double medallionInset = 8;
  static const double medallionIconFraction = 0.4;

  static const double dotSize = 8;
  static const double dotActiveWidth = 24;
}
