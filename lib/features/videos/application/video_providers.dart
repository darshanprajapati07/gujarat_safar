import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/video_item.dart';
import '../data/empty_video_repository.dart';
import '../domain/video_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_video_repository.dart';

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyVideoRepository();
  }
  return FirestoreVideoRepository(ref.watch(firestoreProvider));
});

final videoItemProvider = FutureProvider.autoDispose.family<VideoItem?, String>(
      (ref, id) => ref.watch(videoRepositoryProvider).load(id),
);