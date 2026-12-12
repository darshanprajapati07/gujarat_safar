import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/app.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/widgets/gs_bottom_navigation.dart';
import 'package:gujarat_safar/features/onboarding/onboarding_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(WidgetTester tester, Map<String, Object> stored) async {
  SharedPreferences.setMockInitialValues(stored);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const GujaratSafarApp(),
    ),
  );
  await tester.pump();
  // Past the warm-up cap and the splash minimum.
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch: onboarding, then Home', (tester) async {
    await _pumpApp(tester, <String, Object>{});

    expect(find.text('છોડો'), findsOneWidget);

    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();

    expect(find.text('છોડો'), findsOneWidget);
    await tester.tap(find.text('શરૂ કરો'));
    await tester.pumpAndSettle();

    expect(find.byType(GSBottomNavigation), findsOneWidget);
  });

  testWidgets('skip completes onboarding and remembers it', (tester) async {
    await _pumpApp(tester, <String, Object>{});

    await tester.tap(find.text('છોડો'));
    await tester.pumpAndSettle();

    expect(find.byType(GSBottomNavigation), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(OnboardingConstants.completeKey), isTrue);
  });

  testWidgets('returning user goes straight to Home and can switch tabs',
          (tester) async {
        await _pumpApp(
          tester,
          <String, Object>{OnboardingConstants.completeKey: true},
        );

        expect(find.byType(GSBottomNavigation), findsOneWidget);
        expect(find.text('આગળ'), findsNothing);

        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('સાચવેલું'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('હજી કંઈ સાચવ્યું નથી'), findsOneWidget);
      });
}