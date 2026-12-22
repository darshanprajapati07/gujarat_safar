import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../dev/artisan_detail_preview.dart';
import '../../dev/culture_detail_preview.dart';
import '../../dev/design_system_preview.dart';
import '../../dev/product_detail_preview.dart';
import '../../dev/story_detail_preview.dart';
import '../../dev/video_detail_preview.dart';
import '../../features/artisans/presentation/artisan_detail_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/culture/presentation/culture_detail_screen.dart';
import '../../features/events/presentation/event_detail_screen.dart';
import '../../features/artisans/presentation/artisans_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/trips/presentation/trip_screen.dart';
import '../../features/trips/presentation/trips_screen.dart';
import '../../features/crafts/presentation/crafts_screen.dart';
import '../../features/dance/presentation/dance_practice_screen.dart';
import '../../features/dance/presentation/dance_screen.dart';
import '../../features/food/presentation/cook_screen.dart';
import '../../models/literature_info.dart';
import '../../features/food/presentation/food_screen.dart';
import '../../features/food/presentation/stall_screen.dart';
import '../../features/food/presentation/stalls_screen.dart';
import '../../features/festivals/presentation/festival_list_screen.dart';
import '../../features/heritage/presentation/heritage_list_screen.dart';
import '../../features/heritage/presentation/heritage_quiz_screen.dart';
import '../../features/heritage/presentation/heritage_screen.dart';
import '../../features/local_products/presentation/local_products_list_screen.dart';
import '../../features/local_products/presentation/local_products_quiz_screen.dart';
import '../../features/local_products/presentation/local_products_screen.dart';
import '../../models/heritage_info.dart';
import '../../models/local_product_info.dart';
import '../../models/place_info.dart';
import '../../features/places/presentation/places_list_screen.dart';
import '../../features/places/presentation/places_quiz_screen.dart';
import '../../features/places/presentation/places_screen.dart';
import '../../features/people/presentation/people_list_screens.dart';
import '../../features/people/presentation/people_quiz_screen.dart';
import '../../features/people/presentation/people_screen.dart';
import '../../models/people_info.dart';
import '../../features/festivals/presentation/festival_quiz_screen.dart';
import '../../features/festivals/presentation/festivals_screen.dart';
import '../../models/festival_info.dart';
import '../../features/literature/presentation/literature_list_screen.dart';
import '../../features/literature/presentation/literature_quiz_screen.dart';
import '../../features/literature/presentation/literature_screen.dart';
import '../../features/explore/presentation/category_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/explore/presentation/search_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/journey/presentation/journey_screen.dart';
import '../../features/music/domain/music.dart';
import '../../features/music/presentation/music_lists.dart';
import '../../features/music/presentation/music_player_screen.dart';
import '../../features/music/presentation/music_screen.dart';
import '../../features/music/presentation/music_songs_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/products/presentation/product_detail_screen.dart';
import '../../features/profile/presentation/about_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/privacy_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/regions/presentation/region_screen.dart';
import '../../features/saved/presentation/saved_screen.dart';
import '../../features/shop/presentation/cart_screen.dart';
import '../../features/shop/presentation/checkout_screen.dart';
import '../../features/shop/presentation/orders_screen.dart';
import '../../features/shop/presentation/shop_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/stories/presentation/story_detail_screen.dart';
import '../../features/videos/presentation/video_detail_screen.dart';
import '../../models/culture_category.dart';
import '../../models/region.dart';
import '../theme/app_motion.dart';
import '../widgets/gs_textile_background.dart';
import 'app_routes.dart';
import '../../features/offline/presentation/offline_packs_screen.dart';
import '../../features/passport/presentation/passport_screen.dart';
import '../../features/routes/presentation/route_screen.dart';
import '../../features/suggestions/domain/suggestion.dart';
import '../../features/suggestions/presentation/suggest_screen.dart';
import '../../features/suggestions/presentation/my_suggestions_screen.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const ForgotPasswordScreen()),
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell shell,
        ) => _fadePage(state, AppShell(navigationShell: shell)),
        branches: <StatefulShellBranch>[
          _branch(AppRoutes.home, (_) => const HomeScreen()),
          _branch(
            AppRoutes.explore,
            (_) => const ExploreScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.searchSegment,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, const SearchScreen()),
              ),
              GoRoute(
                path: AppRoutes.musicSegment,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, const MusicScreen()),
                routes: <RouteBase>[
                  _musicPage('songs', (GoRouterState s) {
                    final Map<String, String> q = s.uri.queryParameters;
                    return MusicSongsScreen(
                      search: q['search'] == '1',
                      initial: MusicFilter(
                        type: MusicType.values.asNameMap()[q['type']],
                        region: Region.values.asNameMap()[q['region']],
                        decade: int.tryParse(q['decade'] ?? ''),
                        singerId: q['singer'],
                        sort:
                            MusicSort.values.asNameMap()[q['sort']] ??
                            MusicSort.title,
                      ),
                    );
                  }),
                  _musicPage('singers', (_) => const MusicSingersScreen()),
                  _musicPage('library', (_) => const MusicLibraryScreen()),
                  _musicPage(
                    'singer/:id',
                    (GoRouterState s) =>
                        SingerScreen(id: s.pathParameters['id']!),
                  ),
                  _musicPage(
                    'playlist/:id',
                    (GoRouterState s) =>
                        MusicPlaylistScreen(id: s.pathParameters['id']!),
                  ),
                  _musicPage(
                    'mine/:id',
                    (GoRouterState s) =>
                        MyPlaylistScreen(id: s.pathParameters['id']!),
                  ),
                  _musicPage(
                    'shelf/:name',
                    (GoRouterState s) => MusicShelfScreen(
                      kind:
                          MusicShelfKind.values
                              .asNameMap()[s.pathParameters['name']] ??
                          MusicShelfKind.liked,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.categorySegment,
                redirect: (BuildContext context, GoRouterState state) =>
                    state.pathParameters['category'] ==
                        CultureCategory.folkMusic.name
                    ? AppRoutes.music
                    : CultureCategory.values.asNameMap().containsKey(
                        state.pathParameters['category'],
                      )
                    ? null
                    : AppRoutes.explore,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, switch (CultureCategory.values.byName(
                      state.pathParameters['category']!,
                    )) {
                      CultureCategory.crafts => const CraftsScreen(),
                      CultureCategory.folkDance => const DanceScreen(),
                      CultureCategory.food => const FoodScreen(),
                      CultureCategory.literature => const LiteratureScreen(),
                      CultureCategory.festivals => const FestivalsScreen(),
                      CultureCategory.heritage => const HeritageScreen(),
                      CultureCategory.localProducts =>
                        const LocalProductsScreen(),
                      CultureCategory.places => const PlacesScreen(),
                      CultureCategory.people => const PeopleScreen(),
                      final CultureCategory c => CategoryScreen(category: c),
                    }),
              ),
              GoRoute(
                path: AppRoutes.regionSegment,
                redirect: (BuildContext context, GoRouterState state) =>
                    Region.values.asNameMap().containsKey(
                      state.pathParameters['region'],
                    )
                    ? null
                    : AppRoutes.explore,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(
                      state,
                      RegionScreen(
                        region: Region.values.byName(
                          state.pathParameters['region']!,
                        ),
                      ),
                    ),
              ),
            ],
          ),
          _branch(AppRoutes.journey, (_) => const JourneyScreen()),
          _branch(AppRoutes.saved, (_) => const SavedScreen()),
          _branch(
            AppRoutes.profile,
            (_) => const ProfileScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settingsSegment,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, const SettingsScreen()),
              ),
              GoRoute(
                path: AppRoutes.aboutSegment,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, const AboutScreen()),
              ),
              GoRoute(
                path: AppRoutes.offlineSegment,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, const OfflinePacksScreen()),
              ),
              GoRoute(
                path: AppRoutes.editSegment,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, const EditProfileScreen()),
              ),
              GoRoute(
                path: AppRoutes.privacySegment,
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    _tabSlidePage(state, const PrivacyScreen()),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.musicPlayer,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _risePage(state, const MusicPlayerScreen()),
      ),

      GoRoute(
        path: AppRoutes.dancePracticeRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          DancePracticeScreen(danceId: state.uri.queryParameters['dance']),
        ),
      ),

      GoRoute(
        path: AppRoutes.foodCookRoute,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, CookScreen(foodId: state.pathParameters['id']!)),
      ),

      GoRoute(
        path: AppRoutes.stalls,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const StallsScreen()),
      ),
      GoRoute(
        path: AppRoutes.stallRoute,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, StallScreen(id: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.literatureListRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          LiteratureListScreen(
            kind:
                LitKind.values.asNameMap()[state.pathParameters['kind']] ??
                LitKind.writer,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.festivalListRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          FestivalListScreen(
            kind: FestKind.values
                .asNameMap()[state.uri.queryParameters['kind']],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.heritageListRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          HeritageListScreen(
            kind: HerKind.values.asNameMap()[state.uri.queryParameters['kind']],
            era: HerEra.values.asNameMap()[state.uri.queryParameters['era']],
            focusSearch: state.uri.queryParameters['search'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.placesListRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          PlacesListScreen(
            kind: PlKind.values.asNameMap()[state.uri.queryParameters['kind']],
            badge: PlBadge.values
                .asNameMap()[state.uri.queryParameters['badge']],
            month: switch (int.tryParse(
              state.uri.queryParameters['month'] ?? '',
            )) {
              final int m when m >= 1 && m <= 12 => m,
              _ => null,
            },
            focusSearch: state.uri.queryParameters['search'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.talesListRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          TalesListScreen(
            book: state.uri.queryParameters['book'],
            focusSearch: state.uri.queryParameters['search'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.peopleListRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          PeopleListScreen(
            role: PsRole.values.asNameMap()[state.uri.queryParameters['role']],
            century: int.tryParse(state.uri.queryParameters['century'] ?? ''),
            focusSearch: state.uri.queryParameters['search'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.peopleQuiz,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const PeopleQuizScreen()),
      ),
      GoRoute(
        path: AppRoutes.placesQuiz,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const PlacesQuizScreen()),
      ),
      GoRoute(
        path: AppRoutes.localProductsListRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          LocalProductsListScreen(
            kind: LpKind.values.asNameMap()[state.uri.queryParameters['kind']],
            region: Region.values
                .asNameMap()[state.uri.queryParameters['region']],
            giOnly: state.uri.queryParameters['gi'] == '1',
            focusSearch: state.uri.queryParameters['search'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.localProductsQuiz,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const LocalProductsQuizScreen()),
      ),
      GoRoute(
        path: AppRoutes.heritageQuiz,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const HeritageQuizScreen()),
      ),
      GoRoute(
        path: AppRoutes.festivalQuiz,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const FestivalQuizScreen()),
      ),
      GoRoute(
        path: AppRoutes.literatureQuiz,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const LiteratureQuizScreen()),
      ),

      // Top-level detail routes
      GoRoute(
        path: AppRoutes.artisans,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const ArtisansScreen()),
      ),
      GoRoute(
        path: AppRoutes.suggest,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final Map<String, String> q = state.uri.queryParameters;
          final String? col = q['col'];
          final String? id = q['id'];
          return _slidePage(
            state,
            SuggestScreen(
              target: col == null || id == null
                  ? null
                  : SuggestionTarget(
                      collection: col,
                      id: id,
                      title: q['title'],
                    ),
              initialKind: SuggestionKind.values.asNameMap()[q['kind']],
              initialText: q['text'],
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.shop,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          ShopScreen(craftId: state.uri.queryParameters['craft']),
        ),
      ),
      GoRoute(
        path: AppRoutes.cart,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const CartScreen()),
      ),
      GoRoute(
        path: AppRoutes.checkoutRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          CheckoutScreen(sellerId: state.pathParameters['seller']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.orders,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const OrdersScreen()),
      ),
      GoRoute(
        path: AppRoutes.orderRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          OrderScreen(
            id: state.pathParameters['id']!,
            justPlaced: state.uri.queryParameters['placed'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.mySuggestions,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const MySuggestionsScreen()),
      ),
      GoRoute(
        path: AppRoutes.passport,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const PassportScreen()),
      ),
      GoRoute(
        path: AppRoutes.trips,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const TripsScreen()),
      ),
      GoRoute(
        path: AppRoutes.tripRoute,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, TripScreen(tripId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.routeRoute,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, RouteScreen(id: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.events,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _slidePage(state, const EventsScreen()),
      ),
      GoRoute(
        path: AppRoutes.eventRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          EventDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.cultureRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          CultureDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.artisanRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          ArtisanDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.productRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          ProductDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.storyRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          StoryDetailScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.videoRoute,
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state,
          VideoDetailScreen(id: state.pathParameters['id']!),
        ),
      ),

      // Dev & preview routes
      GoRoute(
        path: AppRoutes.devArtisanPreview,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const ArtisanDetailPreview()),
      ),
      GoRoute(
        path: AppRoutes.devProductPreview,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const ProductDetailPreview()),
      ),
      GoRoute(
        path: AppRoutes.devStoryPreview,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const StoryDetailPreview()),
      ),
      GoRoute(
        path: AppRoutes.devVideoPreview,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const VideoDetailPreview()),
      ),
      GoRoute(
        path: AppRoutes.devCulturePreview,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const CultureDetailPreview()),
      ),
      GoRoute(
        path: AppRoutes.designPreview,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(state, const DesignSystemPreview()),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// One tab. Tabs switch instantly; the shell provides the transition.
StatefulShellBranch _branch(
  String path,
  WidgetBuilder builder, {
  List<RouteBase> routes = const <RouteBase>[],
}) {
  return StatefulShellBranch(
    routes: <RouteBase>[
      GoRoute(
        path: path,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            NoTransitionPage<void>(key: state.pageKey, child: builder(context)),
        routes: routes,
      ),
    ],
  );
}

/// Content pages slide in from the right and slide back out on Back.
///
/// A slide only moves already-painted pages, so it stays smooth at 120 Hz.
/// The cross-fade it replaced had to repaint the whole page off-screen every
/// frame: on a 120 Hz phone most Back frames missed their deadline.
CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.page,
    reverseTransitionDuration: AppMotion.page,
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: AppMotion.curve,
                    reverseCurve: AppMotion.curveIn,
                  ),
                ),
            child: child,
          );
        },
  );
}

/// A page inside a tab (search, a category, a region, settings...). Those
/// pages are see-through so the tab's cloth shows behind them; while one
/// slides, it carries its own cloth so the page below doesn't show through.
CustomTransitionPage<void> _tabSlidePage(GoRouterState state, Widget child) =>
    _slidePage(state, GSTextileBackground(showPattern: true, child: child));

GoRoute _musicPage(String path, Widget Function(GoRouterState state) page) =>
    GoRoute(
      path: path,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          _tabSlidePage(state, page(state)),
    );

/// The music player rises from the mini player and sinks back into it.
CustomTransitionPage<void> _risePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppMotion.page,
      reverseTransitionDuration: AppMotion.page,
      transitionsBuilder: (_, Animation<double> a, _, Widget child) =>
          SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: a,
                    curve: AppMotion.curve,
                    reverseCurve: AppMotion.curveIn,
                  ),
                ),
            child: child,
          ),
    );

/// Cross-fade, for one-way steps (onboarding, sign-in, entering the app).
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.page,
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: AppMotion.curve),
            child: child,
          );
        },
  );
}
