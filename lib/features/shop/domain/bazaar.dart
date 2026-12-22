import '../../../models/local_product_info.dart';
import '../../../models/product_item.dart';
import '../../../models/region.dart';
import '../../local_products/domain/local_products.dart';

enum BazaarSort { relevance, priceLow, priceHigh, name }

/// What the buyer has narrowed the bazaar to.
class BazaarFilter {
  const BazaarFilter({
    this.kind,
    this.craftId,
    this.query = '',
    this.minPrice,
    this.maxPrice,
    this.regions = const <Region>{},
    this.inStockOnly = false,
    this.giOnly = false,
    this.sort = BazaarSort.relevance,
  });

  final LpKind? kind;

  /// One craft (a local-product page), from "See in the Haat bazaar".
  final String? craftId;
  final String query;
  final int? minPrice;
  final int? maxPrice;
  final Set<Region> regions;
  final bool inStockOnly;
  final bool giOnly;
  final BazaarSort sort;

  /// How many filters from the filter sheet are on (not kind, search, sort).
  int get sheetCount =>
      (minPrice != null || maxPrice != null ? 1 : 0) +
      (regions.isNotEmpty ? 1 : 0) +
      (inStockOnly ? 1 : 0) +
      (giOnly ? 1 : 0);

  BazaarFilter copyWith({
    LpKind? kind,
    bool clearKind = false,
    String? craftId,
    bool clearCraft = false,
    String? query,
    int? minPrice,
    int? maxPrice,
    bool clearPrice = false,
    Set<Region>? regions,
    bool? inStockOnly,
    bool? giOnly,
    BazaarSort? sort,
  }) => BazaarFilter(
    kind: clearKind ? null : (kind ?? this.kind),
    craftId: clearCraft ? null : (craftId ?? this.craftId),
    query: query ?? this.query,
    minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
    maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
    regions: regions ?? this.regions,
    inStockOnly: inStockOnly ?? this.inStockOnly,
    giOnly: giOnly ?? this.giOnly,
    sort: sort ?? this.sort,
  );

  /// The same filter with a new price range; null ends are open.
  BazaarFilter withPrice(int? min, int? max) => BazaarFilter(
    kind: kind,
    craftId: craftId,
    query: query,
    minPrice: min,
    maxPrice: max,
    regions: regions,
    inStockOnly: inStockOnly,
    giOnly: giOnly,
    sort: sort,
  );

  /// Only the filter sheet's choices cleared.
  BazaarFilter clearSheet() =>
      BazaarFilter(kind: kind, craftId: craftId, query: query, sort: sort);
}

/// Each item's craft page, when the item names one that is published.
LpEntry? craftOf(ProductItem p, Map<String, LpEntry> crafts) =>
    p.craft == null ? null : crafts[p.craft!.id];

bool matchesQuery(ProductItem p, String query, LpEntry? craft) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final String hay = <String?>[
    p.name.gu,
    p.name.en,
    p.artisan?.title.gu,
    p.artisan?.title.en,
    p.location?.gu,
    p.location?.en,
    p.craftCategory?.gu,
    p.craftCategory?.en,
    p.craft?.title.gu,
    p.craft?.title.en,
    craft?.title.gu,
    craft?.title.en,
  ].whereType<String>().join(' ').toLowerCase();
  return q.split(RegExp(r'\s+')).every(hay.contains);
}

/// The items to show, in order. Only priced items reach the bazaar.
List<ProductItem> applyBazaar(
  List<ProductItem> items,
  BazaarFilter f,
  Map<String, LpEntry> crafts,
) {
  final List<ProductItem> out = <ProductItem>[
    for (final ProductItem p in items)
      if (p.priceInr != null)
        if (_keep(p, f, craftOf(p, crafts))) p,
  ];
  int byName(ProductItem a, ProductItem b) => a.name.gu.compareTo(b.name.gu);
  switch (f.sort) {
    case BazaarSort.relevance:
      // What can be bought now first, then a little at a time.
      out.sort((ProductItem a, ProductItem b) {
        if (a.canBuy != b.canBuy) return a.canBuy ? -1 : 1;
        return byName(a, b);
      });
    case BazaarSort.priceLow:
      out.sort((ProductItem a, ProductItem b) {
        final int c = a.priceInr!.compareTo(b.priceInr!);
        return c != 0 ? c : byName(a, b);
      });
    case BazaarSort.priceHigh:
      out.sort((ProductItem a, ProductItem b) {
        final int c = b.priceInr!.compareTo(a.priceInr!);
        return c != 0 ? c : byName(a, b);
      });
    case BazaarSort.name:
      out.sort(byName);
  }
  return out;
}

bool _keep(ProductItem p, BazaarFilter f, LpEntry? craft) {
  if (f.craftId != null && p.craft?.id != f.craftId) return false;
  if (f.kind != null && craft?.kind != f.kind) return false;
  if (f.minPrice != null && p.priceInr! < f.minPrice!) return false;
  if (f.maxPrice != null && p.priceInr! > f.maxPrice!) return false;
  if (f.regions.isNotEmpty &&
      (craft?.region == null || !f.regions.contains(craft!.region))) {
    return false;
  }
  if (f.inStockOnly && !p.canBuy) return false;
  if (f.giOnly && craft?.info.giNo == null) return false;
  return matchesQuery(p, f.query, craft);
}

/// How many items each craft kind has, for the category rail.
Map<LpKind, int> countByKind(
  List<ProductItem> items,
  Map<String, LpEntry> crafts,
) {
  final Map<LpKind, int> out = <LpKind, int>{};
  for (final ProductItem p in items) {
    final LpKind? k = craftOf(p, crafts)?.kind;
    if (k != null && p.priceInr != null) out[k] = (out[k] ?? 0) + 1;
  }
  return out;
}
