import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font family names; must match the `family:` entries in pubspec.yaml.
abstract final class AppFontFamilies {
  /// Default UI font.
  static const String sansGujarati = 'NotoSansGujarati';

  /// Cultural / heritage body serif (kept for long quotes).
  static const String serifGujarati = 'NotoSerifGujarati';

  /// Display headings: Baloo Bhai 2, rounded like hand-painted Gujarati
  /// shop signs. Has Gujarati and Latin.
  static const String display = 'BalooBhai2';

  /// English text.
  static const String sansLatin = 'NotoSans';

  /// Tried in order when a glyph is missing from the primary font.
  static const List<String> fallback = [sansLatin];
}

/// Type scale (spec section 6).
///
/// Notes:
/// * Line heights are deliberately generous: Gujarati vowel signs sit above
///   and below the line and clip at tight heights.
/// * No letter-spacing anywhere: it can break Gujarati conjunct rendering.
/// * For secondary text use `.copyWith(color: AppColors.mutedBrown)`.
///   Muted Brown on Cream is roughly 4.7:1 by my calculation; confirm with a
///   contrast checker during Phase 17.
abstract final class AppTextStyles {
  static TextStyle _style(
    double size,
    FontWeight weight,
    double height, {
    String family = AppFontFamilies.sansGujarati,
  }) {
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: AppFontFamilies.fallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: AppColors.deepBrown,
    );
  }

  // UI scale
  static final TextStyle display = _style(32, FontWeight.w700, 1.25);
  static final TextStyle h1 = _style(28, FontWeight.w700, 1.3);
  static final TextStyle h2 = _style(24, FontWeight.w600, 1.35);
  static final TextStyle h3 = _style(20, FontWeight.w600, 1.4);
  static final TextStyle title = _style(18, FontWeight.w600, 1.4);
  static final TextStyle bodyLarge = _style(16, FontWeight.w400, 1.55);
  static final TextStyle body = _style(14, FontWeight.w400, 1.55);
  static final TextStyle bodySmall = _style(13, FontWeight.w400, 1.5);
  static final TextStyle caption = _style(12, FontWeight.w500, 1.4);
  static final TextStyle button = _style(14, FontWeight.w600, 1.3);
  static final TextStyle overline = _style(11, FontWeight.w700, 1.3);

  // Heritage headings: Baloo Bhai 2 for titles that carry the Gujarati
  // voice of the app. Its tall vowel signs need a little more line height.
  static final TextStyle heritageDisplay = display.copyWith(
    fontFamily: AppFontFamilies.display,
    fontWeight: FontWeight.w800,
    height: 1.3,
  );
  static final TextStyle heritageH1 = h1.copyWith(
    fontFamily: AppFontFamilies.display,
    fontWeight: FontWeight.w800,
    height: 1.3,
  );
  static final TextStyle heritageH2 = h2.copyWith(
    fontFamily: AppFontFamilies.display,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );
  static final TextStyle heritageH3 = h3.copyWith(
    fontFamily: AppFontFamilies.display,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );

  /// Material text slots. Slots the spec scale doesn't define alias the
  /// nearest token. In feature code, prefer the named styles above.
  static final TextTheme textTheme = TextTheme(
    displayLarge: display,
    displayMedium: h1,
    displaySmall: h2,
    headlineLarge: h1,
    headlineMedium: h2,
    headlineSmall: h3,
    titleLarge: title,
    titleMedium: bodyLarge.copyWith(fontWeight: FontWeight.w600),
    titleSmall: body.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: bodyLarge,
    bodyMedium: body,
    bodySmall: bodySmall,
    labelLarge: button,
    labelMedium: caption,
    labelSmall: overline,
  );
}
