import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';

/// Provides the [FirebaseAuth] instance.
final Provider<FirebaseAuth> firebaseAuthProvider =
    Provider<FirebaseAuth>((Ref ref) => FirebaseAuth.instance);

/// Listens to auth state changes.
final StreamProvider<User?> authStateProvider = StreamProvider<User?>((Ref ref) {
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

  /// Registers a new user with full name, email, and password.
  Future<bool> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = const AsyncValue<void>.loading();
    try {
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user != null) {
        await credential.user!.updateDisplayName(fullName.trim());
        await credential.user!.reload();
      }
      state = const AsyncValue<void>.data(null);
      return true;
    } on FirebaseAuthException catch (e, st) {
      debugPrint('Auth register error: ${e.code} - ${e.message}');
      state = AsyncValue<void>.error(e, st);
      return false;
    } catch (e, st) {
      debugPrint('Auth register error: $e');
      state = AsyncValue<void>.error(e, st);
      return false;
    }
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
        default:
          return error.message ?? l10n.authErrorDefault;
      }
    }
    return l10n.authErrorDefault;
  }
}

/// Provider for [AuthController].
final NotifierProvider<AuthController, AsyncValue<void>>
    authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);
