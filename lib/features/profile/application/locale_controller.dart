import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';

/// The app language: Gujarati (default) or English. Anything else stored on
/// the device falls back to Gujarati.
final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  static const String storageKey = 'app_language';

  @override
  Locale build() {
    final String? code = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    return Locale(code == 'en' ? 'en' : 'gu');
  }

  Future<void> set(Locale locale) async {
    final String code = locale.languageCode == 'en' ? 'en' : 'gu';
    state = Locale(code);
    await ref.read(sharedPreferencesProvider).setString(storageKey, code);
  }
}
