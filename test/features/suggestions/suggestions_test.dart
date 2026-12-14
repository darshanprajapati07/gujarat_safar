import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/core/widgets/gs_detail_scaffold.dart';
import 'package:gujarat_safar/features/auth/application/auth_controller.dart';
import 'package:gujarat_safar/features/profile/application/app_version_provider.dart';
import 'package:gujarat_safar/features/suggestions/application/suggestions_providers.dart';
import 'package:gujarat_safar/features/suggestions/domain/suggestion.dart';
import 'package:gujarat_safar/features/suggestions/presentation/my_suggestions_screen.dart';
import 'package:gujarat_safar/features/suggestions/presentation/suggest_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _User implements User {
  @override
  String get uid => 'u1';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Test data only.
class _Repo implements SuggestionsRepository {
  final List<Map<String, Object?>> sent = <Map<String, Object?>>[];
  List<Suggestion> items = <Suggestion>[];
  final List<String> deleted = <String>[];

  @override
  Future<void> send({
    required String uid,
    required SuggestionKind kind,
    required String text,
    String? source,
    SuggestionTarget? target,
    required String lang,
    String? appVersion,
  }) async => sent.add(<String, Object?>{
    'uid': uid,
    'kind': kind,
    'text': text,
    'source': source,
    'target': target?.toJson(),
    'lang': lang,
    'app': appVersion,
  });

  @override
  Future<List<Suggestion>> mine(String uid) async => items;

  @override
  Future<void> delete(String id) async => deleted.add(id);

  @override
  Future<void> deleteAllMine(String uid) async {}
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required _Repo repo,
  bool signedIn = true,
}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, __) => home),
      GoRoute(
        path: AppRoutes.suggest,
        builder: (_, GoRouterState s) => SuggestScreen(
          target: s.uri.queryParameters['id'] == null
              ? null
              : SuggestionTarget(
                  collection: s.uri.queryParameters['col']!,
                  id: s.uri.queryParameters['id']!,
                  title: s.uri.queryParameters['title'],
                ),
        ),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const Text('LOGIN')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        suggestionsRepositoryProvider.overrideWithValue(repo),
        currentUserProvider.overrideWithValue(signedIn ? _User() : null),
        appVersionProvider.overrideWith((ref) async => '9.9.9'),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('links, parsing and the target sent to the server', () {
    expect(isValidSourceLink(''), isTrue);
    expect(isValidSourceLink('https://example.org/a'), isTrue);
    expect(isValidSourceLink('http://example.org/a'), isFalse);
    expect(isValidSourceLink('example'), isFalse);

    final Suggestion s = Suggestion.tryFrom('x', <String, dynamic>{
      'kind': 'place',
      'text': 'A place to add',
      'status': 'done',
      'reviewNote': 'Added, thanks',
      'createdAt': DateTime(2026, 12, 1),
      'target': <String, Object?>{'col': 'culture', 'id': 'c'},
    })!;
    expect(s.status, SuggestionStatus.done);
    expect(s.target!.id, 'c');
    expect(s.reviewNote, 'Added, thanks');
    expect(
      Suggestion.tryFrom('y', <String, dynamic>{'kind': 'nope', 'text': 't'}),
      isNull,
    );
    expect(Suggestion.statusOf('weird'), SuggestionStatus.newOne);

    final String long = 'ક' * 300;
    expect(
      (SuggestionTarget(
                collection: 'culture',
                id: 'c',
                title: long,
              ).toJson()['title']!
              as String)
          .length,
      200,
    );
    expect(
      AppRoutes.suggestFor(
        const SuggestionTarget(collection: 'culture', id: 'a b', title: 'ટ'),
      ),
      contains('id=a+b'),
    );
  });

  testWidgets('detail pages link to a correction for that page', (
    tester,
  ) async {
    final _Repo repo = _Repo();
    await _pump(
      tester,
      const GSDetailScaffold(
        hero: SizedBox(),
        heroHeight: 100,
        body: SizedBox(height: 50),
        suggestTarget: SuggestionTarget(
          collection: 'culture',
          id: 'c1',
          title: 'ટેસ્ટ',
        ),
      ),
      repo: repo,
    );
    await tester.tap(find.text('આ પાનામાં સુધારો સૂચવો'));
    await tester.pumpAndSettle();
    expect(find.text('સુધારો સૂચવો'), findsOneWidget);
    expect(find.text('વિષય: ટેસ્ટ'), findsOneWidget);

    // Too short, then a bad link: nothing is sent.
    await tester.enterText(find.byType(TextFormField).first, 'ખોટું');
    await tester.enterText(find.byType(TextFormField).last, 'http://x.org');
    await tester.tap(find.text('મોકલો'));
    await tester.pumpAndSettle();
    expect(find.text('ઓછામાં ઓછા 10 અક્ષર લખો.'), findsOneWidget);
    expect(find.text('https:// થી શરૂ થતી લિંક લખો'), findsOneWidget);
    expect(repo.sent, isEmpty);

    await tester.enterText(
      find.byType(TextFormField).first,
      'ખુલવાનો સમય ખોટો લખેલો છે.',
    );
    await tester.enterText(
      find.byType(TextFormField).last,
      'https://example.org/hours',
    );
    await tester.tap(find.text('મોકલો'));
    await tester.pumpAndSettle();
    expect(repo.sent.single['uid'], 'u1');
    expect(repo.sent.single['kind'], SuggestionKind.correction);
    expect(repo.sent.single['target'], <String, Object?>{
      'col': 'culture',
      'id': 'c1',
      'title': 'ટેસ્ટ',
    });
    expect(repo.sent.single['lang'], 'gu');
    expect(repo.sent.single['app'], '9.9.9');
    expect(find.text('આભાર! અમારી ટીમ તમારું સૂચન તપાસશે.'), findsOneWidget);
    expect(find.text('સુધારો સૂચવો'), findsNothing); // back on the page
  });

  testWidgets('new suggestion: pick a kind; guests are asked to sign in', (
    tester,
  ) async {
    final _Repo repo = _Repo();
    await _pump(tester, const SuggestScreen(), repo: repo);
    await tester.tap(find.text('કોઈ કારીગર'));
    await tester.enterText(
      find.byType(TextFormField).first,
      'ભુજ પાસેના એક બાંધણી કારીગર.',
    );
    await tester.tap(find.text('મોકલો'));
    await tester.pumpAndSettle();
    expect(repo.sent.single['kind'], SuggestionKind.artisan);
    expect(repo.sent.single['target'], isNull);
  });

  testWidgets('signed out: no form, a sign-in button', (tester) async {
    await _pump(tester, const SuggestScreen(), repo: _Repo(), signedIn: false);
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.text('સાઇન ઇન'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('my suggestions: status, team note, delete', (tester) async {
    final _Repo repo = _Repo()
      ..items = <Suggestion>[
        Suggestion(
          id: 's1',
          kind: SuggestionKind.correction,
          text: 'સમય ખોટો છે.',
          status: SuggestionStatus.done,
          reviewNote: 'સુધાર્યું',
          target: const SuggestionTarget(
            collection: 'culture',
            id: 'c',
            title: 'ટેસ્ટ',
          ),
          createdAt: DateTime(2026, 12, 1),
        ),
        const Suggestion(
          id: 's2',
          kind: SuggestionKind.place,
          text: 'એક સ્થળ.',
          status: SuggestionStatus.newOne,
        ),
      ];
    await _pump(tester, const MySuggestionsScreen(), repo: repo);
    expect(find.text('એપમાં ઉમેર્યું'), findsOneWidget);
    expect(find.text('તપાસની રાહ'), findsOneWidget);
    expect(find.text('ટીમ તરફથી: સુધાર્યું'), findsOneWidget);
    expect(find.textContaining('ટેસ્ટ'), findsOneWidget);

    await tester.tap(find.byTooltip('કાઢી નાખો').first);
    await tester.pumpAndSettle();
    expect(repo.deleted, <String>['s1']);
  });
}
