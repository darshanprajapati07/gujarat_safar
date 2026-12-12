import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/artisan_item.dart';
import '../data/empty_artisan_repository.dart';
import '../domain/artisan_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_artisan_repository.dart';

final artisanRepositoryProvider = Provider<ArtisanRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyArtisanRepository();
  }
  return FirestoreArtisanRepository(ref.watch(firestoreProvider));
});

final artisanItemProvider =
FutureProvider.autoDispose.family<ArtisanItem?, String>(
      (ref, id) => ref.watch(artisanRepositoryProvider).load(id),
);