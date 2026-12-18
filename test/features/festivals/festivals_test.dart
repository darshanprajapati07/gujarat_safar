import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/festivals/application/festival_providers.dart';
import 'package:gujarat_safar/features/festivals/domain/festival.dart';
import 'package:gujarat_safar/features/festivals/presentation/festival_list_screen.dart';
import 'package:gujarat_safar/features/festivals/presentation/festival_presentation.dart';
import 'package:gujarat_safar/features/festivals/presentation/festival_quiz_screen.dart';
import 'package:gujarat_safar/features/festivals/presentation/festivals_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/festival_event.dart';
import 'package:gujarat_safar/models/festival_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

FestEntry _fest(
  String id,
  String gu, {
  FestKind kind = FestKind.parv,
  GujMonth? month,
  Paksha? paksha,
  int? tithi,
  List<int> greg = const <int>[],
  List<Faith> faiths = const <Faith>[],
  List<Region> regions = const <Region>[],
  bool all = false,
  bool featured = false,
  FestCalendar? calendar,
}) => FestEntry(
  featured: featured,
  item: CultureItem(
    id: id,
    title: LocalizedText(gu: gu, en: gu),
    category: CultureCategory.festivals,
    status: VerificationStatus.verified,
    festival: FestivalInfo(
      kind: kind,
      calendar: calendar ?? (month == null ? null : FestCalendar.lunar),
      month: month,
      paksha: paksha,
      tithi: tithi,
      gregMonths: greg,
      faiths: faiths,
      regions: regions,
      allGujarat: all,
    ),
  ),
);

final List<FestEntry> _all = <FestEntry>[
  _fest(
    'diwali',
    'દિવાળી',
    month: GujMonth.aso,
    paksha: Paksha.vad,
    tithi: 15,
    all: true,
    featured: true,
  ),
  _fest(
    'navratri',
    'નવરાત્રિ',
    month: GujMonth.aso,
    paksha: Paksha.sud,
    tithi: 1,
    all: true,
    featured: true,
  ),
  _fest(
    'bestu',
    'બેસતું વર્ષ',
    month: GujMonth.kartak,
    paksha: Paksha.sud,
    tithi: 1,
    all: true,
  ),
  _fest(
    'tarnetar',
    'તરણેતરનો મેળો',
    kind: FestKind.mela,
    month: GujMonth.bhadarvo,
    paksha: Paksha.sud,
    tithi: 4,
    regions: <Region>[Region.saurashtra],
  ),
  _fest(
    'shamlaji',
    'શામળાજીનો મેળો',
    kind: FestKind.mela,
    month: GujMonth.kartak,
    paksha: Paksha.sud,
    tithi: 11,
    regions: <Region>[Region.northGujarat],
  ),
  _fest(
    'jaya',
    'જયા પાર્વતી',
    kind: FestKind.vrat,
    month: GujMonth.ashadh,
    paksha: Paksha.sud,
    tithi: 13,
  ),
  _fest(
    'rann',
    'રણ ઉત્સવ',
    kind: FestKind.utsav,
    greg: <int>[11, 12, 1, 2],
    regions: <Region>[Region.kutch],
    calendar: FestCalendar.gregorian,
  ),
  _fest(
    'paryushan',
    'પર્યુષણ',
    month: GujMonth.shravan,
    faiths: <Faith>[Faith.jain],
    all: true,
  ),
  _fest(
    'natal',
    'નાતાલ',
    greg: <int>[12],
    faiths: <Faith>[Faith.christian],
    calendar: FestCalendar.gregorian,
    all: true,
  ),
];

class _Repo implements FestivalsRepository {
  const _Repo(this.all);
  final List<FestEntry> all;
  @override
  Future<List<FestEntry>> loadAll() async => all;
}

void main() {
  final AppLocalizations l10n = AppLocalizationsGu();

  group('the Gujarati year', () {
    test('festivals sort from Kartak to Aso, sud before vad', () {
      final List<String> ids = sortByYear(_all)
          .map((FestEntry e) => e.id)
          .toList();
      expect(ids.first, 'bestu');
      expect(ids.indexOf('shamlaji'), 1);
      expect(ids.indexOf('navratri'), lessThan(ids.indexOf('diwali')));
      expect(ids.indexOf('jaya'), lessThan(ids.indexOf('tarnetar')));
    });

    test(
      'a December day is in Magshar or so, and finds December festivals',
      () {
        expect(roughGujMonth(DateTime(2026, 12, 18)), GujMonth.magshar);
        expect(roughGujMonth(DateTime(2026, 11, 2)), GujMonth.kartak);
        final List<String> now = aroundNow(
          _all,
          DateTime(2026, 12, 18),
        ).map((FestEntry e) => e.id).toList();
        expect(now, containsAll(<String>['rann', 'natal']));
        expect(now, isNot(contains('tarnetar')));
      },
    );

    test('the tithi reads as Gujarati words and digits', () {
      expect(
        tithiText(_all.first.info, l10n, const Locale('gu')),
        'આસો વદ ૧૫ (અમાસ)',
      );
      expect(tithiText(_all[3].info, l10n, const Locale('gu')), 'ભાદરવો સુદ ૪');
      expect(tithiText(_all[6].info, l10n, const Locale('gu')), isNull);
    });

    test('regions, faiths and search', () {
      expect(keptIn(_all[3], Region.saurashtra), isTrue);
      expect(keptIn(_all[3], Region.kutch), isFalse);
      expect(keptIn(_all.first, Region.kutch), isTrue, reason: 'all Gujarat');
      expect(ofFaith(_all, Faith.jain).single.id, 'paryushan');
      expect(_all.first.faiths, <Faith>[Faith.hindu]);
      expect(_all.last.faiths, <Faith>[Faith.christian]);
      expect(festMatches(_all[3], 'તરણેતર'), isTrue);
      expect(festMatches(_all[3], 'રણ ઉત્સવ'), isFalse);
    });

    test('the quiz asks only dated festivals, the answer among 4 months', () {
      final List<MonthQuestion> qs = monthQuiz(_all, math.Random(1));
      expect(qs, hasLength(7));
      for (final MonthQuestion q in qs) {
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4));
        expect(q.options, contains(q.answer));
      }
    });

    test('an event linked to a festival gives its next date', () {
      final FestivalEvent e = FestivalEvent(
        id: 'e1',
        title: const LocalizedText(gu: 'મેળો', en: 'Fair'),
        startDate: DateTime(2027, 9, 4),
        endDate: DateTime(2027, 9, 6),
        culture: const <FeaturedItem>[
          FeaturedItem(
            id: 'tarnetar',
            title: LocalizedText(gu: 'ત', en: 't'),
          ),
        ],
        status: VerificationStatus.verified,
      );
      final Map<String, FestivalEvent> d = nextDates(<FestivalEvent>[
        e,
      ], DateTime(2026, 12, 18));
      expect(d['tarnetar'], same(e));
      expect(nextDates(<FestivalEvent>[e], DateTime(2027, 10, 1)), isEmpty);
    });
  });

  group('the database maps to festivals', () {
    test('fields are read, bad values are dropped', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'festivals',
        'festKind': 'mela',
        'festCalendar': 'lunar',
        'festMonth': 'bhadarvo',
        'festPaksha': 'sud',
        'festTithi': 40,
        'festGregMonths': <int>[8, 13, 9],
        'festFaiths': <String>['hindu', 'nonsense'],
        'festRegions': <String>['saurashtra'],
        'festRituals': <Map<String, String>>[
          <String, String>{'gu': 'પગલું'},
        ],
        'festMotif': 'fair',
      })!;
      final FestivalInfo i = item.festival!;
      expect(i.kind, FestKind.mela);
      expect(i.month, GujMonth.bhadarvo);
      expect(i.paksha, Paksha.sud);
      expect(i.tithi, isNull);
      expect(i.gregMonths, <int>[8, 9]);
      expect(i.faiths, <Faith>[Faith.hindu]);
      expect(i.regions, <Region>[Region.saurashtra]);
      expect(i.rituals.single.gu, 'પગલું');
      expect(i.motif, FestMotif.fair);
      expect(i.ritu, Ritu.varsha);
    });

    test('only festivals get festival details', () {
      final CultureItem item = ContentMappers.culture('x', <String, Object?>{
        'title': <String, String>{'gu': 'નામ'},
        'category': 'crafts',
        'festKind': 'mela',
      })!;
      expect(item.festival, isNull);
    });
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    List<FestEntry>? all,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(400, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          festivalsRepositoryProvider.overrideWithValue(_Repo(all ?? _all)),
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
                path: AppRoutes.festivalListRoute,
                builder: (_, GoRouterState s) => FestivalListScreen(
                  kind: FestKind.values
                      .asNameMap()[s.uri.queryParameters['kind']],
                ),
              ),
              GoRoute(
                path: AppRoutes.festivalQuiz,
                builder: (_, _) => FestivalQuizScreen(random: math.Random(3)),
              ),
              GoRoute(
                path: AppRoutes.events,
                builder: (_, _) => const Text('calendar'),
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

  testWidgets('the page shows the hero, the wheel and the shelves', (
    WidgetTester tester,
  ) async {
    await show(tester, const FestivalsScreen());
    expect(find.text(l10n.festHeroTitle), findsOneWidget);
    expect(find.text(l10n.festYearTitle), findsOneWidget);
    expect(find.text(l10n.festNowTitle), findsOneWidget);
    expect(find.text(l10n.festBigTitle), findsOneWidget);
    expect(find.text(l10n.festFairsTitle), findsOneWidget);
    expect(find.text(l10n.festVratsTitle), findsOneWidget);
    expect(find.text(l10n.festFaithsTitle), findsOneWidget);
    // December is Magshar, with nothing in it: the wheel opens on the next
    // month with festivals, Shravan.
    expect(find.text(l10n.festMonthEmpty), findsNothing);
    expect(find.text('પર્યુષણ'), findsWidgets);
    await tester.tap(find.text(l10n.festMonthMagshar).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.festMonthEmpty), findsOneWidget);
    await tester.tap(find.text(l10n.festMonthKartak).first);
    await tester.pumpAndSettle();
    expect(find.text('બેસતું વર્ષ'), findsWidgets);
    expect(find.text('શામળાજીનો મેળો'), findsWidgets);
    // Fairs narrow by region.
    await tester.ensureVisible(find.text(l10n.regionKutch).first);
    await tester.tap(find.text(l10n.regionKutch).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.festNoMatch), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with nothing published the page says so', (
    WidgetTester tester,
  ) async {
    await show(tester, const FestivalsScreen(), all: const <FestEntry>[]);
    expect(find.text(l10n.festEmptyTitle), findsOneWidget);
    expect(find.text(l10n.festSuggestTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list groups by month and filters', (
    WidgetTester tester,
  ) async {
    await show(tester, const FestivalListScreen());
    expect(find.textContaining(l10n.festMonthKartak), findsWidgets);
    expect(find.text(l10n.festOtherDates), findsOneWidget);
    await tester.tap(find.text(l10n.festKindMela).first);
    await tester.pumpAndSettle();
    expect(find.text('દિવાળી'), findsNothing);
    expect(find.text('તરણેતરનો મેળો'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'કંઈ નહીં');
    await tester.pumpAndSettle();
    expect(find.text(l10n.festNoMatch), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the quiz runs to a score', (WidgetTester tester) async {
    await show(tester, FestivalQuizScreen(random: math.Random(3)));
    for (int i = 0; i < 7; i++) {
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.festQuizNext));
      await tester.pumpAndSettle();
    }
    expect(find.text(l10n.festQuizDone), findsOneWidget);
    expect(find.text(l10n.festQuizAgain), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
