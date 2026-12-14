import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../profile/application/user_profile_providers.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';

/// Provides the [FirebaseAuth] instance.
final Provider<FirebaseAuth> firebaseAuthProvider = Provider<FirebaseAuth>(
  (Ref ref) => FirebaseAuth.instance,
);

/// Listens to auth state changes.
final StreamProvider<User?> authStateProvider = StreamProvider<User?>((
  Ref ref,
) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// Returns the current signed in [User], or null if signed out.
final Provider<User?> currentUserProvider = Provider<User?>((Ref ref) {
  return ref.watch(authStateProvider).value;
});

/// Handles authentication operations and loading/error states.
class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue<void>.data(null);

  FirebaseAuth get _auth => ref.read(firebaseAuthProvider);

  /// Signs in with email and password.
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue<void>.loading();
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      state = const AsyncValue<void>.data(null);
      return true;
    } on FirebaseAuthException catch (e, st) {
      debugPrint('Auth sign in error: ${e.code} - ${e.message}');
      state = AsyncValue<void>.error(e, st);
      return false;
    } catch (e, st) {
      debugPrint('Auth sign in error: $e');
      state = AsyncValue<void>.error(e, st);
      return false;
    }
  }

  /// Creates the account, then the user's profile, then sends the email
  /// verification link. Returns false only when the account itself could
  /// not be created; a profile that failed to save is reported through
  /// [lastProfileSaveFailed] so the user can finish it from Profile.
  Future<bool> register({
    required String email,
    required String password,
    required UserProfile profile,
  }) async {
    state = const AsyncValue<void>.loading();
    lastProfileSaveFailed = false;
    final User? user;
    try {
      final UserCredential credential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      user = credential.user;
    } on FirebaseAuthException catch (e, st) {
      debugPrint('Auth register error: ${e.code}');
      state = AsyncValue<void>.error(e, st);
      return false;
    } catch (e, st) {
      debugPrint('Auth register error: $e');
      state = AsyncValue<void>.error(e, st);
      return false;
    }
    if (user != null) {
      try {
        await user.updateDisplayName(profile.fullName.trim());
      } catch (e) {
        debugPrint('Display name not set: $e');
      }
      try {
        final ProfileRepository? repo = ref.read(profileRepositoryProvider);
        if (repo == null) throw StateError('No database');
        await repo.create(user.uid, profile);
      } catch (e) {
        debugPrint('Profile not saved: $e');
        lastProfileSaveFailed = true;
      }
      try {
        await user.sendEmailVerification();
      } catch (e) {
        debugPrint('Verification email not sent: $e');
      }
    }
    state = const AsyncValue<void>.data(null);
    return true;
  }

  /// Set by [register] when the account was made but its profile wasn't.
  bool lastProfileSaveFailed = false;

  /// Sends the email verification link again.
  Future<bool> resendVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return true;
    } catch (e) {
      debugPrint('Verification email not sent: $e');
      return false;
    }
  }

  /// Reloads the user and says whether their email is now verified.
  Future<bool> refreshEmailVerified() async {
    final User? user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
    } catch (e) {
      debugPrint('Reload failed: $e');
    }
    return _auth.currentUser?.emailVerified ?? false;
  }

  /// Sign-up passwords: at least 8 characters with a letter and a digit.
  static bool isStrongEnough(String password) =>
      password.length >= 8 &&
      RegExp(r'[A-Za-z]').hasMatch(password) &&
      RegExp(r'[0-9]').hasMatch(password);

  /// 0 weak, 1 fair, 2 strong: a rough guide shown while typing.
  static int strength(String password) {
    if (!isStrongEnough(password)) return 0;
    int score = 0;
    if (password.length >= 12) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    return score >= 2 ? 2 : 1;
  }

  /// Sends a password reset email.
  Future<bool> sendPasswordResetEmail({required String email}) async {
    state = const AsyncValue<void>.loading();
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      state = const AsyncValue<void>.data(null);
      return true;
    } on FirebaseAuthException catch (e, st) {
      debugPrint('Auth reset password error: ${e.code} - ${e.message}');
      state = AsyncValue<void>.error(e, st);
      return false;
    } catch (e, st) {
      debugPrint('Auth reset password error: $e');
      state = AsyncValue<void>.error(e, st);
      return false;
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    state = const AsyncValue<void>.loading();
    try {
      await _auth.signOut();
      state = const AsyncValue<void>.data(null);
    } catch (e, st) {
      debugPrint('Auth sign out error: $e');
      state = AsyncValue<void>.error(e, st);
    }
  }

  /// The Firebase error code, or '' for anything else.
  static String errorCode(Object? error) =>
      error is FirebaseAuthException ? error.code : '';

  /// Helper method to resolve [FirebaseAuthException] to localized strings.
  static String parseAuthError(Object? error, AppLocalizations l10n) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return l10n.authErrorUserNotFound;
        case 'wrong-password':
        case 'invalid-credential':
          return l10n.authErrorWrongPassword;
        case 'email-already-in-use':
          return l10n.authErrorEmailInUse;
        case 'weak-password':
          return l10n.authErrorWeakPassword;
        case 'invalid-email':
          return l10n.authErrorInvalidEmail;
        case 'too-many-requests':
          return l10n.authErrorTooMany;
        case 'network-request-failed':
          return l10n.authErrorNetwork;
        case 'user-disabled':
          return l10n.authErrorDisabled;
        default:
          return l10n.authErrorDefault;
      }
    }
    return l10n.authErrorDefault;
  }
}

/// Provider for [AuthController].
final NotifierProvider<AuthController, AsyncValue<void>>
authControllerProvider = NotifierProvider<AuthController, AsyncValue<void>>(
  AuthController.new,
);
