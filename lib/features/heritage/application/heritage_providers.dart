import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_heritage_repository.dart';
import '../domain/heritage.dart';

final heritageRepositoryProvider = Provider<HeritageRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyHeritageRepository();
  }
  return FirestoreHeritageRepository(ref.watch(firestoreProvider));
});

/// Every published heritage site, oldest first. Kept for 10 minutes.
final heritageProvider = FutureProvider.autoDispose<List<HerEntry>>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortByAge(await ref.watch(heritageRepositoryProvider).loadAll());
});
