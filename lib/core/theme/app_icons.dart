/// Icon guidelines (spec section 14).
///
/// * Rounded outline language, stroke about 1.8-2 px at 24 px size.
/// * Use the Material `*_outlined` / `*_rounded` icons for utility actions.
/// * Cultural categories (thali, dhol, garba, stepwell, ...) get custom SVG
///   icons in the same stroke weight. They arrive with `flutter_svg`.
/// * Never use emojis as final UI icons.
/// * Tap targets are at least 48 px even when the glyph is smaller.
abstract final class AppIconSizes {
  static const double small = 16;
  static const double medium = 20;
  static const double standard = 24;
  static const double large = 32;
  static const double feature = 48; // empty states, category tiles

  static const double minTapTarget = 48;
}
