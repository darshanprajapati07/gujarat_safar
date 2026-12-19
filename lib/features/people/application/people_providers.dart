import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_people_repository.dart';
import '../domain/people.dart';

final peopleRepositoryProvider = Provider<PeopleRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyPeopleRepository();
  }
  return FirestorePeopleRepository(ref.watch(firestoreProvider));
});

/// Every published person and book, featured first. Kept for 10 minutes.
final peopleProvider = FutureProvider.autoDispose<List<PsEntry>>((ref) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return sortPeople(await ref.watch(peopleRepositoryProvider).loadAll());
});
