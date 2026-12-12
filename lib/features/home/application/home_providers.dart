import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/empty_home_repository.dart';
import '../domain/home_content.dart';
import '../domain/home_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyHomeRepository();
  }
  return FirestoreHomeRepository(ref.watch(firestoreProvider));
});

final homeContentProvider = FutureProvider.autoDispose<HomeContent>(
      (ref) => ref.watch(homeRepositoryProvider).load(),
);