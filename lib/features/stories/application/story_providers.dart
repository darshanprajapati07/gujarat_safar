import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/story_item.dart';
import '../data/empty_story_repository.dart';
import '../domain/story_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_story_repository.dart';

final storyRepositoryProvider = Provider<StoryRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyStoryRepository();
  }
  return FirestoreStoryRepository(ref.watch(firestoreProvider));
});
final storyItemProvider = FutureProvider.autoDispose.family<StoryItem?, String>(
      (ref, id) => ref.watch(storyRepositoryProvider).load(id),
);