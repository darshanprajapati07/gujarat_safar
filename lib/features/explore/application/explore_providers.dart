import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../models/culture_category.dart';
import '../../../models/featured_item.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/empty_category_repository.dart';
import '../data/empty_explore_repository.dart';
import '../data/firestore_category_repository.dart';
import '../data/firestore_explore_repository.dart';
import '../domain/category_repository.dart';
import '../domain/explore_repository.dart';

final exploreRepositoryProvider = Provider<ExploreRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyExploreRepository();
  }
  return FirestoreExploreRepository(ref.watch(firestoreProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyCategoryRepository();
  }
  return FirestoreCategoryRepository(ref.watch(firestoreProvider));
});

final searchResultsProvider =
FutureProvider.autoDispose.family<List<FeaturedItem>, String>(
      (ref, query) => ref.watch(exploreRepositoryProvider).search(query),
);

