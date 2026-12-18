import 'dart:ui' show Locale;

/// Text in Gujarati (required) and English (optional).
/// English falls back to Gujarati, so the UI never shows an empty string.
class LocalizedText {
  const LocalizedText({required this.gu, this.en});

  final String gu;
  final String? en;

  String resolve(Locale locale) {
    return locale.languageCode == 'en' ? (en ?? gu) : gu;
  }

  /// The other language, for showing both ("Patola / પટોળું" style).
  /// `null` when there is no distinct second version.
  String? alternate(Locale locale) {
    final String? english = en;
    if (english == null || english == gu) return null;
    return locale.languageCode == 'en' ? gu : english;
  }
}
