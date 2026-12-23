import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/profile/application/locale_controller.dart';
import 'package:gujarat_safar/features/profile/application/profile_name_controller.dart';
import 'package:gujarat_safar/features/profile/presentation/profile_screen.dart';
import 'package:gujarat_safar/features/profile/presentation/settings_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only. Names here are placeholders, not real people.
Future<(ProviderContainer, SharedPreferences)> _container([
  Map<String, Object> initial = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final ProviderContainer c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return (c, prefs);
}

class _TestApp extends ConsumerWidget {
  const _TestApp({required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      theme: AppTheme.light,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: home),
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, [
  Map<String, Object> initial = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: _TestApp(home: home),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ProfileNameController', () {
    test('trims, persists and clears', () async {
      final (ProviderContainer c, SharedPreferences prefs) = await _container();
      final ProfileNameController n = c.read(profileNameProvider.notifier);

      await n.setName('  TEST NAME ');
      expect(c.read(profileNameProvider), 'TEST NAME');
      expect(prefs.getString(ProfileNameController.storageKey), 'TEST NAME');

      await n.setName('   ');
      expect(c.read(profileNameProvider), isNull);
      expect(prefs.getString(ProfileNameController.storageKey), isNull);
    });

    test('a blank stored value reads as no name', () async {
      final (ProviderContainer c, _) = await _container(<String, Object>{
        ProfileNameController.storageKey: '   ',
      });
      expect(c.read(profileNameProvider), isNull);
    });
  });

  group('LocaleController', () {
    test('defaults to Gujarati, stores English, ignores junk', () async {
      final (ProviderContainer c, SharedPreferences prefs) = await _container();
      expect(c.read(localeProvider), const Locale('gu'));

      await c.read(localeProvider.notifier).set(const Locale('en'));
      expect(c.read(localeProvider), const Locale('en'));
      expect(prefs.getString(LocaleController.storageKey), 'en');

      final (ProviderContainer junk, _) = await _container(<String, Object>{
        LocaleController.storageKey: 'fr',
      });
      expect(junk.read(localeProvider), const Locale('gu'));
    });
  });

  testWidgets('profile: join card, counts and disabled rows', (tester) async {
    await _pump(tester, const ProfileScreen(), <String, Object>{
      'saved_culture_ids': <String>['a'],
    });

    // Signed out: what an account gives, with sign-up and log-in.
    expect(find.text('ગુજરાત સફરમાં જોડાઓ'), findsOneWidget);
    expect(find.text('ખાતું બનાવો'), findsOneWidget);
    expect(find.text('સાઇન ઇન કરો'), findsOneWidget);
    // Account-only rows are hidden.
    expect(find.text('સાઇન આઉટ'), findsNothing);

    final Finder list = find
        .descendant(
          of: find.byKey(ProfileScreen.listKey),
          matching: find.byType(Scrollable),
        )
        .first;
    Future<void> see(String text) =>
        tester.scrollUntilVisible(find.text(text), 200, scrollable: list);

    await see('હજી કોઈ યાત્રા નથી · હજી કોઈ મુલાકાત નથી');
    await see('1 વસ્તુ સાચવી');
    // Contact is disabled and says so.
    await see('સંપર્ક માહિતી ટૂંક સમયમાં ઉમેરાશે');
    expect(find.text('સાઇન આઉટ'), findsNothing);
  });

  testWidgets('profile: editing the name shows and stores it', (tester) async {
    await _pump(tester, const ProfileScreen());

    await tester.tap(find.byTooltip('નામ બદલો'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'TEST NAME');
    await tester.tap(find.text('સાચવો'));
    await tester.pumpAndSettle();

    expect(find.text('TEST NAME'), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ProfileNameController.storageKey), 'TEST NAME');
  });

  testWidgets('profile: cancelling leaves the name unchanged', (tester) async {
    await _pump(tester, const ProfileScreen(), <String, Object>{
      ProfileNameController.storageKey: 'TEST NAME',
    });

    await tester.tap(find.byTooltip('નામ બદલો'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'OTHER');
    await tester.tap(
      find.text(
        MaterialLocalizations.of(tester.element(find.byType(TextField)))
            .cancelButtonLabel,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TEST NAME'), findsOneWidget);
    expect(find.text('OTHER'), findsNothing);
  });

  testWidgets('settings: switching language applies immediately', (
    tester,
  ) async {
    await _pump(tester, const SettingsScreen());
    expect(find.text('ભાષા'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LocaleController.storageKey), 'en');
  });
}
