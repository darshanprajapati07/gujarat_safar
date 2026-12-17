import '../../../models/culture_item.dart';
import '../../../models/food_info.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/watch_video.dart';

/// A published dish, with the list-only details the culture page doesn't
/// need (whether the team features it, its small photo).
class Food {
  const Food({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  FoodInfo get info => item.food ?? const FoodInfo();
  String? get image => thumbUrl ?? item.imageUrl;
  WatchVideo? get video => item.watchVideos.firstOrNull;
  bool get hasVideo => video != null || item.videoUrl != null;
  bool get canCook => info.cookSteps.isNotEmpty;
  bool get hasFullRecipe => info.fullRecipe;
}

/// Featured first, then in the order a meal is written down, then by name.
List<Food> sortFoods(List<Food> foods) =>
    List<Food>.of(foods)..sort((Food a, Food b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      int rank(Food f) => f.info.type?.index ?? FoodType.values.length;
      final int byType = rank(a).compareTo(rank(b));
      return byType != 0 ? byType : a.title.gu.compareTo(b.title.gu);
    });

/// Gujarat's three seasons of the kitchen. The sources speak of winter,
/// summer and monsoon food, not of exact dates.
FoodSeason seasonOf(DateTime day) => switch (day.month) {
  11 || 12 || 1 || 2 => FoodSeason.winter,
  >= 3 && <= 6 => FoodSeason.summer,
  _ => FoodSeason.monsoon,
};

/// What the list is narrowed to. Every choice combines.
class FoodFilter {
  const FoodFilter({
    this.type,
    this.region,
    this.taste,
    this.season,
    this.canCook = false,
    this.vegOnly = false,
    this.words = '',
  });

  final FoodType? type;
  final Region? region;
  final FoodTaste? taste;
  final FoodSeason? season;
  final bool canCook;
  final bool vegOnly;

  /// Every word must be found in the dish: its name, place, ingredients,
  /// what it is eaten with, or when.
  final String words;

  bool get isEmpty =>
      type == null &&
      region == null &&
      taste == null &&
      season == null &&
      !canCook &&
      !vegOnly &&
      words.trim().isEmpty;

  FoodFilter copyWith({
    FoodType? Function()? type,
    Region? Function()? region,
    FoodTaste? Function()? taste,
    FoodSeason? Function()? season,
    bool? canCook,
    bool? vegOnly,
    String? words,
  }) => FoodFilter(
    type: type == null ? this.type : type(),
    region: region == null ? this.region : region(),
    taste: taste == null ? this.taste : taste(),
    season: season == null ? this.season : season(),
    canCook: canCook ?? this.canCook,
    vegOnly: vegOnly ?? this.vegOnly,
    words: words ?? this.words,
  );

  bool matches(Food f) {
    if (type != null && f.info.type != type) return false;
    if (region != null && f.info.region != region) return false;
    if (taste != null && !f.info.tastes.contains(taste)) return false;
    if (season != null && f.info.season != season) return false;
    if (canCook && !f.canCook) return false;
    if (vegOnly && f.info.diet != FoodDiet.veg) return false;
    final Iterable<String> find = words
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty);
    if (find.isEmpty) return true;
    final String all = _textOf(f);
    return find.every(all.contains);
  }

  static String _textOf(Food f) =>
      <LocalizedText?>[
            f.title,
            f.item.location,
            f.info.otherNames,
            f.info.whenEaten,
            ...f.item.tags,
            ...f.info.ingredients.map((Ingredient i) => i.name),
            ...f.info.servedWith,
          ].nonNulls
          .map((LocalizedText t) => '${t.gu} ${t.en ?? ''}')
          .join(' ')
          .toLowerCase();
}

/// The dishes of each part of the meal, in order; those without one last.
Map<FoodType?, List<Food>> groupFoods(List<Food> foods) =>
    <FoodType?, List<Food>>{
      for (final FoodType? t in <FoodType?>[...FoodType.values, null])
        if (<Food>[
              for (final Food f in foods)
                if (f.info.type == t) f,
            ]
            case final List<Food> list when list.isNotEmpty)
          t: list,
    };

abstract interface class FoodsRepository {
  Future<List<Food>> loadAll();
}

class EmptyFoodsRepository implements FoodsRepository {
  const EmptyFoodsRepository();

  @override
  Future<List<Food>> loadAll() async => const <Food>[];
}
