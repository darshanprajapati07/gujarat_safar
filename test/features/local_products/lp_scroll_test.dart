// Uses the real drafts, so every card the page builds is laid out.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/food/application/food_providers.dart';
import 'package:gujarat_safar/features/food/domain/food.dart';
import 'package:gujarat_safar/features/local_products/application/local_products_providers.dart';
import 'package:gujarat_safar/features/local_products/domain/local_products.dart';
import 'package:gujarat_safar/features/local_products/presentation/local_products_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo implements LocalProductsRepository {
  const _Repo(this.all);
  final List<LpEntry> all;
  @override
  Future<List<LpEntry>> loadAll() async => all;
}

class _Foods implements FoodsRepository {
  const _Foods(this.all);
  final List<Food> all;
  @override
  Future<List<Food>> loadAll() async => all;
}

List<CultureItem> _items(String path) {
  final Map<String, Object?> json =
      jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
  return <CultureItem>[
    for (final Object? o in json['culture']! as List<Object?>)
      if (ContentMappers.culture(
            (o! as Map<String, Object?>)['id']! as String,
            <String, Object?>{
              ...(o as Map<String, Object?>),
              'status': 'verified',
            },
          )
          case final CultureItem c)
        c,
  ];
}

void main() {
  testWidgets(
    'Local products scrolls to the end with the real drafts, no layout errors',
    (tester) async {
      final Map<String, Object?> json = jsonDecode(
        File('tools/admin/drafts/local-products.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final List<LpEntry> all = <LpEntry>[
        for (final Object? o in json['culture']! as List<Object?>)
          if (ContentMappers.culture(
                (o! as Map<String, Object?>)['id']! as String,
                <String, Object?>{
                  ...(o as Map<String, Object?>),
                  'status': 'verified',
                },
              )
              case final CultureItem c)
            LpEntry(item: c, featured: o['featured'] == true),
      ];
      expect(all.length, 42);
      expect(all.first.item.status, VerificationStatus.verified);
      SharedPreferences.setMockInitialValues(<String, Object>{});
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.6;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              await SharedPreferences.getInstance(),
            ),
            localProductsRepositoryProvider.overrideWithValue(_Repo(all)),
            foodsRepositoryProvider.overrideWithValue(
              _Foods(<Food>[
                for (final CultureItem c in _items(
                  'tools/admin/drafts/foods.json',
                ))
                  Food(item: c),
              ]),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: GoRouter(
              routes: <RouteBase>[
                GoRoute(
                  path: '/',
                  builder: (_, _) => const LocalProductsScreen(),
                ),
              ],
            ),
          ),
        ),
      );
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      final Finder sc = find.byType(Scrollable).first;
      double last = -1;
      for (int i = 0; i < 40; i++) {
        await tester.drag(sc, const Offset(0, -500), warnIfMissed: false);
        for (int f = 0; f < 6; f++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        // A layout error here once froze the whole app on the phone.
        expect(tester.takeException(), isNull, reason: 'scroll step $i');
        final double px = tester.state<ScrollableState>(sc).position.pixels;
        if (px == last) break;
        last = px;
      }
      final ScrollPosition pos = tester.state<ScrollableState>(sc).position;
      expect(pos.pixels, pos.maxScrollExtent);
      // The last card, Suggest a product, is on screen.
      expect(
        find.byIcon(Icons.add_comment_outlined).hitTestable(),
        findsOneWidget,
      );
    },
  );
}
