import 'package:flutter/material.dart';

import '../core/widgets/gs_textile_background.dart';
import '../features/products/presentation/product_detail_view.dart';
import 'test_artisan_item.dart';
import 'test_product_item.dart';

class ProductDetailPreview extends StatelessWidget {
  const ProductDetailPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const GSTextileBackground(
      child: ProductDetailView(
        item: testProductItem,
        contactArtisan: testArtisanItem,
        previewCommerce: true,
      ),
    );
  }
}
