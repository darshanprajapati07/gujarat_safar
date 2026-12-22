import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/artisan_item.dart';
import '../data/empty_artisan_repository.dart';
import '../domain/artisan_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_artisan_repository.dart';
import '../../shop/data/sample_shop.dart';

final artisanRepositoryProvider = Provider<ArtisanRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyArtisanRepository();
  }
  return FirestoreArtisanRepository(ref.watch(firestoreProvider));
});

/// Every published artisan, by name. Kept for ten
/// minutes so moving between the directory and profiles doesn't reload.
final artisanDirectoryProvider = FutureProvider.autoDispose<List<ArtisanItem>>((
  ref,
) async {
  final link = ref.keepAlive();
  final Timer timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);
  final List<ArtisanItem> all = await ref
      .watch(artisanRepositoryProvider)
      .loadAll();
  // A copy: the repository may return a fixed (unmodifiable) list.
  return List<ArtisanItem>.of(all)
    ..sort((ArtisanItem a, ArtisanItem b) => a.name.gu.compareTo(b.name.gu));
});

final artisanItemProvider = FutureProvider.autoDispose
    .family<ArtisanItem?, String>(
      (ref, id) async => id == sampleMakerId
          ? (ref.watch(sampleModeProvider) ? sampleMaker : null)
          : ref.watch(artisanRepositoryProvider).load(id),
    );
