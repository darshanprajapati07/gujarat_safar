import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/offline/application/offline_packs_controller.dart';
import 'package:gujarat_safar/features/offline/data/pack_downloader.dart';
import 'package:gujarat_safar/features/offline/domain/offline_pack.dart';
import 'package:gujarat_safar/features/offline/presentation/offline_packs_screen.dart';
import 'package:gujarat_safar/features/offline/presentation/offline_widgets.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test data only. A download waits for [release] so tests can see progress.
class _FakeDownloader implements PackDownloader {
  Completer<void> release = Completer<void>();
  bool fail = false;
  List<String> images = <String>[
    'https://example.org/a.jpg',
    'https://example.org/b.jpg',
  ];
  final List<String> removed = <String>[];

  @override
  Future<OfflinePack> download(
    Region region, {
    void Function(PackProgress progress)? onProgress,
  }) async {
    onProgress?.call(const PackProgress());
    onProgress?.call(const PackProgress(photosDone: 1, photosTotal: 2));
    await release.future;
    if (fail) throw Exception('offline');
    return OfflinePack(
      region: region,
      savedAt: DateTime(2026, 12, 12),
      items: const <String>['culture/a', 'artisans/b'],
      images: images,
      bytes: 3 * 1024 * 1024,
    );
  }

  @override
  Future<void> removePhotos(Iterable<String> urls) async =>
      removed.addAll(urls);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<ProviderContainer> _container(
  _FakeDownloader d, [
  Map<String, Object> prefs = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final SharedPreferences p = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(p),
      packDownloaderProvider.overrideWithValue(d),
      offlineProvider.overrideWith((ref) => Stream<bool>.value(false)),
    ],
  );
}

void main() {
  test('linked items and photos are found in a document', () {
    final Map<String, dynamic> doc = <String, dynamic>{
      'imageUrl': 'https://example.org/main.jpg',
      'videoUrl': 'https://example.org/v.mp4',
      'audioUrl': 'https://example.org/a.mp3',
      'photos': <Object?>[
        <String, Object?>{'url': 'https://example.org/p1.jpg'},
        <String, Object?>{'url': 'https://example.org/page.html'},
      ],
      'makers': <Object?>[
        <String, Object?>{'id': 'm1', 'thumbUrl': 'https://example.org/m1.jpg'},
        'm2',
      ],
      'products': <Object?>['p1'],
      'tags': <Object?>['https://example.org/not-a-photo.jpg'],
    };
    expect(linkedPaths(doc).toSet(), <String>{
      'artisans/m1',
      'artisans/m2',
      'products/p1',
    });
    expect(imageLinks(doc).toSet(), <String>{
      'https://example.org/main.jpg',
      'https://example.org/p1.jpg',
      'https://example.org/m1.jpg',
    });
  });

  test('pack round-trips through storage; sizes read well', () {
    final OfflinePack p = OfflinePack(
      region: Region.kutch,
      savedAt: DateTime(2026, 12, 12, 9),
      items: const <String>['culture/a'],
      images: const <String>['https://example.org/a.jpg'],
      bytes: 5,
      failedImages: 2,
    );
    final OfflinePack back = OfflinePack.tryFromJson(p.toJson())!;
    expect(back.region, Region.kutch);
    expect(back.items, p.items);
    expect(back.failedImages, 2);
    expect(OfflinePack.tryFromJson(<String, Object?>{'r': 'nowhere'}), isNull);
    expect(formatBytes(500 * 1024), '500 KB');
    expect(formatBytes(4404019), '4.2 MB');
    expect(formatBytes(30 * 1024 * 1024), '30 MB');
  });

  test(
    'download saves the pack; remove keeps photos another pack uses',
    () async {
      final _FakeDownloader d = _FakeDownloader()..release.complete();
      final ProviderContainer c = await _container(d);
      addTearDown(c.dispose);
      final OfflinePacksController packs = c.read(
        offlinePacksProvider.notifier,
      );

      expect(await packs.download(Region.kutch), isTrue);
      d.images = <String>[
        'https://example.org/b.jpg',
        'https://example.org/c.jpg',
      ];
      expect(await packs.download(Region.saurashtra), isTrue);
      expect(
        c.read(offlinePacksProvider).keys,
        containsAll(<Region>[Region.kutch, Region.saurashtra]),
      );
      expect(c.read(packDownloadsProvider), isEmpty);

      // Saved on the phone: a fresh start reads it back.
      final String saved = c
          .read(sharedPreferencesProvider)
          .getString(OfflinePacksController.storageKey)!;
      final ProviderContainer again = await _container(d, <String, Object>{
        OfflinePacksController.storageKey: saved,
      });
      addTearDown(again.dispose);
      expect(
        again.read(offlinePacksProvider)[Region.kutch]!.bytes,
        3 * 1024 * 1024,
      );

      await packs.remove(Region.kutch);
      expect(c.read(offlinePacksProvider).containsKey(Region.kutch), isFalse);
      expect(d.removed, <String>['https://example.org/a.jpg']); // b is shared
    },
  );

  test('a failed download is reported and saves nothing', () async {
    final _FakeDownloader d = _FakeDownloader()
      ..fail = true
      ..release.complete();
    final ProviderContainer c = await _container(d);
    addTearDown(c.dispose);
    expect(
      await c.read(offlinePacksProvider.notifier).download(Region.kutch),
      isFalse,
    );
    expect(c.read(offlinePacksProvider), isEmpty);
    expect(c.read(packErrorsProvider), contains(Region.kutch));
  });

  Future<_FakeDownloader> pump(
    WidgetTester tester,
    Widget home, {
    bool offline = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences p = await SharedPreferences.getInstance();
    final _FakeDownloader d = _FakeDownloader();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(p),
          packDownloaderProvider.overrideWithValue(d),
          offlineProvider.overrideWith((ref) => Stream<bool>.value(offline)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: home,
            bottomNavigationBar: const OfflineBanner(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return d;
  }

  testWidgets('region card: download, progress, saved, remove', (tester) async {
    final _FakeDownloader d = await pump(
      tester,
      const OfflinePackCard(region: Region.kutch),
    );
    expect(find.text('ઑફલાઇન માટે સાચવો'), findsOneWidget);
    expect(find.textContaining('કચ્છ'), findsOneWidget);

    await tester.tap(find.text('ડાઉનલોડ કરો'));
    await tester.pump();
    expect(find.text('ફોટા સચવાય છે: 2માંથી 1'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    d.release.complete();
    await tester.pumpAndSettle();
    expect(find.text('ઑફલાઇન માટે સાચવેલું'), findsOneWidget);
    expect(find.textContaining('2 પાનાં · 3.0 MB'), findsOneWidget);

    await tester.tap(find.text('દૂર કરો'));
    await tester.pumpAndSettle();
    expect(find.text('ઑફલાઇન માટે સાચવો'), findsOneWidget);
    expect(find.textContaining('ઑફલાઇનમાંથી દૂર કર્યું'), findsOneWidget);
  });

  testWidgets('offline: banner shows, download is disabled', (tester) async {
    await pump(tester, const OfflinePacksScreen(), offline: true);
    expect(
      find.text('તમે ઑફલાઇન છો. સાચવેલા પ્રદેશો હજી ખૂલશે.'),
      findsOneWidget,
    );
    expect(find.text('ડાઉનલોડ કરવા ઇન્ટરનેટ ચાલુ કરો.'), findsWidgets);
    final FilledButton b = tester.widget<FilledButton>(
      find.byType(FilledButton).first,
    );
    expect(b.onPressed, isNull);
    // Every region is listed.
    expect(find.byType(OfflinePackCard), findsNWidgets(Region.values.length));
  });
}
