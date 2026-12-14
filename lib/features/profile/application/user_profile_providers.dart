import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/firebase/firebase_providers.dart';
import '../../auth/application/auth_controller.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';
import 'profile_name_controller.dart';

/// Null when Firebase isn't running (tests, or startup failed).
final profileRepositoryProvider = Provider<ProfileRepository?>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) return null;
  return FirestoreProfileRepository(ref.watch(firestoreProvider));
});

/// The signed-in user's profile; null when signed out or not filled in yet.
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final ProfileRepository? repo = ref.watch(profileRepositoryProvider);
  final User? user = ref.watch(currentUserProvider);
  if (repo == null || user == null) return Stream<UserProfile?>.value(null);
  return repo.watch(user.uid);
});

/// The name used to greet the user: their profile name when signed in,
/// otherwise the optional name kept on the phone.
final greetingNameProvider = Provider<String?>((ref) {
  final UserProfile? profile = ref.watch(userProfileProvider).value;
  if (profile != null) return profile.firstName;
  return ref.watch(profileNameProvider);
});
