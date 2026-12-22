import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/share_content.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

const MethodChannel _shareChannel = MethodChannel(
  'dev.fluttercommunity.plus/share',
);

/// Test data only; not real cultural content.
const CultureItem _item = CultureItem(
  id: 'test-share',
  title: LocalizedText(gu: 'ટેસ્ટ શીર્ષક', en: 'TEST TITLE'),
  location: LocalizedText(gu: 'ટેસ્ટ સ્થળ', en: 'TEST PLACE'),
  about: LocalizedText(gu: 'ટેસ્ટ પરિચય', en: 'TEST ABOUT'),
);

Future<void> _pump(WidgetTester tester, Widget home, Locale locale) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('share text has title, both names, place and invitation', (
    tester,
  ) async {
    late String text;
    await _pump(
      tester,
      Builder(
        builder: (BuildContext context) {
          text = buildShareText(
            context,
            title: _item.title,
            subtitle: _item.location,
            excerpt: _item.about,
          );
          return const SizedBox();
        },
      ),
      const Locale('en'),
    );

    expect(text, startsWith('TEST TITLE / ટેસ્ટ શીર્ષક'));
    expect(text, contains('TEST PLACE'));
    expect(text, contains('TEST ABOUT'));
    expect(text, endsWith('on Gujarat Safar.'));
  });

  testWidgets('long excerpts are shortened', (tester) async {
    late String text;
    final String long = List<String>.filled(100, 'word').join(' ');
    await _pump(
      tester,
      Builder(
        builder: (BuildContext context) {
          text = buildShareText(
            context,
            title: const LocalizedText(gu: 'T'),
            excerpt: LocalizedText(gu: long),
          );
          return const SizedBox();
        },
      ),
      const Locale('gu'),
    );

    expect(text, contains('…'));
    expect(text.length, lessThan(long.length));
  });

  testWidgets('tapping Share on a detail page opens the share sheet', (
    tester,
  ) async {
    final List<MethodCall> calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _shareChannel,
      (MethodCall call) async {
        calls.add(call);
        return 'dev.fluttercommunity.plus/share/success';
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _shareChannel,
        null,
      ),
    );

    await _pump(
      tester,
      const CultureDetailView(item: _item),
      const Locale('gu'),
    );
    await tester.tap(find.byTooltip('શેર કરો'));
    await tester.pumpAndSettle();

    expect(calls, hasLength(1));
    final Map<Object?, Object?> args =
        calls.single.arguments as Map<Object?, Object?>;
    expect(args['text'] as String, contains('ટેસ્ટ શીર્ષક'));
  });

  testWidgets('a failing share sheet shows a message instead of crashing', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _shareChannel,
      (MethodCall call) async {
        throw PlatformException(code: 'error');
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _shareChannel,
        null,
      ),
    );

    await _pump(
      tester,
      const Scaffold(body: CultureDetailView(item: _item)),
      const Locale('gu'),
    );
    await tester.tap(find.byTooltip('શેર કરો'));
    await tester.pumpAndSettle();

    expect(find.text('શેર કરી શકાયું નહીં'), findsOneWidget);
  });
}
