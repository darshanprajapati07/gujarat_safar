import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';

/// A published craft, with the list-only details the culture page doesn't
/// need (whether the team features it, its small photo).
class Craft {
  const Craft({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  String? get image => thumbUrl ?? item.imageUrl;
  int get makerCount => item.makers.length;
}

/// The crafts' own tags, most used first: what the filter chips offer.
List<LocalizedText> craftTags(List<Craft> crafts, {int max = 8}) {
  final Map<String, (LocalizedText, int)> seen =
      <String, (LocalizedText, int)>{};
  for (final Craft c in crafts) {
    for (final LocalizedText t in c.item.tags) {
      final (LocalizedText, int)? old = seen[t.gu];
      seen[t.gu] = (t, (old?.$2 ?? 0) + 1);
    }
  }
  final List<(LocalizedText, int)> list = seen.values.toList()
    ..sort(((LocalizedText, int) a, (LocalizedText, int) b) {
      final int byCount = b.$2.compareTo(a.$2);
      return byCount != 0 ? byCount : a.$1.gu.compareTo(b.$1.gu);
    });
  return <LocalizedText>[
    for (final (LocalizedText, int) e in list.take(max)) e.$1,
  ];
}

/// Featured first, then by Gujarati name.
List<Craft> sortCrafts(List<Craft> crafts) =>
    List<Craft>.of(crafts)..sort((Craft a, Craft b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      return a.title.gu.compareTo(b.title.gu);
    });

abstract interface class CraftsRepository {
  Future<List<Craft>> loadAll();
}

class EmptyCraftsRepository implements CraftsRepository {
  const EmptyCraftsRepository();
  @override
  Future<List<Craft>> loadAll() async => const <Craft>[];
}
