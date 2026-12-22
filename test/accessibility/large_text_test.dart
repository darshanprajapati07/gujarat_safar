import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/features/artisans/presentation/artisans_screen.dart';
import 'package:gujarat_safar/features/events/presentation/events_screen.dart';
import 'package:gujarat_safar/features/explore/presentation/explore_screen.dart';
import 'package:gujarat_safar/features/trips/presentation/trips_screen.dart';
import 'package:gujarat_safar/features/suggestions/presentation/my_suggestions_screen.dart';
import 'package:gujarat_safar/features/suggestions/presentation/suggest_screen.dart';
import 'package:gujarat_safar/features/passport/presentation/passport_screen.dart';
import 'package:gujarat_safar/features/offline/presentation/offline_packs_screen.dart';
import 'package:gujarat_safar/features/explore/presentation/search_screen.dart';
import 'package:gujarat_safar/features/home/presentation/home_screen.dart';
import 'package:gujarat_safar/features/journey/presentation/journey_screen.dart';
import 'package:gujarat_safar/features/profile/presentation/privacy_screen.dart';
import 'package:gujarat_safar/features/profile/presentation/profile_screen.dart';
import 'package:gujarat_safar/features/profile/presentation/settings_screen.dart';
import 'package:gujarat_safar/features/regions/presentation/region_screen.dart';
import 'package:gujarat_safar/features/saved/presentation/saved_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/cart_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/checkout_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/orders_screen.dart';
import 'package:gujarat_safar/features/shop/presentation/shop_screen.dart';
import 'package:gujarat_safar/models/region.dart';

import '../support/test_app.dart';

void main() {
  final Map<String, Widget> screens = <String, Widget>{
    'Home': const HomeScreen(),
    'Explore': const ExploreScreen(),
    'Search': const SearchScreen(),
    'Festival calendar': const EventsScreen(),
    'My trips': const TripsScreen(),
    'Passport': const PassportScreen(),
    'Send a suggestion': const SuggestScreen(),
    'My suggestions': const MySuggestionsScreen(),
    'Meet the artisans': const ArtisansScreen(),
    'Journey': const JourneyScreen(),
    'Saved': const SavedScreen(),
    'Shop': const ShopScreen(),
    'Cart': const CartScreen(),
    'Checkout': const CheckoutScreen(sellerId: 'maker-one'),
    'My orders': const OrdersScreen(),
    'Profile': const ProfileScreen(),
    'Settings': const SettingsScreen(),
    'Offline regions': const OfflinePacksScreen(),
    'Privacy': const PrivacyScreen(),
    // The longest region name, which is the likeliest to overflow.
    'Region (East Gujarat)': const RegionScreen(region: Region.eastGujarat),
  };

  for (final MapEntry<String, Widget> e in screens.entries) {
    testWidgets('${e.key}: no overflow at 2x text on a 320x568 screen',
            (WidgetTester tester) async {
          await pumpScreen(
            tester,
            e.value,
            size: const Size(320, 568),
            textScale: 2.0,
          );
          // Layout overflows are reported as exceptions.
          expect(tester.takeException(), isNull);
        });
  }
}