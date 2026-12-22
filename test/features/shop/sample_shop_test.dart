import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/shop/data/sample_shop.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every sample says so, has a price, and points at a real craft', () {
    final Map<String, Object?> json = jsonDecode(
      File('tools/admin/drafts/local-products.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final Set<String> crafts = <String>{
      for (final Object? c in json['culture']! as List<Object?>)
        (c! as Map<String, Object?>)['id']! as String,
    };
    expect(sampleItems, hasLength(12));
    for (final ProductItem p in sampleItems) {
      expect(isSampleId(p.id), isTrue);
      expect(p.name.en, startsWith('Sample · '));
      expect(p.name.gu, startsWith('નમૂનો · '));
      expect(p.artisan!.id, sampleMakerId);
      expect(p.priceInr, isNotNull);
      expect(crafts, contains(p.craft!.id), reason: p.id);
    }
    expect(sampleItems.where((ProductItem p) => !p.canBuy), isNotEmpty);
  });

  test(
    'sample mode stays off in a normal build, even if saved as on',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SampleMode.storageKey: true,
      });
      final ProviderContainer c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
      );
      addTearDown(c.dispose);
      expect(c.read(sampleModeProvider), sampleBuild);
      await c.read(sampleModeProvider.notifier).set(true);
      expect(c.read(sampleModeProvider), sampleBuild);
    },
  );
}
