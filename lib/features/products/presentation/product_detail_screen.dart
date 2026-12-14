import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gs_detail_loader.dart';
import '../../../models/artisan_item.dart';
import '../../../models/product_item.dart';
import '../../../models/saved_item.dart';
import '../../artisans/application/artisan_providers.dart';
import '../../saved/presentation/saved_backfill.dart';
import '../application/product_providers.dart';
import 'product_detail_view.dart';

/// Loads one product, applies the publishing rule, then loads the maker's
/// record for the consent-gated contact card.
class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GSDetailLoader<ProductItem>(
      value: ref.watch(productItemProvider(id)),
      statusOf: (ProductItem p) => p.status,
      onRetry: () => ref.invalidate(productItemProvider(id)),
      builder: (ProductItem p) => _ProductPage(product: p),
    );
  }
}

class _ProductPage extends ConsumerWidget {
  const _ProductPage({required this.product});

  final ProductItem product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // While the maker loads, or if it fails, the page has no contact section.
    final String? makerId = product.artisan?.id;
    final ArtisanItem? maker = makerId == null
        ? null
        : ref.watch(artisanItemProvider(makerId)).asData?.value;

    return SavedBackfill(
      kind: SavedKind.product,
      id: product.id,
      title: product.name,
      child: ProductDetailView(item: product, contactArtisan: maker),
    );
  }
}
