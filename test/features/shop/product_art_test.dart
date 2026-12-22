import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/widgets/motifs/craft_bands.dart';
import 'package:gujarat_safar/features/local_products/application/local_products_providers.dart';
import 'package:gujarat_safar/features/local_products/domain/local_products.dart';
import 'package:gujarat_safar/features/local_products/presentation/lp_art.dart';
import 'package:gujarat_safar/features/shop/presentation/product_art.dart';
import 'package:gujarat_safar/models/local_product_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_item.dart';

// Test data only; not real items.

void main() {
  test('each motif gets a textile band that suits it', () {
    expect(bandFor(LpMotif.ikat), CraftPattern.patola);
    expect(bandFor(LpMotif.bandhani), CraftPattern.bandhani);
    expect(bandFor(LpMotif.ajrakh), CraftPattern.ajrakh);
    expect(bandFor(LpMotif.lacquer), CraftPattern.sankheda);
    expect(bandFor(LpMotif.bell), CraftPattern.kairi);
  });

  testWidgets('an item with no photo and no craft page still gets artwork', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localProductsProvider.overrideWith((ref) async => const <LpEntry>[]),
        ],
        child: const MaterialApp(
          home: SizedBox.square(
            dimension: 200,
            child: ProductArt(
              product: ProductItem(
                id: 'x',
                name: LocalizedText(gu: 'TEST', en: 'TEST patola dupatta'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(GSLpMotif), findsOneWidget);
    expect(find.byType(GSCraftBand), findsNWidgets(2));
  });
}
