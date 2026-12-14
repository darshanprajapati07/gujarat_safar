import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/features/explore/domain/search_index.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/localized_text.dart';

// Test data only; not real content.
SearchEntry _e(
  String id,
  String gu,
  String en, {
  FeaturedKind kind = FeaturedKind.culture,
  bool isPlace = false,
  List<String> texts = const <String>[],
}) => SearchEntry(
  item: FeaturedItem(
    id: id,
    kind: kind,
    title: LocalizedText(gu: gu, en: en),
  ),
  isPlace: isPlace,
  texts: texts,
);

final SearchIndex _index = SearchIndex(<SearchEntry>[
  _e(
    'rann',
    'ટેસ્ટ રણ',
    'White Desert',
    isPlace: true,
    texts: <String>['salt'],
  ),
  _e(
    'emb',
    'ટેસ્ટ ભરતકામ',
    'Mirror Embroidery',
    texts: <String>['desert craft'],
  ),
  _e('maker', 'ટેસ્ટ કારીગર', 'Test Maker', kind: FeaturedKind.artisan),
]);

List<String> _ids(String q, [SearchFilter f = SearchFilter.all]) =>
    _index.search(q, filter: f).map((SearchEntry e) => e.item.id).toList();

void main() {
  test('matches the start of words, in either language', () {
    expect(_ids('embr'), <String>['emb']);
    expect(_ids('ભરત'), <String>['emb']);
    expect(_ids('EMBROIDERY'), <String>['emb']);
  });

  test('title matches rank above other fields', () {
    expect(_ids('desert'), <String>['rann', 'emb']);
  });

  test('every word must match', () {
    expect(_ids('mirror desert'), <String>['emb']);
    expect(_ids('mirror salt'), isEmpty);
  });

  test('one typo is forgiven in longer words', () {
    expect(_ids('embroidrey'), <String>['emb']);
    expect(_ids('dessert'), contains('rann'));
    expect(_ids('xyzq'), isEmpty);
  });

  test('filters by kind; places are separate from culture', () {
    expect(_ids('ટેસ્ટ'), hasLength(3));
    expect(_ids('ટેસ્ટ', SearchFilter.places), <String>['rann']);
    expect(_ids('ટેસ્ટ', SearchFilter.culture), <String>['emb']);
    expect(_ids('ટેસ્ટ', SearchFilter.artisans), <String>['maker']);
  });

  test('empty or punctuation-only queries find nothing', () {
    expect(_ids('   '), isEmpty);
    expect(_ids('...'), isEmpty);
  });
}
