import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../profile/application/profile_name_controller.dart';
import '../../profile/application/user_profile_providers.dart';

/// The name on the passport: the profile's full name, else the account's
/// display name, else the name typed on this phone, else "Traveller".
String passportHolderName(BuildContext context, WidgetRef ref) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final User? user = ref.watch(currentUserProvider);
  final String? local = ref.watch(profileNameProvider);
  final String? profileName = ref.watch(userProfileProvider).value?.fullName;
  return profileName ??
      (user?.displayName?.isNotEmpty == true
          ? user!.displayName!
          : (local?.isNotEmpty == true ? local! : l10n.passportHolder));
}
