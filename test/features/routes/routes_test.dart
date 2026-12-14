import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/router/app_routes.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/routes/application/routes_providers.dart';
import 'package:gujarat_safar/features/routes/domain/routes_repository.dart';
import 'package:gujarat_safar/features/routes/presentation/route_card.dart';
import 'package:gujarat_safar/features/routes/presentation/route_screen.dart';
import 'package:gujarat_safar/features/trips/application/trips_controller.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/trip.dart';
import 'package:gujarat_safar/models/trip_route.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: nothing here describes a real place or route.
Map<String, Object?> _stop(String id, String kind, {bool place = false}) =>
    <String, Object?>{
      'id': id,
      'kind': kind,
      'title': <String, String>{'gu': 'સ્થળ $id'},
      if (place) 'isPlace': true,
    };

final Map<String, dynamic> _doc = <String, dynamic>{
  'status': 'verified',
  'title': <String, String>{'gu': 'ટેસ્ટ માર્ગ', 'en': 'Test route'},
  'region': 'kutch',
  'summary': <String, String>{'gu': 'બે દિવસનો ટેસ્ટ માર્ગ.'},
  'bestTime': <String, String>{'gu': 'શિયાળો'},
  'day1': <Object?>[_stop('a', 'culture', place: true), _stop('b', 'artisan')],
  'day3': <Object?>[_stop('c', 'culture'), _stop('x', 'story')],
};

class _Repo implements RoutesRepository {
  const _Repo(this.routes);
  final List<TripRoute> routes;
  @override
  Future<List<TripRoute>> loadAll() async => routes;
  @override
  Future<TripRoute?> load(String id) async =>
      routes.where((TripRoute r) => r.id == id).firstOrNull;
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  Widget home,
  List<TripRoute> routes,
) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences p = await SharedPreferences.getInstance();
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: home),
      ),
      GoRoute(
        path: AppRoutes.routeRoute,
        builder: (_, GoRouterState s) =>
            RouteScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.tripRoute,
        builder: (_, GoRouterState s) => Text('TRIP ${s.pathParameters['id']}'),
      ),
      GoRoute(path: '/culture/:id', builder: (_, _) => const Text('CULTURE')),
      GoRoute(path: '/artisan/:id', builder: (_, _) => const Text('ARTISAN')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(p),
        routesRepositoryProvider.overrideWithValue(_Repo(routes)),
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
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

void main() {
  test('a route keeps its days in order and only known stops', () {
    final TripRoute r = ContentMappers.route('r1', _doc)!;
    expect(r.region, Region.kutch);
    expect(r.days.length, 2); // day 2 is empty and dropped
    expect(r.days[0].map((RouteStop s) => s.item.id), <String>['a', 'b']);
    expect(r.days[0][0].isPlace, isTrue);
    expect(r.days[1].map((RouteStop s) => s.item.id), <String>['c']);
    expect(r.stopCount, 3);

    // Without a region or any stops it isn't shown at all.
    expect(
      ContentMappers.route('r2', <String, dynamic>{..._doc}..remove('region')),
      isNull,
    );
    expect(
      ContentMappers.route(
        'r3',
        <String, dynamic>{..._doc}
          ..remove('day1')
          ..remove('day3'),
      ),
      isNull,
    );

    // Copying keeps the days and stop kinds.
    final List<List<TripStop>> days = routeTripDays(r);
    expect(days[0][1].kind, TripStopKind.artisan);
    expect(days[0][0].isPlace, isTrue);
  });

  testWidgets('no routes: the shelf stays hidden', (tester) async {
    await _pump(
      tester,
      const RoutesShelf(region: Region.kutch),
      const <TripRoute>[],
    );
    expect(find.text('તૈયાર યાત્રા માર્ગ'), findsNothing);
    expect(find.byType(RouteCard), findsNothing);
  });

  testWidgets('region shelf → route page → copy into my trips', (tester) async {
    final TripRoute r = ContentMappers.route('r1', _doc)!;
    final TripRoute other = TripRoute(
      id: 'r9',
      title: r.title,
      region: Region.saurashtra,
      days: r.days,
    );
    final ProviderContainer c = await _pump(
      tester,
      const RoutesShelf(region: Region.kutch),
      <TripRoute>[r, other],
    );
    expect(find.byType(RouteCard), findsOneWidget); // only Kutch's
    expect(find.textContaining('2 દિવસ · 3 સ્થળ'), findsOneWidget);

    await tester.tap(find.byType(RouteCard));
    await tester.pumpAndSettle();
    expect(find.text('દિવસ 1'), findsOneWidget);
    expect(find.text('દિવસ 2'), findsOneWidget);
    expect(find.text('શિયાળો'), findsOneWidget);
    expect(find.text('સ્થળ a'), findsOneWidget);

    await tester.tap(find.text('મારી યાત્રામાં ઉમેરો'));
    await tester.pumpAndSettle();
    final List<Trip> trips = c.read(tripsProvider);
    expect(trips.single.title, 'ટેસ્ટ માર્ગ');
    expect(trips.single.days.length, 2);
    expect(trips.single.days[0].map((TripStop s) => s.id), <String>['a', 'b']);
    expect(find.textContaining('તમારી યાત્રાઓમાં ઉમેર્યો'), findsOneWidget);

    await tester.tap(find.text('જુઓ'));
    await tester.pumpAndSettle();
    expect(find.text('TRIP ${trips.single.id}'), findsOneWidget);
  });

  testWidgets('a stop opens its page', (tester) async {
    final TripRoute r = ContentMappers.route('r1', _doc)!;
    await _pump(tester, const RoutesShelf(), <TripRoute>[r]);
    await tester.tap(find.byType(RouteCard));
    await tester.pumpAndSettle();
    await tester.tap(find.text('સ્થળ b'));
    await tester.pumpAndSettle();
    expect(find.text('ARTISAN'), findsOneWidget);
  });
}
