import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/features/explore/presentation/explore_screen.dart';
import 'package:gujarat_safar/features/home/presentation/home_screen.dart';
import 'package:gujarat_safar/features/journey/presentation/journey_screen.dart';
import 'package:gujarat_safar/features/profile/presentation/profile_screen.dart';
import 'package:gujarat_safar/features/profile/presentation/settings_screen.dart';
import 'package:gujarat_safar/features/saved/presentation/saved_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/cart_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/checkout_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/orders_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/shop_screen.dart';

import '../support/test_app.dart';

void main() {
  final Map<String, Widget> screens = <String, Widget>{
    'Home': const HomeScreen(),
    'Explore': const ExploreScreen(),
    'Journey': const JourneyScreen(),
    'Saved': const SavedScreen(),
    'Shop': const ShopScreen(),
    'Cart': const CartScreen(),
    'Checkout': const CheckoutScreen(sellerId: 'maker-one'),
    'My orders': const OrdersScreen(),
    'Profile': const ProfileScreen(),
    'Settings': const SettingsScreen(),
  };

  for (final MapEntry<String, Widget> e in screens.entries) {
    testWidgets('${e.key}: tap targets are 48 px and labelled',
            (WidgetTester tester) async {
          final SemanticsHandle handle = tester.ensureSemantics();
          await pumpScreen(tester, e.value);

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });
  }
}