import 'package:gujarat_safar/features/profile/presentation/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/app.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A bottom-navigation label, found only inside the navigation bar.
Finder tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// Starts the real app (no Firebase) and waits past the splash.
Future<ProviderContainer> pumpRealApp(
  WidgetTester tester, {
  Map<String, Object> stored = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(stored);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const GujaratSafarApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(
    tester.element(find.byType(GujaratSafarApp)),
  );
}

/// A first-time user's tour of the whole app. Used by a normal widget test
/// and by the on-device integration test.
Future<void> walkTheApp(WidgetTester tester) async {
  await pumpRealApp(tester);

  // Onboarding: skip.
  expect(find.text('છોડો'), findsOneWidget);
  await tester.tap(find.text('છોડો'));
  await tester.pumpAndSettle();

  // Home.
  expect(find.text('ગુજરાતને ફરીથી શોધો'), findsOneWidget);

  // Explore, then a category and back.
  await tester.tap(tab('શોધો'));
  await tester.pumpAndSettle();
  expect(find.text('શ્રેણીઓ'), findsOneWidget);
  await tester.ensureVisible(find.text('હસ્તકલા'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('હસ્તકલા'));
  await tester.pumpAndSettle();
  expect(find.text('હસ્તકલાની માહિતી ઉમેરાઈ રહી છે'), findsOneWidget);
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
  expect(find.text('શ્રેણીઓ'), findsOneWidget);

  // Yatra, Saved, Profile.
  await tester.tap(tab('યાત્રા'));
  await tester.pumpAndSettle();
  expect(find.text('તમારી પહેલી યાત્રા ગોઠવો'), findsOneWidget);

  await tester.tap(tab('સાચવેલું'));
  await tester.pumpAndSettle();
  expect(find.text('હજી કંઈ સાચવ્યું નથી'), findsOneWidget);

  await tester.tap(tab('પ્રોફાઇલ'));
  await tester.pumpAndSettle();
  expect(find.text('મારી પ્રોફાઇલ'), findsOneWidget);

  // Settings: switch language.
  // Further down the Profile list since "Offline regions" was added.
  await tester.scrollUntilVisible(
    find.text('સેટિંગ્સ'),
    300,
    scrollable: find
        .descendant(
          of: find.byKey(ProfileScreen.listKey),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('સેટિંગ્સ'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('English'));
  await tester.pumpAndSettle();
  expect(find.text('Language'), findsOneWidget);
}
