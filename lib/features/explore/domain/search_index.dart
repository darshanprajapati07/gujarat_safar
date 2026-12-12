import 'dart:math' as math;

import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';

/// Which kinds of result to show.
enum SearchFilter { all, places, culture, artisans, products, stories }

/// One searchable item: its card plus all of its words, in both languages.
class SearchEntry {
  SearchEntry({
    required this.item,
    required Iterable<String?> texts,
    this.isPlace = false,
  }) : titleWords = SearchIndex.words(
         '${item.title.gu} ${item.title.en ?? ''}',
       ),
       allWords = SearchIndex.words(
         <String?>[
           item.title.gu,
           item.title.en,
           item.subtitle?.gu,
           item.subtitle?.en,
           ...texts,
         ].whereType<String>().join(' '),
       );

  final FeaturedItem item;
  final bool isPlace;
  final List<String> titleWords;
  final List<String> allWords;

  bool passes(SearchFilter filter) => switch (filter) {
    SearchFilter.all => true,
    SearchFilter.places => isPlace || item.kind == FeaturedKind.place,
    SearchFilter.culture => item.kind == FeaturedKind.culture && !isPlace,
    SearchFilter.artisans => item.kind == FeaturedKind.artisan,
    SearchFilter.products => item.kind == FeaturedKind.product,
    SearchFilter.stories =>
      item.kind == FeaturedKind.story || item.kind == FeaturedKind.video,
  };
}

/// Searches verified content on the phone: every typed word must match the
/// start of some word (Gujarati or English), with one typo allowed in
/// longer words. Title matches rank first.
class SearchIndex {
  const SearchIndex(this.entries);

  final List<SearchEntry> entries;

  static final RegExp _separators = RegExp(
    r'[\s,.;:!?()\[\]{}"“”‘’/\\|_\-–—·•]+',
  );

  /// Lowercase words, without zero-width joiners or punctuation.
  static List<String> words(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[\u200b-\u200d\ufeff]'), '')
      .split(_separators)
      .where((String w) => w.isNotEmpty)
      .toList();

  List<SearchEntry> search(
    String query, {
    SearchFilter filter = SearchFilter.all,
  }) {
    final List<String> q = words(query);
    if (q.isEmpty) return const <SearchEntry>[];
    final List<(SearchEntry, int)> scored = <(SearchEntry, int)>[];
    for (final SearchEntry e in entries) {
      if (!e.passes(filter)) continue;
      int total = 0;
      for (final String word in q) {
        final int s = _score(word, e);
        if (s == 0) {
          total = 0;
          break;
        }
        total += s;
      }
      if (total > 0) scored.add((e, total));
    }
    scored.sort(((SearchEntry, int) a, (SearchEntry, int) b) {
      final int byScore = b.$2.compareTo(a.$2);
      return byScore != 0
          ? byScore
          : a.$1.item.title.gu.compareTo(b.$1.item.title.gu);
    });
    return <SearchEntry>[for (final (SearchEntry e, int _) in scored) e];
  }

  static int _score(String q, SearchEntry e) {
    if (e.titleWords.any((String w) => w.startsWith(q))) return 6;
    if (e.allWords.any((String w) => w.startsWith(q))) return 4;
    if (q.length >= 3 && e.allWords.any((String w) => w.contains(q))) return 2;
    if (q.length >= 4 && e.allWords.any((String w) => _closePrefix(q, w))) {
      return 1;
    }
    return 0;
  }

  /// Whether [q] is within one edit of the start of [w] (a typo).
  static bool _closePrefix(String q, String w) {
    if (w.length < q.length - 1) return false;
    final String head = w.substring(0, math.min(w.length, q.length + 1));
    return _distance(q, head) <= 1 ||
        _distance(q, head.substring(0, math.min(head.length, q.length))) <= 1;
  }

  /// Edit distance where swapping two neighbouring letters counts as one
  /// edit (optimal string alignment). Returns 2 for anything above 1.
  static int _distance(String a, String b) {
    if ((a.length - b.length).abs() > 1) return 2;
    final List<List<int>> d = List<List<int>>.generate(
      a.length + 1,
      (int i) => List<int>.generate(
        b.length + 1,
        (int j) => i == 0 ? j : (j == 0 ? i : 0),
      ),
    );
    for (int i = 1; i <= a.length; i++) {
      for (int j = 1; j <= b.length; j++) {
        final int cost = a[i - 1] == b[j - 1] ? 0 : 1;
        int v = math.min(
          math.min(d[i][j - 1] + 1, d[i - 1][j] + 1),
          d[i - 1][j - 1] + cost,
        );
        if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
          v = math.min(v, d[i - 2][j - 2] + 1);
        }
        d[i][j] = v;
      }
    }
    return d[a.length][b.length];
  }
}
