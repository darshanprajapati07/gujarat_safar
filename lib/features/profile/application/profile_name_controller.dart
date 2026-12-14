import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';

/// The optional display name, kept on the device only. `null` means no name.
final profileNameProvider = NotifierProvider<ProfileNameController, String?>(
  ProfileNameController.new,
);

class ProfileNameController extends Notifier<String?> {
  static const String storageKey = 'profile_name';
  static const int maxLength = 40;

  @override
  String? build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey)
        ?.trim();
    return (raw == null || raw.isEmpty) ? null : raw;
  }

  /// An empty or blank value removes the name.
  Future<void> setName(String? raw) async {
    final String? value = raw?.trim();
    if (value == null || value.isEmpty) {
      state = null;
      await ref.read(sharedPreferencesProvider).remove(storageKey);
      return;
    }
    state = value;
    await ref.read(sharedPreferencesProvider).setString(storageKey, value);
  }
}
