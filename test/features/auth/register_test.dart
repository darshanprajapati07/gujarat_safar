import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/auth/presentation/register_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only.
Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const RegisterScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sign-up: three steps, each checked before the next', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('પગલું 1 / 3'), findsNothing); // read by screen readers
    expect(find.text('ખાતું'), findsWidgets);

    // Nothing filled in: stays on step 1 with messages.
    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();
    expect(find.text('કૃપા કરીને તમારું નામ લખો'), findsOneWidget);
    expect(find.text('કૃપા કરીને ઈમેઇલ લખો'), findsOneWidget);

    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test User');
    await tester.enterText(fields.at(1), 'test@example.invalid');
    await tester.enterText(fields.at(2), 'short');
    await tester.enterText(fields.at(3), 'short');
    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();
    expect(
      find.text('ઓછામાં ઓછા 8 અક્ષર રાખો, જેમાં અક્ષર અને અંક બંને હોય'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(2), 'testpass123');
    await tester.enterText(fields.at(3), 'testpass124');
    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();
    expect(find.text('પાસવર્ડ સરખા નથી'), findsOneWidget);

    await tester.enterText(fields.at(3), 'testpass123');
    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();

    // Step 2: about you. A bad phone number stops it.
    expect(find.text('તમે ક્યાંથી છો?'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'મોબાઇલ નંબર (વૈકલ્પિક)'),
      '12',
    );
    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();
    expect(find.text('સાચો મોબાઇલ નંબર લખો (7 થી 15 અંક)'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'મોબાઇલ નંબર (વૈકલ્પિક)'),
      '',
    );
    // Choosing "Abroad" asks for a country instead of a district.
    await tester.tap(find.text('વિદેશ'));
    await tester.pumpAndSettle();
    expect(find.text('દેશ'), findsOneWidget);
    await tester.tap(find.text('આગળ'));
    await tester.pumpAndSettle();

    // Step 3: interests, language and consent.
    expect(find.text('રસના વિષયો'), findsWidgets);
    await tester.tap(find.widgetWithText(ElevatedButton, 'ખાતું બનાવો'));
    await tester.pumpAndSettle();
    expect(find.text('આગળ વધવા માટે આ સ્વીકારવું જરૂરી છે'), findsOneWidget);

    // Back keeps what was typed.
    await tester.tap(find.text('પાછળ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('પાછળ'));
    await tester.pumpAndSettle();
    expect(find.text('Test User'), findsOneWidget);
  });
}
