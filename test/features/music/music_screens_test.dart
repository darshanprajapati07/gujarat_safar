import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/audio/application/audio_controller.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/music/application/music_downloads.dart';
import 'package:gujarat_safar/features/music/application/music_library.dart';
import 'package:gujarat_safar/features/music/application/music_player.dart';
import 'package:gujarat_safar/features/music/application/music_providers.dart';
import 'package:gujarat_safar/features/music/domain/music.dart';
import 'package:gujarat_safar/features/music/presentation/music_widgets.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/services/firebase/firebase_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/music_fakes.dart';

final MusicCatalog _catalog = MusicCatalog(
  tracks: <Track>[
    testTrack(
      'a',
      year: 1998,
      region: Region.kutch,
      lyrics: '[00:01.00]પહેલી પંક્તિ\n[00:30.00]બીજી પંક્તિ',
    ),
    testTrack('b', year: 1972, singer: 's2', type: MusicType.garba),
    testTrack('c', type: MusicType.prabhatiya),
  ],
  singers: <Singer>[
    Singer(id: 's1', name: guText('ગાયક s1')),
    Singer(id: 's2', name: guText('ગાયક s2')),
  ],
  playlists: <TeamPlaylist>[
    TeamPlaylist(
      id: 'p',
      title: guText('યાદી પી'),
      trackIds: const ['b', 'zz'],
    ),
    TeamPlaylist(id: 'q', title: guText('ખાલી યાદી'), trackIds: const ['zz']),
  ],
);

/// The real router and tab shell, so going between pages is tested too.
Future<(ProviderContainer, GoRouter)> _pump(
  WidgetTester tester,
  MusicCatalog catalog,
) async {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences p = await SharedPreferences.getInstance();
  late GoRouter router;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(p),
        firebaseAvailableProvider.overrideWithValue(false),
        musicRepositoryProvider.overrideWithValue(FakeMusicRepository(catalog)),
        musicEngineProvider.overrideWithValue(FakeMusicEngine()),
        musicFilesProvider.overrideWithValue(FakeMusicFiles()),
        audioEngineProvider.overrideWithValue(SilentAudioEngine()),
        todayProvider.overrideWithValue(DateTime(2026, 12, 17, 6)),
      ],
      child: Consumer(
        builder: (_, WidgetRef ref, _) {
          router = ref.watch(appRouterProvider);
          return MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light,
            locale: const Locale('gu'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            // Turning discs never settle; this is the user's own switch.
            builder: (BuildContext context, Widget? child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
          );
        },
      ),
    ),
  );
  // Past the splash, whose timer would otherwise outlive the test.
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  router.go(AppRoutes.exploreCategory(CultureCategory.folkMusic));
  await tester.pumpAndSettle();
  return (
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)),
    router,
  );
}

void main() {
  testWidgets('with no songs yet, says so and asks for suggestions', (
    WidgetTester tester,
  ) async {
    await _pump(tester, MusicCatalog());
    expect(find.text('ગીતો ઉમેરાઈ રહ્યાં છે'), findsOneWidget);
    expect(find.text('ગીત સૂચવો'), findsOneWidget);
    expect(find.text('બધું મિક્સ વગાડો'), findsNothing);
  });

  testWidgets('home shows shelves; a song plays and opens the player', (
    WidgetTester tester,
  ) async {
    final (ProviderContainer c, GoRouter _) = await _pump(tester, _catalog);
    expect(find.text('સવારનાં ગીતો'), findsOneWidget); // It is 6 am.
    expect(find.text('યાદી પી'), findsOneWidget);
    expect(find.text('ખાલી યાદી'), findsNothing); // Nothing published in it.
    expect(find.text('પ્રદેશ રેડિયો'), findsOneWidget);

    await tester.tap(find.text('ગીત a').last);
    await tester.pumpAndSettle();
    expect(c.read(musicPlayerProvider).track!.id, 'a');
    final Finder mini = find.byType(MusicMiniPlayer);
    expect(
      find.descendant(of: mini, matching: find.text('ગીત a')),
      findsOneWidget,
    );

    // Open the full player: details and lyrics are there.
    await tester.tap(find.descendant(of: mini, matching: find.text('ગીત a')));
    await tester.pumpAndSettle();
    expect(find.text('હમણાં વાગે છે'), findsOneWidget);
    expect(find.text('પહેલી પંક્તિ'), findsOneWidget);
    expect(find.text('ટીમનું રેકોર્ડિંગ'), findsOneWidget);

    // Like it, then go to the singer; Back returns to the music page.
    await tester.tap(find.byTooltip('ગમે છે'));
    await tester.pumpAndSettle();
    expect(c.read(musicLibraryProvider).likedIds, <String>['a']);
    await tester.tap(
      find
          .ancestor(
            of: find.text('ગાયક s1').first,
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('ફૉલો કરો'), findsOneWidget);
    expect(find.text('હમણાં વાગે છે'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('ગુજરાતનું સંગીત'), findsOneWidget);
  });

  testWidgets('filter by singer', (WidgetTester tester) async {
    final (_, GoRouter router) = await _pump(tester, _catalog);
    router.go(AppRoutes.musicSongs());
    await tester.pumpAndSettle();
    expect(find.byType(TrackTile), findsNWidgets(3));
    await tester.tap(find.text('ફિલ્ટર'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'ગાયક s2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 ગીત બતાવો'));
    await tester.pumpAndSettle();
    expect(find.byType(TrackTile), findsOneWidget);
    expect(find.text('ગીત b'), findsOneWidget);
  });

  testWidgets('make a playlist from a song menu and find it in my music', (
    WidgetTester tester,
  ) async {
    final (ProviderContainer c, GoRouter router) = await _pump(
      tester,
      _catalog,
    );
    router.go(AppRoutes.musicSongs());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ગીત b: વધુ વિકલ્પો'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('યાદીમાં ઉમેરો'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('નવી યાદી બનાવો'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'મારી પહેલી');
    await tester.pump();
    await tester.tap(find.text('બનાવો'));
    await tester.pumpAndSettle();
    expect(c.read(musicLibraryProvider).playlists.single.trackIds, <String>[
      'b',
    ]);
    router.go(AppRoutes.musicLibrary);
    await tester.pumpAndSettle();
    // Gujarati counts 0 as "one": it must still not read "1 song".
    expect(find.text('0 ગીતો'), findsNWidgets(3));
    await tester.tap(find.text('મારી પહેલી'));
    await tester.pumpAndSettle();
    expect(find.text('ગીત b'), findsOneWidget);
  });
}
