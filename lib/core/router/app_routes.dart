import '../../models/culture_category.dart';
import '../../models/featured_item.dart';
import '../../models/featured_kind.dart';
import '../../models/region.dart';
import '../../features/suggestions/domain/suggestion.dart';
import '../../models/festival_info.dart';
import '../../models/heritage_info.dart';
import '../../models/local_product_info.dart';
import '../../models/place_info.dart';
import '../../models/people_info.dart';
import '../../models/literature_info.dart';

/// Route paths. Add new screens here, never as string literals in widgets.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';

  // Auth pages
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Shell tabs
  static const String home = '/home';
  static const String explore = '/explore';
  static const String journey = '/journey';
  static const String saved = '/saved';
  static const String profile = '/profile';

  // Explore sub-pages
  static const String searchSegment = 'search';
  static const String categorySegment = 'category/:category';
  static const String regionSegment = 'region/:region';

  static const String exploreSearch = '$explore/$searchSegment';
  static String exploreCategory(CultureCategory category) =>
      category == CultureCategory.folkMusic
      ? music
      : '$explore/category/${category.name}';

  // Music: pages inside Explore, so the mini player stays in view, and the
  // full player above everything.
  static const String musicSegment = 'music';
  static const String music = '$explore/$musicSegment';
  static const String musicPlayer = '/music-player';

  /// Taal practice, starting with one dance's own taal if [danceId] is given.
  static const String dancePracticeRoute = '/dance-practice';
  static String dancePractice([String? danceId]) => Uri(
    path: dancePracticeRoute,
    queryParameters: danceId == null
        ? null
        : <String, String>{'dance': danceId},
  ).toString();

  /// Cooking one dish step by step.
  static const String foodCookRoute = '/cook/:id';
  static String foodCook(String id) => '/cook/${Uri.encodeComponent(id)}';

  // Famous food stalls, all and one
  static const String stalls = '/stalls';
  static const String stallRoute = '/stalls/:id';
  static String stallItem(String id) => '/stalls/${Uri.encodeComponent(id)}';

  // Literature: every writer or work, and the "who wrote it?" quiz.
  static const String literatureListRoute = '/literature/list/:kind';
  static String literatureList(LitKind kind) => '/literature/list/${kind.name}';
  static const String literatureQuiz = '/literature/quiz';

  // Festivals: every one (optionally of one kind), and the month quiz.
  static const String festivalListRoute = '/festivals/list';
  static String festivalList({FestKind? kind}) => Uri(
    path: festivalListRoute,
    queryParameters: kind == null ? null : <String, String>{'kind': kind.name},
  ).toString();
  static const String festivalQuiz = '/festivals/quiz';

  // Heritage: every site (optionally of one kind or age, or with search
  // open), and the "where is it?" quiz.
  static const String heritageListRoute = '/heritage/list';
  static String heritageList({
    HerKind? kind,
    HerEra? era,
    bool search = false,
  }) => Uri(
    path: heritageListRoute,
    queryParameters: <String, String>{
      'kind': ?kind?.name,
      'era': ?era?.name,
      if (search) 'search': '1',
    }.nullIfEmpty,
  ).toString();
  static const String heritageQuiz = '/heritage/quiz';

  // Local products: every product (optionally of one kind or region, GI
  // only, or with search open), and the "where is it from?" quiz.
  static const String localProductsListRoute = '/products/list';
  static String localProductsList({
    LpKind? kind,
    Region? region,
    bool giOnly = false,
    bool search = false,
  }) => Uri(
    path: localProductsListRoute,
    queryParameters: <String, String>{
      'kind': ?kind?.name,
      'region': ?region?.name,
      if (giOnly) 'gi': '1',
      if (search) 'search': '1',
    }.nullIfEmpty,
  ).toString();
  static const String localProductsQuiz = '/products/quiz';

  // Places: every place (optionally of one kind, with a badge, good in a
  // month, or with search open), and the "which district?" quiz.
  static const String placesListRoute = '/places/list';
  static String placesList({
    PlKind? kind,
    PlBadge? badge,
    int? month,
    bool search = false,
  }) => Uri(
    path: placesListRoute,
    queryParameters: <String, String>{
      'kind': ?kind?.name,
      'badge': ?badge?.name,
      'month': ?month?.toString(),
      if (search) 'search': '1',
    }.nullIfEmpty,
  ).toString();
  static const String placesQuiz = '/places/quiz';

  // People & stories: every tale (optionally of one book, or with search
  // open), every person (of a role or a century), and the "Who am I?" quiz.
  static const String talesListRoute = '/tales/list';
  static String talesList({String? book, bool search = false}) => Uri(
    path: talesListRoute,
    queryParameters: <String, String>{
      'book': ?book,
      if (search) 'search': '1',
    }.nullIfEmpty,
  ).toString();
  static const String peopleListRoute = '/people/list';
  static String peopleList({PsRole? role, int? century, bool search = false}) =>
      Uri(
        path: peopleListRoute,
        queryParameters: <String, String>{
          'role': ?role?.name,
          'century': ?century?.toString(),
          if (search) 'search': '1',
        }.nullIfEmpty,
      ).toString();
  static const String peopleQuiz = '/people/quiz';

  static const String musicSingers = '$music/singers';
  static const String musicLibrary = '$music/library';
  static String musicSinger(String id) =>
      '$music/singer/${Uri.encodeComponent(id)}';
  static String musicPlaylist(String id) =>
      '$music/playlist/${Uri.encodeComponent(id)}';
  static String musicMyPlaylist(String id) =>
      '$music/mine/${Uri.encodeComponent(id)}';

  /// "liked", "recent" or "downloads".
  static String musicShelf(String name) => '$music/shelf/$name';

  /// Every song, narrowed by any of these.
  static String musicSongs({
    String? type,
    String? region,
    String? decade,
    String? singer,
    String? sort,
    bool search = false,
  }) {
    final Map<String, String> q = <String, String>{
      'type': ?type,
      'region': ?region,
      'decade': ?decade,
      'singer': ?singer,
      'sort': ?sort,
      if (search) 'search': '1',
    };
    return Uri(
      path: '$music/songs',
      queryParameters: q.isEmpty ? null : q,
    ).toString();
  }

  static String exploreRegion(Region region) =>
      '$explore/region/${region.name}';

  // Culture detail
  static const String cultureRoute = '/culture/:id';
  static String cultureItem(String id) => '/culture/${Uri.encodeComponent(id)}';

  // Festival calendar and one event
  static const String events = '/events';
  static const String eventRoute = '/events/:id';
  static String eventItem(String id) => '/events/${Uri.encodeComponent(id)}';

  // Artisan directory.
  static const String artisans = '/artisans';

  // Trip planner.
  static const String passport = '/passport';
  static const String suggest = '/suggest';
  static const String mySuggestions = '/suggestions';

  /// A correction to one page: the target travels in the query, so it
  /// survives the app being restored.
  static String suggestFor(SuggestionTarget t) => Uri(
    path: suggest,
    queryParameters: <String, String>{
      'col': t.collection,
      'id': t.id,
      if (t.title != null) 'title': t.title!,
    },
  ).toString();
  static const String trips = '/trips';

  /// The suggestion form with [kind] already picked.
  static String suggestKind(SuggestionKind kind, {String? text}) => Uri(
    path: suggest,
    queryParameters: <String, String>{
      'kind': kind.name,
      if (text != null) 'text': text,
    },
  ).toString();
  static const String routeRoute = '/routes/:id';
  static String routeItem(String id) => '/routes/${Uri.encodeComponent(id)}';
  static const String tripRoute = '/trips/:id';
  static String tripItem(String id) => '/trips/${Uri.encodeComponent(id)}';

  // Artisan detail
  static const String artisanRoute = '/artisan/:id';
  static String artisanItem(String id) => '/artisan/${Uri.encodeComponent(id)}';

  // Shop: the bazaar, the cart, checkout (one maker at a time), orders.
  static const String shop = '/shop';

  /// The Haat bazaar opened on one craft's items.
  static String shopForCraft(String craftId) =>
      '$shop?craft=${Uri.encodeQueryComponent(craftId)}';
  static const String cart = '/cart';
  static const String checkoutRoute = '/checkout/:seller';
  static String checkout(String sellerId) =>
      '/checkout/${Uri.encodeComponent(sellerId)}';
  static const String orders = '/orders';
  static const String orderRoute = '/orders/:id';
  static String orderItem(String id, {bool placed = false}) => Uri(
    path: '/orders/${Uri.encodeComponent(id)}',
    queryParameters: placed ? <String, String>{'placed': '1'} : null,
  ).toString();

  // Product detail
  static const String productRoute = '/product/:id';
  static String productItem(String id) => '/product/${Uri.encodeComponent(id)}';

  // Story detail
  static const String storyRoute = '/story/:id';
  static String storyItem(String id) => '/story/${Uri.encodeComponent(id)}';

  // Video detail
  static const String videoRoute = '/video/:id';
  static String videoItem(String id) => '/video/${Uri.encodeComponent(id)}';

  static String? featuredItem(FeaturedItem item) => switch (item.kind) {
    FeaturedKind.culture => cultureItem(item.id),
    FeaturedKind.artisan => artisanItem(item.id),
    FeaturedKind.product => productItem(item.id),
    FeaturedKind.story => storyItem(item.id),
    FeaturedKind.video => videoItem(item.id),
    _ => null,
  };

  // Profile sub-pages (declared relative to `profile`).
  static const String settingsSegment = 'settings';
  static const String aboutSegment = 'about';
  static const String privacySegment = 'privacy';
  static const String profileSettings = '$profile/$settingsSegment';
  static const String profileAbout = '$profile/$aboutSegment';
  static const String profilePrivacy = '$profile/$privacySegment';
  static const String offlineSegment = 'offline';
  static const String editSegment = 'edit';
  static const String profileEdit = '$profile/$editSegment';
  static const String profileOffline = '$profile/$offlineSegment';

  // Dev & Preview routes
  static const String designPreview = '/design-preview';
  static const String devCulturePreview = '/dev/culture-preview';
  static const String devArtisanPreview = '/dev/artisan-preview';
  static const String devProductPreview = '/dev/product-preview';
  static const String devStoryPreview = '/dev/story-preview';
  static const String devVideoPreview = '/dev/video-preview';
}

extension on Map<String, String> {
  Map<String, String>? get nullIfEmpty => isEmpty ? null : this;
}
