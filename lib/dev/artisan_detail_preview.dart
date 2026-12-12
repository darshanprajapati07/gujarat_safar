import 'package:flutter/material.dart';

import '../core/widgets/gs_textile_background.dart';
import '../features/artisans/presentation/artisan_detail_view.dart';
import 'test_artisan_item.dart';

class ArtisanDetailPreview extends StatelessWidget {
  const ArtisanDetailPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const GSTextileBackground(
      child: ArtisanDetailView(
        item: testArtisanItem,
        previewContact: true,
      ),
    );
  }
}
