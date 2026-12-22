import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/literature/application/literature_providers.dart';
import 'package:gujarat_safar/features/literature/domain/literature.dart';
import 'package:gujarat_safar/features/literature/presentation/literature_list_screen.dart';
import 'package:gujarat_safar/features/literature/presentation/literature_quiz_screen.dart';
import 'package:gujarat_safar/features/literature/presentation/literature_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/literature_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Made-up test data only: these are not real writers or books.
LitEntry _e(
  String id,
  String gu,
  LiteratureInfo info, {
  bool featured = false,
}) => LitEntry(
  featured: featured,
  item: CultureItem(
    id: id,
    title: LocalizedText(gu: gu, en: id),
    status: VerificationStatus.verified,
    category: CultureCategory.literature,
    literature: info,
  ),
);

final List<LitEntry> _all = <LitEntry>[
  _e(
    'kavi-a',
    'અમર કવિ',
    const LiteratureInfo(
      kind: LitKind.writer,
      era: LitEra.bhakti,
      forms: <LitForm>[LitForm.pad],
      born: 1500,
      died: 1560,
      penName: LocalizedText(gu: 'અમી'),
      lines: <LocalizedText>[
        LocalizedText(gu: 'પહેલી પંક્તિ', en: 'The first line'),
      ],
    ),
  ),
  _e(
    'kavi-b',
    'કલમ લેખક',
    const LiteratureInfo(
      kind: LitKind.writer,
      era: LitEra.sudharak,
      forms: <LitForm>[LitForm.novel],
      born: 1840,
      died: 1900,
    ),
    featured: true,
  ),
  _e(
    'kavi-c',
    'ગીત ગાયક',
    const LiteratureInfo(
      kind: LitKind.writer,
      era: LitEra.gandhi,
      forms: <LitForm>[LitForm.geet],
      born: 1900,
    ),
  ),
  _e(
    'kavi-d',
    'સરળ સર્જક',
    const LiteratureInfo(
      kind: LitKind.writer,
      era: LitEra.adhunik,
      forms: <LitForm>[LitForm.ghazal],
      lines: <LocalizedText>[LocalizedText(gu: 'બીજી પંક્તિ')],
    ),
  ),
  _e(
    'pustak-1',
    'સોનેરી પુસ્તક',
    const LiteratureInfo(
      kind: LitKind.work,
      era: LitEra.sudharak,
      forms: <LitForm>[LitForm.novel],
      year: 1870,
      author: FeaturedItem(
        id: 'kavi-b',
        title: LocalizedText(gu: 'કલમ લેખક'),
      ),
      firstOf: LocalizedText(gu: 'પહેલી કસોટી-નવલકથા'),
    ),
  ),
  _e(
    'pustak-2',
    'નાનું પુસ્તક',
    const LiteratureInfo(
      kind: LitKind.work,
      era: LitEra.sudharak,
      forms: <LitForm>[LitForm.essay],
      year: 1860,
      author: FeaturedItem(
        id: 'kavi-b',
        title: LocalizedText(gu: 'કલમ લેખક'),
      ),
    ),
  ),
  _e(
    'yug-bhakti',
    'ભક્તિ યુગ',
    const LiteratureInfo(kind: LitKind.era, era: LitEra.bhakti),
  ),
];

class _Repo implements LiteratureRepository {
  const _Repo(this.list);
  final List<LitEntry> list;
  @override
  Future<List<LitEntry>> loadAll() async => list;
}

void main() {
  final AppLocalizationsGu l10n = AppLocalizationsGu();

  group('the database maps to literature', () {
    test('fields are read, a death before the birth is dropped', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'literature',
        'litKind': 'writer',
        'litEra': 'pandit',
        'litForms': <String>['sonnet', 'nonsense', 'essay'],
        'penName': <String, String>{'gu': 'ઉપનામ'},
        'bornYear': 1880,
        'diedYear': 1870,
        'litAuthor': <String, Object>{
          'id': 'y',
          'title': <String, String>{'gu': 'વાય'},
        },
        'lines': <Object>[
          <String, String>{'gu': 'એક', 'en': 'one'},
        ],
        'readUrl': 'http://not-https.example',
      })!;
      final LiteratureInfo i = item.literature!;
      expect(i.kind, LitKind.writer);
      expect(i.era, LitEra.pandit);
      expect(i.forms, <LitForm>[LitForm.sonnet, LitForm.essay]);
      expect(i.born, 1880);
      expect(i.died, isNull);
      expect(i.author?.id, 'y');
      expect(i.lines.single.en, 'one');
      expect(i.readUrl, isNull);
      expect(item.food, isNull);
    });

    test('only literature gets literature details', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'crafts',
        'litKind': 'writer',
      })!;
      expect(item.literature, isNull);
    });
  });

  group('lists', () {
    test('featured first, then by age and year', () {
      expect(sortLit(_all).map((LitEntry e) => e.id).take(3), <String>[
        'kavi-b',
        'kavi-a',
        'yug-bhakti',
      ]);
    });

    test('filed under the first Gujarati letter', () {
      expect(initialOf('અમર કવિ'), 'અ');
      expect(initialOf('કલમ'), 'ક');
      expect(initialOf('Latin'), isNull);
      expect(initialOf(''), isNull);
    });

    test('a filter narrows by age, form, letter and words', () {
      const LitFilter writers = LitFilter(kind: LitKind.writer);
      expect(_all.where(writers.matches), hasLength(4));
      expect(
        _all
            .where(writers.copyWith(era: () => LitEra.gandhi).matches)
            .single
            .id,
        'kavi-c',
      );
      expect(
        _all
            .where(writers.copyWith(family: () => LitFamily.fiction).matches)
            .single
            .id,
        'kavi-b',
      );
      expect(
        _all.where(writers.copyWith(letter: () => 'ગ').matches).single.id,
        'kavi-c',
      );
      // A pen name finds its writer.
      expect(
        _all.where(writers.copyWith(words: 'અમી').matches).single.id,
        'kavi-a',
      );
      // An author's name finds their works.
      expect(
        _all
            .where(const LitFilter(kind: LitKind.work, words: 'કલમ').matches)
            .length,
        2,
      );
    });

    test('works by a writer, oldest first; firsts in order', () {
      expect(worksBy(_all, 'kavi-b').map((LitEntry e) => e.id), <String>[
        'pustak-2',
        'pustak-1',
      ]);
      expect(firsts(_all).single.id, 'pustak-1');
      expect(eraPage(_all, LitEra.bhakti)?.id, 'yug-bhakti');
      expect(inEra(_all, LitEra.bhakti).single.id, 'kavi-a');
    });

    test('a life line runs from birth through the works to death', () {
      final List<LifeEvent> life = lifeLine(_all[1], _all);
      expect(life.map((LifeEvent e) => e.year), <int>[1840, 1860, 1870, 1900]);
      expect(life.first.born, isTrue);
      expect(life.last.work, isNull);
      // A writer with nothing dated has no life line.
      expect(lifeLine(_all[3], _all), isEmpty);
    });

    test('the line of the day holds all day and changes the next', () {
      final LitQuote a = quoteOfDay(_all, DateTime(2026, 12, 18, 6))!;
      final LitQuote b = quoteOfDay(_all, DateTime(2026, 12, 18, 23))!;
      final LitQuote c = quoteOfDay(_all, DateTime(2026, 12, 19))!;
      expect(a.line.gu, b.line.gu);
      expect(a.line.gu, isNot(c.line.gu));
      expect(quoteOfDay(const <LitEntry>[], DateTime(2026)), isNull);
    });
  });

  group('quiz', () {
    test('four writers to choose from, the answer among them', () {
      final List<QuizQuestion> qs = buildQuiz(_all, random: math.Random(1));
      // Two works, two lines, one pen name.
      expect(qs, hasLength(5));
      for (final QuizQuestion q in qs) {
        expect(q.choices, hasLength(4));
        expect(q.choices.map((LitEntry e) => e.id).toSet(), hasLength(4));
        expect(q.choices.map((LitEntry e) => e.id), contains(q.answer.id));
        expect(
          q.choices.every((LitEntry e) => e.kind == LitKind.writer),
          isTrue,
        );
      }
      final QuizQuestion work = qs.firstWhere(
        (QuizQuestion q) => q.ask == QuizAsk.wroteWork,
      );
      expect(work.answer.id, 'kavi-b');
    });

    test('no quiz with fewer than four writers', () {
      expect(buildQuiz(_all.skip(2).toList(), random: math.Random(1)), isEmpty);
    });
  });

  group('shelf', () {
    test(
      'reading a work takes it off the to-read list, and is stored',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final ProviderContainer c = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(c.dispose);
        final LiteratureShelfController shelf = c.read(
          literatureShelfProvider.notifier,
        );
        expect(await shelf.toggle(ShelfMark.toRead, 'pustak-1'), isTrue);
        await shelf.set(ShelfMark.read, 'pustak-1', on: true);
        expect(
          c.read(literatureShelfProvider).has(ShelfMark.toRead, 'pustak-1'),
          isFalse,
        );
        expect(
          c.read(literatureShelfProvider).has(ShelfMark.read, 'pustak-1'),
          isTrue,
        );
        final Object? stored = jsonDecode(
          prefs.getString(LiteratureShelfController.storageKey)!,
        );
        expect(stored, isA<List<Object?>>());
        expect((stored! as List<Object?>).single, containsPair('kind', 'read'));
      },
    );
  });

  Future<void> show(WidgetTester tester, Widget screen) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          literatureRepositoryProvider.overrideWithValue(_Repo(_all)),
          todayProvider.overrideWithValue(DateTime(2026, 12, 18)),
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
                path: AppRoutes.literatureListRoute,
                builder: (_, GoRouterState s) => LiteratureListScreen(
                  kind: LitKind.values.byName(s.pathParameters['kind']!),
                ),
              ),
              GoRoute(
                path: AppRoutes.literatureQuiz,
                builder: (_, _) => LiteratureQuizScreen(random: math.Random(3)),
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

  testWidgets('the page shows the line of the day, ages and shelves', (
    WidgetTester tester,
  ) async {
    await show(tester, const LiteratureScreen());
    expect(find.text(l10n.litHeroTitle), findsOneWidget);
    expect(find.text(l10n.litLineTitle), findsOneWidget);
    expect(find.text(l10n.litJourneyTitle), findsOneWidget);
    // The bhakti age is open first, with its writer and its page.
    expect(find.text(l10n.litEraOpen), findsOneWidget);
    expect(find.text('અમર કવિ'), findsWidgets);
    // Another age opens on a tap.
    expect(find.textContaining(l10n.litYears(1915, 1945)), findsNothing);
    await tester.ensureVisible(find.text(l10n.litEraGandhi).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.litEraGandhi).first);
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.litYears(1915, 1945)), findsOneWidget);
    expect(find.text('ગીત ગાયક'), findsWidgets);
    // This age has no page of its own yet.
    expect(find.text(l10n.litEraOpen), findsNothing);
    expect(find.text(l10n.litFirstsTitle), findsOneWidget);
    expect(find.text('પહેલી કસોટી-નવલકથા'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the writers list groups by age and searches', (
    WidgetTester tester,
  ) async {
    await show(tester, const LiteratureListScreen(kind: LitKind.writer));
    expect(find.textContaining(l10n.litEraBhakti), findsOneWidget);
    expect(find.text('સરળ સર્જક'), findsOneWidget);
    expect(find.text('સોનેરી પુસ્તક'), findsNothing);

    await tester.enterText(find.byType(TextField), 'કંઈ નહીં');
    await tester.pumpAndSettle();
    expect(find.text(l10n.litNoMatch), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the quiz runs to a score', (WidgetTester tester) async {
    await show(tester, LiteratureQuizScreen(random: math.Random(3)));
    for (int i = 0; i < 5; i++) {
      expect(find.text(l10n.litQuizProgress(i + 1, 5)), findsOneWidget);
      // Pick the first choice, whatever it is.
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.litQuizNext));
      await tester.pumpAndSettle();
    }
    expect(find.text(l10n.litQuizDone), findsOneWidget);
    expect(find.text(l10n.litQuizAgain), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
