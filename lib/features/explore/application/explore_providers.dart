import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';

import '../../../services/firebase/firebase_providers.dart';
import '../data/empty_category_repository.dart';
import '../data/empty_explore_repository.dart';
import '../data/firestore_category_repository.dart';
import '../data/firestore_explore_repository.dart';
import '../domain/category_repository.dart';
import '../domain/explore_repository.dart';
import '../domain/search_index.dart';

final exploreRepositoryProvider = Provider<ExploreRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyExploreRepository();
  }
  return FirestoreExploreRepository(
    ref.watch(firestoreProvider),
    ref.watch(sharedPreferencesProvider),
  );
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyCategoryRepository();
  }
  return FirestoreCategoryRepository(ref.watch(firestoreProvider));
});

/// Everything searchable, loaded when Search opens and kept for 10 minutes
/// so reopening Search is instant.
final searchIndexProvider = FutureProvider.autoDispose<SearchIndex>((ref) {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  return ref.watch(exploreRepositoryProvider).loadSearchIndex();
});

/// Recent searches, newest first. Kept on this phone only.
final recentSearchesProvider =
    NotifierProvider<RecentSearchesController, List<String>>(
      RecentSearchesController.new,
    );

class RecentSearchesController extends Notifier<List<String>> {
  static const String storageKey = 'recent_searches_v1';
  static const int max = 8;

  @override
  List<String> build() =>
      ref.watch(sharedPreferencesProvider).getStringList(storageKey) ??
      const <String>[];

  Future<void> add(String query) async {
    final String q = query.trim();
    if (q.length < 2) return;
    final List<String> next = <String>[
      q,
      ...state.where((String s) => s.toLowerCase() != q.toLowerCase()),
    ];
    if (next.length > max) next.removeRange(max, next.length);
    state = next;
    await ref.read(sharedPreferencesProvider).setStringList(storageKey, next);
  }

  Future<void> clear() async {
    state = const <String>[];
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }
}
