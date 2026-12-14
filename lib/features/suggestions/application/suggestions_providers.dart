import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/firebase/firebase_providers.dart';
import '../../auth/application/auth_controller.dart';
import '../data/firestore_suggestions_repository.dart';
import '../domain/suggestion.dart';

/// Null when Firebase isn't running: suggestions can't be sent then.
final suggestionsRepositoryProvider = Provider<SuggestionsRepository?>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) return null;
  return FirestoreSuggestionsRepository(ref.watch(firestoreProvider));
});

/// The signed-in user's suggestions, newest first.
final mySuggestionsProvider = FutureProvider<List<Suggestion>>((ref) async {
  final SuggestionsRepository? repo = ref.watch(suggestionsRepositoryProvider);
  final User? user = ref.watch(currentUserProvider);
  if (repo == null || user == null) return const <Suggestion>[];
  return repo.mine(user.uid);
});
