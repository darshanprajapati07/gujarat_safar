import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    SuggestionDetails details = const SuggestionDetails(),
    required String lang,
    String? appVersion,
  }) async => sent.add(<String, Object?>{
    'details': details.toJson(),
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
      GoRoute(
        path: AppRoutes.mySuggestions,
        builder: (_, __) => const MySuggestionsScreen(),
      ),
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

/// The phone's back button.
Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
    (_) {},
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
    // A correction has no kind tiles or name field.
    expect(find.byKey(const ValueKey<String>('suggest-name')), findsNothing);

    final Finder text = find.byKey(const ValueKey<String>('suggest-text'));
    final Finder link = find.byKey(const ValueKey<String>('suggest-source'));
    final Finder send = find.text('મોકલો');

    // Too short, then a bad link: nothing is sent.
    await tester.enterText(text, 'ખોટું');
    await tester.enterText(link, 'http://x.org');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('ઓછામાં ઓછા 10 અક્ષર લખો.'), findsOneWidget);
    expect(find.text('https:// થી શરૂ થતી લિંક લખો'), findsOneWidget);
    expect(repo.sent, isEmpty);

    await tester.ensureVisible(find.text('સમય કે વિગત બદલાઈ'));
    await tester.tap(find.text('સમય કે વિગત બદલાઈ'));
    await tester.enterText(text, 'ખુલવાનો સમય ખોટો લખેલો છે.');
    await tester.enterText(link, 'https://example.org/hours');
    await tester.ensureVisible(find.text('ઓનલાઈન સ્રોત'));
    await tester.tap(find.text('ઓનલાઈન સ્રોત'));
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(repo.sent.single['uid'], 'u1');
    expect(repo.sent.single['kind'], SuggestionKind.correction);
    expect(repo.sent.single['target'], <String, Object?>{
      'col': 'culture',
      'id': 'c1',
      'title': 'ટેસ્ટ',
    });
    expect(repo.sent.single['details'], <String, Object?>{
      'issue': 'changed',
      'basis': 'online',
    });
    expect(repo.sent.single['lang'], 'gu');
    expect(repo.sent.single['app'], '9.9.9');

    // A thank-you, with a way to the list and back to the page.
    expect(find.text('આભાર!'), findsOneWidget);
    expect(find.text('બીજું સૂચન મોકલો'), findsNothing);
    await tester.tap(find.text('પાછા જાઓ'));
    await tester.pumpAndSettle();
    expect(find.text('આ પાનામાં સુધારો સૂચવો'), findsOneWidget);
  });

  testWidgets('leaving with unsent text asks first', (tester) async {
    final _Repo repo = _Repo();
    await _pump(
      tester,
      Builder(
        builder: (BuildContext c) => TextButton(
          onPressed: () => c.push(AppRoutes.suggest),
          child: const Text('OPEN'),
        ),
      ),
      repo: repo,
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('suggest-name')),
      'ટેસ્ટ વાવ',
    );
    await tester.pump();
    await _systemBack(tester);
    expect(find.text('સૂચન છોડી દેવું?'), findsOneWidget);
    await tester.tap(find.text('લખતા રહો'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ વાવ'), findsOneWidget);
    await _systemBack(tester);
    await tester.tap(find.text('છોડી દો'));
    await tester.pumpAndSettle();
    expect(find.text('OPEN'), findsOneWidget);
  });

  testWidgets('new suggestion: kind, name, region, place, then thanks', (
    tester,
  ) async {
    final _Repo repo = _Repo();
    await _pump(tester, const SuggestScreen(), repo: repo);
    expect(find.text('તમારું ગુજરાત, અમારી સાથે વહેંચો'), findsOneWidget);
    await tester.tap(find.text('કોઈ કારીગર'));
    await tester.pumpAndSettle();
    // The tips follow the kind.
    expect(find.textContaining('તેમનો ફોન નંબર ન લખો'), findsOneWidget);

    final Finder send = find.text('મોકલો');
    await tester.enterText(
      find.byKey(const ValueKey<String>('suggest-text')),
      'બાંધણીનું કામ કરતા એક કારીગર.',
    );
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('નામ લખો'), findsOneWidget); // the name is needed
    expect(repo.sent, isEmpty);

    final Finder name = find.byKey(const ValueKey<String>('suggest-name'));
    await tester.ensureVisible(name);
    await tester.enterText(name, 'ટેસ્ટ કારીગર');
    await tester.ensureVisible(find.text('કચ્છ'));
    await tester.tap(find.text('કચ્છ'));
    await tester.enterText(
      find.byKey(const ValueKey<String>('suggest-place')),
      'ટેસ્ટ ગામ',
    );
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(repo.sent.single['kind'], SuggestionKind.artisan);
    expect(repo.sent.single['target'], isNull);
    expect(repo.sent.single['details'], <String, Object?>{
      'name': 'ટેસ્ટ કારીગર',
      'region': 'kutch',
      'place': 'ટેસ્ટ ગામ',
    });

    // Thanks; "send another" starts a fresh form.
    expect(find.text('આભાર!'), findsOneWidget);
    await tester.tap(find.text('બીજું સૂચન મોકલો'));
    await tester.pumpAndSettle();
    expect(find.text('ટેસ્ટ કારીગર'), findsNothing);
    expect(find.byKey(const ValueKey<String>('suggest-name')), findsOneWidget);
  });

  testWidgets('"other" ideas need no name or region', (tester) async {
    final _Repo repo = _Repo();
    await _pump(tester, const SuggestScreen(), repo: repo);
    await tester.tap(find.text('બીજું કંઈ'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('suggest-name')), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey<String>('suggest-text')),
      'એપમાં ઑડિયો નકશો હોય તો સારું.',
    );
    await tester.ensureVisible(find.text('મોકલો'));
    await tester.tap(find.text('મોકલો'));
    await tester.pumpAndSettle();
    expect(repo.sent.single['kind'], SuggestionKind.other);
    expect(repo.sent.single['details'], isEmpty);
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
          details: SuggestionDetails(name: 'ટેસ્ટ વાવ', region: 'kutch'),
        ),
      ];
    await _pump(tester, const MySuggestionsScreen(), repo: repo);
    expect(find.text('એપમાં ઉમેર્યું'), findsOneWidget);
    expect(find.text('તપાસની રાહ'), findsOneWidget);
    expect(find.text('ટીમ તરફથી'), findsOneWidget);
    expect(find.text('સુધાર્યું'), findsOneWidget);
    expect(find.text('ટેસ્ટ'), findsOneWidget); // the page a fix was for
    expect(find.text('ટેસ્ટ વાવ'), findsOneWidget); // the suggested name
    expect(find.textContaining('કચ્છ'), findsOneWidget);
    expect(find.text('2 સૂચન · 1 એપમાં ઉમેર્યાં'), findsOneWidget);

    // Deleting asks first; cancel keeps it.
    await tester.tap(find.byTooltip('કાઢી નાખો').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('રદ કરો'));
    await tester.pumpAndSettle();
    expect(repo.deleted, isEmpty);
    await tester.tap(find.byTooltip('કાઢી નાખો').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'કાઢી નાખો'));
    await tester.pumpAndSettle();
    expect(repo.deleted, <String>['s1']);
  });

  testWidgets('my suggestions: empty list invites a first one', (tester) async {
    await _pump(tester, const MySuggestionsScreen(), repo: _Repo());
    expect(find.text('પહેલું સૂચન મોકલો'), findsOneWidget);
  });
}
