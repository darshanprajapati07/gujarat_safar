import '../../../models/featured_item.dart';
import '../../../models/food_stall.dart';
import '../../../models/localized_text.dart';

abstract interface class StallsRepository {
  Future<List<FoodStall>> loadAll();
  Future<FoodStall?> load(String id);
}

class EmptyStallsRepository implements StallsRepository {
  const EmptyStallsRepository();

  @override
  Future<List<FoodStall>> loadAll() async => const <FoodStall>[];

  @override
  Future<FoodStall?> load(String id) async => null;
}

/// Featured first, then the oldest, then by name.
List<FoodStall> sortStalls(List<FoodStall> stalls) =>
    List<FoodStall>.of(stalls)..sort((FoodStall a, FoodStall b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      final int byAge = (a.since ?? 9999).compareTo(b.since ?? 9999);
      return byAge != 0 ? byAge : a.name.gu.compareTo(b.name.gu);
    });

/// The stalls of each city, the city with the most stalls first. Cities are
/// told apart by their Gujarati name; stalls without one come last.
Map<String?, List<FoodStall>> stallsByCity(List<FoodStall> stalls) {
  final Map<String?, List<FoodStall>> by = <String?, List<FoodStall>>{};
  for (final FoodStall s in stalls) {
    (by[s.city?.gu] ??= <FoodStall>[]).add(s);
  }
  final List<String?> cities = by.keys.toList()
    ..sort((String? a, String? b) {
      if (a == null || b == null) return a == b ? 0 : (a == null ? 1 : -1);
      final int bySize = by[b]!.length.compareTo(by[a]!.length);
      return bySize != 0 ? bySize : a.compareTo(b);
    });
  return <String?, List<FoodStall>>{for (final String? c in cities) c: by[c]!};
}

/// What the list of stalls is narrowed to.
class StallFilter {
  const StallFilter({this.city, this.dishId, this.words = ''});

  /// A city's Gujarati name.
  final String? city;
  final String? dishId;
  final String words;

  bool get isEmpty => city == null && dishId == null && words.trim().isEmpty;

  StallFilter copyWith({
    String? Function()? city,
    String? Function()? dishId,
    String? words,
  }) => StallFilter(
    city: city == null ? this.city : city(),
    dishId: dishId == null ? this.dishId : dishId(),
    words: words ?? this.words,
  );

  bool matches(FoodStall s) {
    if (city != null && s.city?.gu != city) return false;
    if (dishId != null && !s.dishes.any((FeaturedItem d) => d.id == dishId)) {
      return false;
    }
    final Iterable<String> find = words
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty);
    if (find.isEmpty) return true;
    final String all =
        <LocalizedText?>[
              s.name,
              s.city,
              s.famousFor,
              s.address,
              s.founder,
              s.runBy,
              for (final FeaturedItem d in s.dishes) d.title,
            ].nonNulls
            .map((LocalizedText t) => '${t.gu} ${t.en ?? ''}')
            .join(' ')
            .toLowerCase();
    return find.every(all.contains);
  }
}
