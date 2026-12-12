import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../onboarding_constants.dart';

/// `true` once the user has finished or skipped onboarding.
final NotifierProvider<OnboardingController, bool> onboardingCompleteProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);

class OnboardingController extends Notifier<bool> {
  @override
  bool build() {
    return ref
            .watch(sharedPreferencesProvider)
            .getBool(OnboardingConstants.completeKey) ??
        false;
  }

  Future<void> complete() async {
    state = true;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(OnboardingConstants.completeKey, true);
  }
}
