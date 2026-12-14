import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../data/empty_region_repository.dart';
import '../domain/region_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_region_repository.dart';

final regionRepositoryProvider = Provider<RegionRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyRegionRepository();
  }
  return FirestoreRegionRepository(ref.watch(firestoreProvider));
});
final regionInfoProvider = FutureProvider.autoDispose
    .family<RegionInfo, Region>(
      (ref, region) => ref.watch(regionRepositoryProvider).load(region),
    );
