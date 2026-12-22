import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_colors.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/utils/media_url.dart';
import 'package:gujarat_safar/core/constants/textile_constants.dart';
import 'package:gujarat_safar/core/widgets/gs_references.dart';
import 'package:gujarat_safar/core/widgets/textile/textile_painters.dart';
import 'package:gujarat_safar/features/journey/presentation/journey_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/journey_entry.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fixes from the Dec 2026 full review. Test data only; not real content.
Future<void> _pump(
  WidgetTester tester,
  Widget child, [
  Map<String, Object> prefs = const <String, Object>{},
]) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final SharedPreferences p = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(p)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Bandhani corner dots are drawn once into a cached image', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final a = await BandhaniCorner.load(3, 0.12);
      final b = await BandhaniCorner.load(3, 0.12);
      expect(identical(a, b), isTrue);
      expect(a.width, (TextileConstants.bandhaniReach * 3).ceil());
      expect(a.height, a.width);
    });
  });

  group('MediaUrl', () {
    test('videos must be video files or Firebase Storage', () {
      expect(MediaUrl.video('https://example.invalid/a.mp4'), isNotNull);
      expect(
        MediaUrl.video('https://example.invalid/live/index.m3u8'),
        isNotNull,
      );
      expect(
        MediaUrl.video(
          'https://firebasestorage.googleapis.com/v0/b/x/o/videos%2Fa?alt=media',
        ),
        isNotNull,
      );
      expect(
        MediaUrl.video('https://example.invalid/tourist-place/rann/'),
        isNull,
      );
      expect(MediaUrl.video('https://example.invalid/page.html'), isNull);
      expect(MediaUrl.video('http://example.invalid/a.mp4'), isNull);
    });

    test('images reject web pages, documents and folders', () {
      expect(MediaUrl.image('https://example.invalid/a.jpg'), isNotNull);
      expect(MediaUrl.image('https://cdn.example.invalid/img/abc'), isNotNull);
      expect(MediaUrl.image('https://example.invalid/craft.html'), isNull);
      expect(MediaUrl.image('https://example.invalid/booklet.pdf'), isNull);
      expect(MediaUrl.image('https://example.invalid/folder/'), isNull);
    });
  });

  test('a web page in thumbUrl falls back to the first gallery image', () {
    final item = ContentMappers.summary(
      'p',
      <String, Object?>{
        'name': <String, Object?>{'gu': 'ટ'},
        'thumbUrl': 'https://example.invalid/craft/page.html',
        'images': <Object?>[
          <String, Object?>{'url': 'https://example.invalid/photo.jpg'},
        ],
      },
      FeaturedKind.product,
      titleField: 'name',
    );
    expect(item?.imageUrl, 'https://example.invalid/photo.jpg');
  });

  test('a web page in videoUrl is dropped, so no video section shows', () {
    final item = ContentMappers.culture('c', <String, Object?>{
      'title': <String, Object?>{'gu': 'ટ'},
      'videoUrl': 'https://example.invalid/tourist-place/rann/',
    });
    expect(item?.videoUrl, isNull);
  });

  testWidgets('chip labels use maroon text, not a pale default', (
    tester,
  ) async {
    await _pump(tester, const Chip(label: Text('TEST TAG')));
    final RichText text = tester.widget<RichText>(
      find.descendant(of: find.byType(Chip), matching: find.byType(RichText)),
    );
    final Color? color = text.text.style?.color;
    expect(color, isNotNull);
    expect(color!.toARGB32(), AppColors.maroon.toARGB32());
  });

  testWidgets('web sources show their site name; plain text stays text', (
    tester,
  ) async {
    await _pump(
      tester,
      const GSReferences(
        references: <String>[
          'https://www.example.invalid/tourist-place/rann/',
          'TEST BOOK, page 12',
        ],
      ),
    );
    expect(find.text('example.invalid'), findsOneWidget);
    expect(find.text('tourist-place › rann'), findsOneWidget);
    expect(find.byIcon(Icons.open_in_new_rounded), findsOneWidget);
    expect(find.text('TEST BOOK, page 12'), findsOneWidget);
  });

  testWidgets('Journey labels a place as a place', (tester) async {
    final String log = jsonEncode(<Object?>[
      JourneyEntry(
        kind: JourneyKind.culture,
        id: 'p',
        title: const LocalizedText(gu: 'ટેસ્ટ સ્થળ'),
        visitedAt: DateTime(2026),
        isPlace: true,
      ).toJson(),
    ]);
    await _pump(tester, const JourneyScreen(), <String, Object>{
      'journey_log_v1': log,
    });
    // "Place · <when>", never "Culture".
    expect(find.textContaining(RegExp('^સ્થળ · ')), findsWidgets);
    expect(find.textContaining('સંસ્કૃતિ'), findsNothing);
  });
}
