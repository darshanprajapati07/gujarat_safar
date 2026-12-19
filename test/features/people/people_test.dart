import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/people/application/people_providers.dart';
import 'package:gujarat_safar/features/people/application/reading_progress.dart';
import 'package:gujarat_safar/features/people/data/firestore_people_repository.dart';
import 'package:gujarat_safar/features/people/domain/people.dart';
import 'package:gujarat_safar/features/people/presentation/people_list_screens.dart';
import 'package:gujarat_safar/features/people/presentation/people_quiz_screen.dart';
import 'package:gujarat_safar/features/people/presentation/people_screen.dart';
import 'package:gujarat_safar/features/people/presentation/tale_reader_view.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/people_info.dart';
import 'package:gujarat_safar/models/story_item.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: names, years and tales below are made up for the tests.
PsEntry _person(
  String id,
  String gu, {
  List<String> roles = const <String>['hero'],
  int? born,
  int? died,
  String region = 'saurashtra',
  String? birthplace,
}) {
  final CultureItem item = ContentMappers.culture(id, <String, Object?>{
    'title': <String, String>{'gu': gu, 'en': gu},
    'category': 'people',
    'status': 'verified',
    'psKind': 'person',
    'psRoles': roles,
    'psBorn': ?born,
    'psDied': ?died,
    'psRegion': region,
    'psBirthplace': ?(birthplace == null
        ? null
        : <String, String>{'gu': birthplace}),
  })!;
  return PsEntry(item: item);
}

const LocalizedText _bookTitle = LocalizedText(gu: 'વાતોની પોથી');

PsEntry _book() {
  final CultureItem item = ContentMappers.culture('book-a', <String, Object?>{
    'title': <String, String>{'gu': 'વાતોની પોથી'},
    'category': 'people',
    'status': 'verified',
    'psKind': 'book',
  })!;
  return PsEntry(
    item: item,
    featured: true,
    tales: FirestorePeopleRepository.talesOf('book-a', _bookTitle, <Object>[
      <String, Object>{
        'id': 'tale-2',
        'title': <String, String>{'gu': 'બીજી વાત'},
        'minutes': 20,
        'order': 2,
      },
      <String, Object>{
        'id': 'tale-1',
        'title': <String, String>{'gu': 'પહેલી વાત'},
        'minutes': 4,
        'order': 1,
      },
      <String, Object>{
        'id': 'tale-3',
        'title': <String, String>{'gu': 'ત્રીજી વાત'},
        'minutes': 9,
        'order': 3,
      },
    ]),
  );
}

final List<PsEntry> _all = sortPeople(<PsEntry>[
  _book(),
  _person(
    'p-a',
    'વીર ક',
    born: 1820,
    died: 1880,
    birthplace: 'ગામ ક',
    roles: <String>['hero'],
  ),
  _person(
    'p-b',
    'સંત ખ',
    born: 1799,
    died: 1881,
    roles: <String>['saint'],
    region: 'kutch',
  ),
  _person('p-c', 'નેતા ગ', born: 1875, died: 1950, roles: <String>['leader']),
  _person(
    'p-d',
    'ખેલાડી ઘ',
    born: 1917,
    died: 1978,
    roles: <String>['sports'],
    region: 'southGujarat',
  ),
  _person('p-e', 'રાજા ચ', born: 1391, died: 1442, roles: <String>['ruler']),
]);

class _Repo implements PeopleRepository {
  const _Repo(this.all);
  final List<PsEntry> all;
  @override
  Future<List<PsEntry>> loadAll() async => all;
}

void main() {
  final AppLocalizations l10n = AppLocalizationsGu();

  group('people helpers', () {
    test('books and people are apart; tales keep book order', () {
      expect(books(_all).map((PsEntry e) => e.id), <String>['book-a']);
      expect(persons(_all).length, 5);
      expect(allTales(_all).map((TaleRef t) => t.id), <String>[
        'tale-1',
        'tale-2',
        'tale-3',
      ]);
      expect(shortTales(allTales(_all)).map((TaleRef t) => t.id), <String>[
        'tale-1',
      ]);
      expect(totalMinutes(allTales(_all)), 33);
    });

    test('next and previous stay inside the book', () {
      final n = neighbours(_all, 'book-a', 'tale-2');
      expect(n.previous?.id, 'tale-1');
      expect(n.next?.id, 'tale-3');
      expect(neighbours(_all, 'book-a', 'tale-1').previous, isNull);
      expect(neighbours(_all, 'book-a', 'tale-3').next, isNull);
      expect(neighbours(_all, 'nope', 'tale-1').next, isNull);
    });

    test('the tale of the day changes daily and always exists', () {
      final List<TaleRef> tales = allTales(_all);
      final Set<String> seen = <String>{
        for (int d = 1; d <= 3; d++)
          taleOfDay(tales, DateTime(2026, 12, d))!.id,
      };
      expect(seen.length, 3);
      expect(taleOfDay(const <TaleRef>[], DateTime(2026)), isNull);
    });

    test('roles, centuries, regions and search', () {
      expect(withRole(_all, PsRole.saint).single.id, 'p-b');
      expect(rolesPresent(_all), contains(PsRole.sports));
      expect(centuriesPresent(_all), containsAll(<int>[14, 18, 19, 20]));
      expect(bornInCentury(_all, 19).map((PsEntry e) => e.id).toSet(), <String>{
        'p-a',
        'p-c',
      });
      expect(searchPeople(persons(_all), 'ગામ ક').single.id, 'p-a');
      expect(searchTales(allTales(_all), 'ત્રીજી').single.id, 'tale-3');
    });

    test(
      'a quiz question has four different people, the answer among them',
      () {
        final List<PsQuestion> qs = buildQuiz(_all, count: 4, seed: 7);
        expect(qs, isNotEmpty);
        for (final PsQuestion q in qs) {
          expect(q.choices.length, 4);
          expect(q.choices.map((PsEntry e) => e.id).toSet().length, 4);
          expect(q.choices.any((PsEntry e) => e.id == q.answer.id), isTrue);
          expect(q.choices.every((PsEntry e) => e.isPerson), isTrue);
        }
      },
    );
  });

  group('reading progress', () {
    test('moves forward only, and knows when a tale is finished', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ProviderContainer c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
      );
      addTearDown(c.dispose);
      final ReadingProgressController p = c.read(
        readingProgressProvider.notifier,
      );
      p.update('t', title: const LocalizedText(gu: 'વાત'), fraction: 0.5);
      p.update('t', title: const LocalizedText(gu: 'વાત'), fraction: 0.2);
      expect(c.read(readingProgressProvider).tales['t']!.fraction, 0.5);
      expect(c.read(readingProgressProvider).current?.id, 't');
      p.update('t', title: const LocalizedText(gu: 'વાત'), fraction: 0.97);
      expect(c.read(readingProgressProvider).finished('t'), isTrue);
      expect(c.read(readingProgressProvider).finishedCount, 1);
      p.forget('t');
      expect(c.read(readingProgressProvider).tales['t'], isNull);
    });
  });

  group('the database maps to people and tales', () {
    test('years in the wrong order are dropped; only people get details', () {
      final CultureItem a = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'people',
        'psKind': 'person',
        'psRoles': <String>['saint', 'wizard'],
        'psBorn': 1900,
        'psDied': 1850,
      })!;
      expect(a.people!.roles, <PsRole>[PsRole.saint]);
      expect(a.people!.born, 1900);
      expect(a.people!.died, isNull);
      final CultureItem b = ContentMappers.culture('y', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'crafts',
        'psKind': 'person',
      })!;
      expect(b.people, isNull);
    });

    test(
      'chapters are counted from 1 in the database and never skip the start',
      () {
        final StoryItem s = ContentMappers.story('t', <String, Object?>{
          'title': <String, String>{'gu': 'વાત'},
          'body': <Map<String, String>>[
            for (int i = 0; i < 6; i++) <String, String>{'gu': 'ફકરો $i'},
          ],
          'stBook': <String, Object>{
            'id': 'book-a',
            'title': <String, String>{'gu': 'પોથી'},
          },
          'stChapters': <Map<String, String>>[
            <String, String>{'gu': 'એક'},
            <String, String>{'gu': 'બે'},
          ],
          'stChapterAt': <int>[1, 4],
        })!;
        expect(s.isTale, isTrue);
        final r = s.chapterRanges;
        expect(r.map((e) => (e.start, e.end)), <(int, int)>[(0, 3), (3, 6)]);
      },
    );

    test(
      'every people and tale draft maps, each tale whole and in its book',
      () {
        final File f = File('tools/admin/drafts/people.json');
        if (!f.existsSync()) return;
        final Map<String, dynamic> json =
            jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
        final List<dynamic> culture = json['culture'] as List<dynamic>;
        final List<dynamic> stories = json['stories'] as List<dynamic>;
        expect(stories.length, greaterThan(150));
        expect(culture.length, greaterThan(60));
        for (final dynamic d in culture) {
          final Map<String, Object?> m = (d as Map<String, dynamic>)
              .cast<String, Object?>();
          final CultureItem item = ContentMappers.culture(
            m['id']! as String,
            m,
          )!;
          expect(item.people?.kind, isNotNull, reason: m['id'] as String);
        }
        for (final dynamic d in stories) {
          final Map<String, Object?> m = <String, Object?>{
            ...(d as Map<String, dynamic>).cast<String, Object?>(),
          };
          // Published, a reference holds the book's title too.
          m['stBook'] = <String, Object?>{
            'id': m['stBook'],
            'title': <String, String>{'gu': 'પોથી'},
          };
          final StoryItem s = ContentMappers.story(m['id']! as String, m)!;
          expect(s.isTale, isTrue, reason: s.id);
          expect(s.body.length, greaterThanOrEqualTo(3), reason: s.id);
          if (s.chapters.isNotEmpty) {
            expect(s.chapterRanges.length, s.chapters.length, reason: s.id);
            expect(s.chapterRanges.last.end, s.body.length, reason: s.id);
          }
        }
      },
    );
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    List<PsEntry>? all,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(400, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          peopleRepositoryProvider.overrideWithValue(_Repo(all ?? _all)),
          todayProvider.overrideWithValue(DateTime(2026, 12, 19)),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          routerConfig: GoRouter(
            routes: <RouteBase>[
              GoRoute(path: '/', builder: (_, _) => screen),
              GoRoute(
                path: AppRoutes.talesListRoute,
                builder: (_, GoRouterState s) =>
                    TalesListScreen(book: s.uri.queryParameters['book']),
              ),
              GoRoute(
                path: AppRoutes.peopleListRoute,
                builder: (_, _) => const PeopleListScreen(),
              ),
              GoRoute(
                path: AppRoutes.peopleQuiz,
                builder: (_, _) => const PeopleQuizScreen(seed: 3),
              ),
              GoRoute(
                path: AppRoutes.storyRoute,
                builder: (_, GoRouterState s) =>
                    Text('tale ${s.pathParameters['id']}'),
              ),
              GoRoute(
                path: AppRoutes.cultureRoute,
                builder: (_, GoRouterState s) =>
                    Text('page ${s.pathParameters['id']}'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the page shows today\'s tale, the books, roles and people', (
    WidgetTester tester,
  ) async {
    await show(tester, const PeopleScreen());
    expect(find.text(l10n.psHeroTitle), findsOneWidget);
    expect(find.text(l10n.psTaleOfDayTitle), findsOneWidget);
    expect(find.text(l10n.psBooksTitle), findsOneWidget);
    expect(find.text(l10n.psShortTitle), findsOneWidget);
    expect(find.text(l10n.psRolesTitle), findsOneWidget);
    expect(find.text(l10n.psPersonOfDayTitle), findsOneWidget);
    expect(find.text(l10n.psSuggestTitle), findsOneWidget);
    expect(find.text('વાતોની પોથી'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with nothing published the page says so', (
    WidgetTester tester,
  ) async {
    await show(tester, const PeopleScreen(), all: const <PsEntry>[]);
    expect(find.text(l10n.psEmptyTitle), findsOneWidget);
    expect(find.text(l10n.psSuggestTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the tales list searches and sorts shortest first', (
    WidgetTester tester,
  ) async {
    await show(tester, const TalesListScreen());
    expect(find.text('પહેલી વાત'), findsOneWidget);
    expect(find.text('ત્રીજી વાત'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ત્રીજી');
    await tester.pumpAndSettle();
    expect(find.text('ત્રીજી વાત'), findsOneWidget);
    expect(find.text('પહેલી વાત'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the people list filters by role and searches', (
    WidgetTester tester,
  ) async {
    await show(tester, const PeopleListScreen(role: PsRole.saint));
    expect(find.text('સંત ખ'), findsWidgets);
    expect(find.text('વીર ક'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the quiz runs to a score', (WidgetTester tester) async {
    await show(tester, const PeopleQuizScreen(seed: 3));
    for (int i = 0; i < 8; i++) {
      if (find.text(l10n.psQuizNext).evaluate().isEmpty &&
          find.textContaining('5').evaluate().isNotEmpty &&
          find.text(l10n.psQuizAgain).evaluate().isNotEmpty) {
        break;
      }
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.psQuizNext));
      await tester.pumpAndSettle();
      if (find.text(l10n.psQuizAgain).evaluate().isNotEmpty) break;
    }
    expect(find.text(l10n.psQuizAgain), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a person page shows the facts, legends and tales about them', (
    WidgetTester tester,
  ) async {
    final CultureItem item = ContentMappers.culture('p-a', <String, Object?>{
      'title': <String, String>{'gu': 'વીર ક', 'en': 'Hero K'},
      'category': 'people',
      'status': 'verified',
      'about': <String, String>{'gu': 'એક વીર.'},
      'psKind': 'person',
      'psRoles': <String>['hero'],
      'psBorn': 1820,
      'psDied': 1880,
      'psLegend': true,
      'psLegends': <Map<String, String>>[
        <String, String>{'gu': 'એક દંતકથા'},
      ],
      'psFacts': <Map<String, String>>[
        <String, String>{'gu': 'એક વાત'},
      ],
      'stories': <Map<String, Object>>[
        <String, Object>{
          'id': 'tale-1',
          'title': <String, String>{'gu': 'પહેલી વાત'},
        },
      ],
    })!;
    await show(tester, Scaffold(body: CultureDetailView(item: item)));
    expect(find.text(l10n.psFactBorn), findsOneWidget);
    expect(find.text(l10n.psLegendNote), findsOneWidget);
    expect(find.text(l10n.psFactsTitle), findsOneWidget);
    expect(find.text(l10n.psLegendsTitle), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.psTalesAbout), 400);
    expect(find.text('પહેલી વાત'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the reader shows the original text, chapter by chapter', (
    WidgetTester tester,
  ) async {
    final StoryItem s = ContentMappers.story('tale-2', <String, Object?>{
      'title': <String, String>{'gu': 'બીજી વાત'},
      'status': 'verified',
      'body': <Map<String, String>>[
        <String, String>{'gu': 'પહેલો ફકરો.'},
        <String, String>{'gu': 'દુહાની પહેલી લીટી\nદુહાની બીજી લીટી'},
        <String, String>{'gu': 'બીજા પ્રકરણનો ફકરો.'},
      ],
      'stBook': <String, Object>{
        'id': 'book-a',
        'title': <String, String>{'gu': 'વાતોની પોથી'},
      },
      'stChapters': <Map<String, String>>[
        <String, String>{'gu': 'શરૂઆત'},
        <String, String>{'gu': 'અંત'},
      ],
      'stChapterAt': <int>[1, 3],
      'stMinutes': 20,
      'stSource': 'https://gu.wikisource.org/wiki/x',
    })!;
    await show(tester, TaleReaderView(item: s));
    expect(find.text(l10n.psReaderOriginal), findsOneWidget);
    expect(find.text('પહેલો ફકરો.'), findsOneWidget);
    expect(find.text('બીજા પ્રકરણનો ફકરો.'), findsNothing);
    await tester.scrollUntilVisible(find.textContaining('અંત'), 300);
    await tester.tap(find.textContaining('અંત').last);
    await tester.pumpAndSettle();
    expect(find.text('બીજા પ્રકરણનો ફકરો.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.psReaderEnd), 300);
    expect(find.text(l10n.psReaderOpenSource), findsOneWidget);
    expect(find.textContaining('ત્રીજી વાત'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
