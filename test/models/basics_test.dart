import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/localized_text.dart';

void main() {
  const Locale gu = Locale('gu');
  const Locale en = Locale('en');

  test('LocalizedText falls back to Gujarati', () {
    const LocalizedText both = LocalizedText(gu: 'GU', en: 'EN');
    const LocalizedText onlyGu = LocalizedText(gu: 'GU');
    expect(both.resolve(gu), 'GU');
    expect(both.resolve(en), 'EN');
    expect(onlyGu.resolve(en), 'GU');
  });

  test('LocalizedText.alternate gives the other language, or null', () {
    const LocalizedText both = LocalizedText(gu: 'GU', en: 'EN');
    expect(both.alternate(gu), 'EN');
    expect(both.alternate(en), 'GU');
    expect(const LocalizedText(gu: 'GU').alternate(gu), isNull);
    expect(const LocalizedText(gu: 'X', en: 'X').alternate(en), isNull);
  });

  test('cards open the right page, or nothing', () {
    FeaturedItem item(FeaturedKind? k) => FeaturedItem(
      id: 'a b',
      title: const LocalizedText(gu: 'TEST'),
      kind: k,
    );
    expect(
      AppRoutes.featuredItem(item(FeaturedKind.culture)),
      '/culture/a%20b',
    );
    expect(
      AppRoutes.featuredItem(item(FeaturedKind.artisan)),
      '/artisan/a%20b',
    );
    expect(
      AppRoutes.featuredItem(item(FeaturedKind.product)),
      '/product/a%20b',
    );
    expect(AppRoutes.featuredItem(item(FeaturedKind.story)), '/story/a%20b');
    expect(AppRoutes.featuredItem(item(FeaturedKind.video)), '/video/a%20b');
    expect(AppRoutes.featuredItem(item(FeaturedKind.place)), isNull);
    expect(AppRoutes.featuredItem(item(null)), isNull);
  });
}
