import 'package:flutter/widgets.dart';

/// Animation constants (spec section 29).
abstract final class AppMotion {
  static const Duration micro = Duration(milliseconds: 120); // 100-150ms
  static const Duration fast = Duration(milliseconds: 200); // buttons, cards
  static const Duration standard = Duration(milliseconds: 250);
  static const Duration page = Duration(milliseconds: 300);
  static const Duration hero = Duration(milliseconds: 350); // 300-400ms

  static const Curve curve = Curves.easeOut;
  static const Curve curveIn = Curves.easeIn;
  static const Curve curveInOut = Curves.easeInOut;

  /// Returns [Duration.zero] when the user has turned animations off in
  /// system settings. Use it for any non-essential animation.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
