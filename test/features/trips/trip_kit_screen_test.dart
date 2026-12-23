import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/trips/application/trip_kit_controller.dart';
import 'package:gujarat_safar/features/trips/application/trips_controller.dart';
import 'package:gujarat_safar/features/trips/presentation/trip_kit_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/trip.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only.
Future<ProviderContainer> _pump(WidgetTester tester, int tab) async {
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final Trip t = Trip(
    id: 'k',
    title: 'KIT TRIP',
    days: const <List<TripStop>>[<TripStop>[]],
    updatedAt: DateTime(2026),
  );
  SharedPreferences.setMockInitialValues(<String, Object>{
    TripsController.storageKey: jsonEncode(<Object?>[t.toJson()]),
  });
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: TripKitScreen(tripId: 'k', initialTab: tab),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(TripKitScreen)));
}

void main() {
  testWidgets('packing: the ready-made list is added and ticks stick', (
    tester,
  ) async {
    final ProviderContainer c = await _pump(tester, 0);
    await tester.tap(find.text('Add the ready-made list'));
    await tester.pumpAndSettle();
    expect(find.text('ID card (the original)'), findsOneWidget);
    await tester.tap(find.text('ID card (the original)'));
    await tester.pumpAndSettle();
    expect(c.read(tripKitProvider('k')).packedCount, 1);
  });

  testWidgets('bookings: an ID-like number is refused', (tester) async {
    final ProviderContainer c = await _pump(tester, 2);
    expect(
      find.textContaining('Bookings stay on this phone only'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add a booking'));
    await tester.pumpAndSettle();
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Bus');
    await tester.enterText(fields.at(1), '1234 5678 9012');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        "This looks like an ID, card or bank number. Don't keep it here.",
      ),
      findsOneWidget,
    );
    expect(c.read(tripBookingsProvider)['k'] ?? const <Object>[], isEmpty);
  });
}
