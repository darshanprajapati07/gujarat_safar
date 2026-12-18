import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/shared_preferences_provider.dart';
import '../firebase/firebase_providers.dart';
import 'collection_switch.dart';

/// The user's choice about usage statistics and crash reports.
/// `null` = not asked yet, which counts as "no".
final analyticsConsentProvider =
    NotifierProvider<AnalyticsConsentController, bool?>(
      AnalyticsConsentController.new,
    );

class AnalyticsConsentController extends Notifier<bool?> {
  static const String storageKey = 'analytics_consent';

  @override
  bool? build() => ref.watch(sharedPreferencesProvider).getBool(storageKey);

  Future<void> set(bool allowed) async {
    state = allowed;
    await ref.read(sharedPreferencesProvider).setBool(storageKey, allowed);
    if (!ref.read(firebaseAvailableProvider)) return;
    try {
      await ref.read(collectionSwitchProvider)(allowed);
    } catch (_) {
      // The choice is saved; it is applied again on the next start.
    }
  }
}
