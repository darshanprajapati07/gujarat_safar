import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/product_item.dart';
import '../data/empty_product_repository.dart';
import '../domain/product_repository.dart';
import '../../../services/firebase/firebase_providers.dart';
import '../data/firestore_product_repository.dart';
import '../../shop/data/sample_shop.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const EmptyProductRepository();
  }
  return FirestoreProductRepository(ref.watch(firestoreProvider));
});

final productItemProvider = FutureProvider.autoDispose
    .family<ProductItem?, String>(
      (ref, id) async => isSampleId(id)
          ? (ref.watch(sampleModeProvider) ? sampleItem(id) : null)
          : ref.watch(productRepositoryProvider).load(id),
    );
