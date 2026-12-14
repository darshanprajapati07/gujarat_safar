import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/culture_item.dart';
import '../data/empty_culture_repository.dart';
import '../domain/culture_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_culture_repository.dart';

final cultureRepositoryProvider = Provider<CultureRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyCultureRepository();
  }
  return FirestoreCultureRepository(ref.watch(firestoreProvider));
});

final cultureItemProvider = FutureProvider.autoDispose
    .family<CultureItem?, String>(
      (ref, id) => ref.watch(cultureRepositoryProvider).load(id),
    );
