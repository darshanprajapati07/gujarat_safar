import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/application/culture_providers.dart';
import 'package:gujarat_safar/features/culture/domain/culture_repository.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_screen.dart';
import 'package:gujarat_safar/features/dance/application/dance_progress.dart';
import 'package:gujarat_safar/features/dance/application/dance_providers.dart';
import 'package:gujarat_safar/features/dance/domain/dance.dart';
import 'package:gujarat_safar/features/dance/domain/taal.dart';
import 'package:gujarat_safar/features/dance/presentation/dance_practice_screen.dart';
import 'package:gujarat_safar/features/dance/presentation/dance_screen.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/events/domain/events_repository.dart';
import 'package:gujarat_safar/features/music/application/music_player.dart';
import 'package:gujarat_safar/features/music/application/music_providers.dart';
import 'package:gujarat_safar/features/music/domain/music.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/dance_info.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/festival_event.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/models/watch_video.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../support/music_fakes.dart';

// Made-up test data only.
Dance _dance(
  String id,
  DanceInfo info, {
  List<WatchVideo> videos = const <WatchVideo>[],
}) => Dance(
  item: CultureItem(
    id: id,
    title: guText('નૃત્ય $id'),
    status: VerificationStatus.verified,
    category: CultureCategory.folkDance,
    about: guText('પરિચય $id'),
    dance: info,
    watchVideos: videos,
  ),
);

final List<Dance> _dances = <Dance>[
  _dance(
    'a',
    DanceInfo(
      type: DanceType.raas,
      formation: DanceFormation.circle,
      dancedBy: DancedBy.men,
      hands: DanceHands.sticks,
      region: Region.saurashtra,
      beats: 6,
      clapBeats: const <int>[1, 4],
      tempo: 120,
      steps: <LocalizedText>[guText('પહેલું પગલું'), guText('બીજું પગલું')],
      menWear: guText('પોશાક'),
      instruments: <LocalizedText>[guText('વાદ્ય')],
    ),
    videos: <WatchVideo>[
      const WatchVideo(youtubeId: 'AAAAAAAAAAA', by: 'ચેનલ ૧'),
      WatchVideo(
        youtubeId: 'BBBBBBBBBBB',
        by: 'ચેનલ ૨',
        title: guText('બીજો વીડિયો'),
      ),
    ],
  ),
  _dance(
    'b',
    const DanceInfo(
      type: DanceType.work,
      formation: DanceFormation.rows,
      dancedBy: DancedBy.women,
      hands: DanceHands.poles,
      region: Region.kutch,
    ),
  ),
];

class _Dances implements DancesRepository {
  const _Dances(this.list);
  final List<Dance> list;
  @override
  Future<List<Dance>> loadAll() async => list;
}

class _Culture implements CultureRepository {
  @override
  Future<CultureItem?> load(String id) async => <CultureItem>[
    for (final Dance d in _dances)
      if (d.id == id) d.item,
  ].firstOrNull;
}

class _Events implements EventsRepository {
  @override
  Future<List<FestivalEvent>> loadAll() async => <FestivalEvent>[
    FestivalEvent(
      id: 'e1',
      title: guText('મેળો'),
      startDate: DateTime(2027, 1, 5),
      status: VerificationStatus.verified,
      culture: <FeaturedItem>[FeaturedItem(id: 'a', title: guText('નૃત્ય a'))],
    ),
    FestivalEvent(
      id: 'e2',
      title: guText('બીજો મેળો'),
      startDate: DateTime(2027, 1, 2),
      status: VerificationStatus.verified,
    ),
  ];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Engine implements TaalEngine {
  final List<String> log = <String>[];
  TaalAudio? audio;
  @override
  Duration position = Duration.zero;
  void Function()? interrupted;

  @override
  Future<void> play(
    TaalAudio a, {
    required bool muted,
    required void Function() onStopped,
  }) async {
    audio = a;
    position = Duration.zero;
    interrupted = onStopped;
    log.add('play ${a.beats}${muted ? ' muted' : ''}');
  }

  @override
  Future<void> setMuted(bool m) async => log.add('muted $m');
  @override
  Future<void> stop() async => log.add('stop');
  @override
  Future<void> dispose() async => log.add('dispose');
}

void main() {
  final AppLocalizationsGu gu = AppLocalizationsGu();
  late _Engine engine;
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester,
    String start, {
    List<Dance>? dances,
    Size size = const Size(800, 3600),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences p = await SharedPreferences.getInstance();
    engine = _Engine();
    final GoRouter router = GoRouter(
      initialLocation: start,
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const DanceScreen()),
        GoRoute(
          path: AppRoutes.cultureRoute,
          builder: (_, GoRouterState s) =>
              CultureDetailScreen(id: s.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.dancePracticeRoute,
          builder: (_, GoRouterState s) =>
              DancePracticeScreen(danceId: s.uri.queryParameters['dance']),
        ),
        GoRoute(
          path: AppRoutes.eventRoute,
          builder: (_, GoRouterState s) =>
              Text('EVENT ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(p),
          dancesRepositoryProvider.overrideWithValue(
            _Dances(dances ?? _dances),
          ),
          cultureRepositoryProvider.overrideWithValue(_Culture()),
          eventsRepositoryProvider.overrideWithValue(_Events()),
          todayProvider.overrideWithValue(DateTime(2026, 12, 17)),
          musicRepositoryProvider.overrideWithValue(
            FakeMusicRepository(
              MusicCatalog(
                tracks: <Track>[
                  testTrack('g', type: MusicType.garba),
                  testTrack('l', type: MusicType.halarda),
                ],
              ),
            ),
          ),
          musicEngineProvider.overrideWithValue(FakeMusicEngine()),
          taalEngineProvider.overrideWith((ref) {
            ref.onDispose(engine.dispose);
            return engine;
          }),
          taalRendererProvider.overrideWithValue(
            (TaalPattern p, List<int> r, TaalSound s) async =>
                renderTaal(p, rounds: r, sound: s),
          ),
        ],
        child: Builder(
          builder: (BuildContext context) {
            container = ProviderScope.containerOf(context);
            return MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.light,
              locale: const Locale('gu'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (BuildContext context, Widget? child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  disableAnimations: true,
                  textScaler: TextScaler.linear(textScale),
                ),
                child: child!,
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists the dances, the next festival and songs to dance to', (
    WidgetTester tester,
  ) async {
    await pump(tester, '/');
    expect(find.text('નૃત્ય a'), findsOneWidget);
    expect(find.text('નૃત્ય b'), findsOneWidget);
    // Only festivals linked to a dance, only songs one dances to.
    expect(find.text('મેળો'), findsOneWidget);
    expect(find.text('બીજો મેળો'), findsNothing);
    expect(find.text('ગીત g'), findsOneWidget);
    expect(find.text('ગીત l'), findsNothing);
  });

  testWidgets('filters by kind, and opens a dance', (
    WidgetTester tester,
  ) async {
    await pump(tester, '/');
    await tester.tap(find.widgetWithText(ChoiceChip, gu.danceTypeWork));
    await tester.pumpAndSettle();
    expect(find.text('નૃત્ય a'), findsNothing);
    await tester.tap(find.text('નૃત્ય b'));
    await tester.pumpAndSettle();
    expect(find.text('પરિચય b'), findsOneWidget);
    // Nothing is shown for what isn't known.
    expect(find.text(gu.danceStepsTitle), findsNothing);
    expect(find.text(gu.dancePractiseThis), findsNothing);
  });

  testWidgets('filters by region from the menu', (WidgetTester tester) async {
    await pump(tester, '/');
    await tester.tap(find.textContaining(gu.danceFilterRegion));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, gu.regionKutch));
    await tester.pumpAndSettle();
    expect(find.text('નૃત્ય a'), findsNothing);
    expect(find.text('નૃત્ય b'), findsOneWidget);
  });

  testWidgets('can show only dances with a video', (WidgetTester tester) async {
    await pump(tester, '/');
    await tester.tap(find.text(gu.danceHasVideo));
    await tester.pumpAndSettle();
    expect(find.text('નૃત્ય a'), findsOneWidget);
    expect(find.text('નૃત્ય b'), findsNothing);
  });

  testWidgets('a long list is grouped by kind, and a group opens', (
    WidgetTester tester,
  ) async {
    await pump(
      tester,
      '/',
      dances: <Dance>[
        for (int i = 1; i <= 9; i++)
          _dance('w$i', const DanceInfo(type: DanceType.work)),
        _dance('g', const DanceInfo(type: DanceType.garba)),
      ],
    );
    expect(find.text('નૃત્ય w4'), findsOneWidget);
    expect(find.text('નૃત્ય w5'), findsNothing);
    await tester.tap(find.text(gu.danceGroupAll(9)));
    await tester.pumpAndSettle();
    expect(find.text('નૃત્ય w9'), findsOneWidget);
  });

  testWidgets('videos name their owner, and load nothing until asked', (
    WidgetTester tester,
  ) async {
    await pump(tester, '/culture/a');
    expect(find.text(gu.danceWatchTitle), findsOneWidget);
    expect(find.text(gu.videoCredit('ચેનલ ૧')), findsOneWidget);
    expect(find.text(gu.videoCredit('ચેનલ ૨')), findsOneWidget);
    expect(find.text('બીજો વીડિયો'), findsOneWidget);
    expect(find.byType(WebViewWidget), findsNothing);
  });

  testWidgets('with no dances yet, practising is still offered', (
    WidgetTester tester,
  ) async {
    await pump(tester, '/', dances: const <Dance>[]);
    expect(find.text(gu.danceEmptyTitle), findsOneWidget);
    await tester.tap(find.text(gu.dancePractise).first);
    await tester.pumpAndSettle();
    expect(find.text(gu.practiceStart), findsOneWidget);
  });

  testWidgets('a dance page shows its details and can be marked as learned', (
    WidgetTester tester,
  ) async {
    await pump(tester, '/culture/a');
    for (final String s in <String>[
      'પહેલું પગલું',
      'પોશાક',
      'વાદ્ય',
      'મેળો',
      gu.danceHandsSticks,
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    await tester.tap(find.text(gu.danceKnowMark));
    await tester.pumpAndSettle();
    expect(find.text(gu.danceKnow), findsOneWidget);
    expect(container.read(danceProgressProvider).learned, contains('a'));
  });

  testWidgets(
    "practice starts with the dance's own taal and follows the sound",
    (WidgetTester tester) async {
      await pump(tester, AppRoutes.dancePractice('a'));
      expect(find.text(gu.practiceBeats(6)), findsOneWidget);
      expect(find.text(gu.practiceTempo(120)), findsOneWidget);
      expect(find.bySemanticsLabel(gu.practiceBeatClap(4)), findsOneWidget);

      await tester.tap(find.text(gu.practiceStart));
      await tester.pump();
      await tester.pump();
      expect(engine.log, <String>['play 6']);
      engine.position = const Duration(milliseconds: 1600);
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.widget<TaalRing>(find.byType(TaalRing)).beat, 4);

      // Moving a clap restarts the sound with it.
      await tester.tap(find.byKey(const ValueKey<String>('beat-2')));
      await tester.pump();
      await tester.pump();
      expect(engine.log, <String>['play 6', 'play 6']);
      expect(find.bySemanticsLabel(gu.practiceBeatClap(2)), findsOneWidget);

      // A phone call stops it.
      engine.interrupted!();
      await tester.pump();
      expect(find.text(gu.practiceStart), findsOneWidget);
      expect(tester.widget<TaalRing>(find.byType(TaalRing)).beat, isNull);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('starting practice pauses a song', (WidgetTester tester) async {
    await pump(tester, AppRoutes.dancePractice());
    final Track t = testTrack('x');
    unawaited(
      container.read(musicPlayerProvider.notifier).toggleTrack(t, <Track>[t]),
    );
    await tester.pump();
    await tester.pump();
    expect(container.read(musicPlayerProvider).playing, isTrue);
    await tester.tap(find.text(gu.practiceStart));
    await tester.pump();
    await tester.pump();
    expect(container.read(musicPlayerProvider).playing, isFalse);
    await tester.tap(find.text(gu.practiceStop));
    await tester.pumpAndSettle();
    expect(engine.log.last, 'stop');
  });

  testWidgets('leaving the page stops the sound', (WidgetTester tester) async {
    await pump(tester, '/');
    await tester.tap(find.text(gu.dancePractise).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(gu.practiceStart));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(engine.log, containsAllInOrder(<String>['stop', 'dispose']));
  });

  testWidgets('fits a small phone with large text', (
    WidgetTester tester,
  ) async {
    for (final String at in <String>[
      '/',
      '/culture/a',
      AppRoutes.dancePractice('a'),
    ]) {
      await pump(tester, at, size: const Size(320, 640), textScale: 1.6);
      for (int i = 0; i < 12; i++) {
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -450),
          warnIfMissed: false,
        );
        await tester.pump();
      }
      final Object? e = tester.takeException();
      expect(e is FlutterError ? e.toStringDeep() : e, isNull, reason: at);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
  });
}
