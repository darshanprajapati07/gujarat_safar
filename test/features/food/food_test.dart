import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/features/food/application/food_diary.dart';
import 'package:gujarat_safar/features/food/domain/food.dart';
import 'package:gujarat_safar/features/food/domain/thali.dart';
import 'package:gujarat_safar/models/culture_category.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/food_info.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Made-up test data only.
Food _food(String id, FoodInfo info, {bool featured = false, String? en}) =>
    Food(
      featured: featured,
      item: CultureItem(
        id: id,
        title: LocalizedText(gu: 'વાનગી $id', en: en),
        status: VerificationStatus.verified,
        category: CultureCategory.food,
        food: info,
      ),
    );

void main() {
  group('reading a dish', () {
    test('keeps what it knows and drops what it does not', () {
      final FoodInfo f = ContentMappers.food(<String, dynamic>{
        'foodType': 'mithai',
        'foodLook': 'laddu',
        'tastes': <String>['sweet', 'nonsense'],
        'cookMethod': 'nonsense',
        'foodRegion': 'kutch',
        'ingredients': <Map<String, String>>[
          <String, String>{'gu': 'ગોળ', 'en': 'Jaggery'},
        ],
      });
      expect(f.type, FoodType.mithai);
      expect(f.look, FoodLook.laddu);
      expect(f.tastes, <FoodTaste>[FoodTaste.sweet]);
      expect(f.method, isNull);
      expect(f.region, Region.kutch);
      expect(f.ingredients.single.name.en, 'Jaggery');
    });

    test('only food gets food details', () {
      CultureItem? item(String category) =>
          ContentMappers.culture('x', <String, dynamic>{
            'category': category,
            'status': 'verified',
            'title': <String, String>{'gu': 'નામ'},
            'foodType': 'bread',
          });
      expect(item('food')?.food?.type, FoodType.bread);
      expect(item('folkDance')?.food, isNull);
    });
  });

  test('featured first, then in the order of a meal', () {
    final List<Food> sorted = sortFoods(<Food>[
      _food('c', const FoodInfo()),
      _food('b', const FoodInfo(type: FoodType.mithai)),
      _food('a', const FoodInfo(type: FoodType.bread)),
      _food('z', const FoodInfo(type: FoodType.side), featured: true),
    ]);
    expect(sorted.map((Food f) => f.id), <String>['z', 'a', 'b', 'c']);
    expect(groupFoods(sorted).keys.last, isNull);
  });

  group('filter', () {
    final Food f = _food(
      'a',
      const FoodInfo(
        type: FoodType.side,
        region: Region.kutch,
        tastes: <FoodTaste>[FoodTaste.sour],
        season: FoodSeason.summer,
        diet: FoodDiet.veg,
        ingredients: <Ingredient>[
          Ingredient(LocalizedText(gu: 'કેરી', en: 'Raw mango')),
        ],
        cookSteps: <LocalizedText>[LocalizedText(gu: 'પગલું')],
      ),
      en: 'Pickle',
    );

    test('combines every choice', () {
      expect(const FoodFilter().matches(f), isTrue);
      expect(
        const FoodFilter(
          region: Region.kutch,
          taste: FoodTaste.sour,
          season: FoodSeason.summer,
          canCook: true,
          vegOnly: true,
        ).matches(f),
        isTrue,
      );
      expect(
        const FoodFilter(
          region: Region.kutch,
          taste: FoodTaste.sweet,
        ).matches(f),
        isFalse,
      );
    });

    test('finds by ingredient and name, in either language, all words', () {
      bool find(String w) => FoodFilter(words: w).matches(f);
      expect(find('MANGO'), isTrue);
      expect(find('કેરી'), isTrue);
      expect(find('pickle mango'), isTrue);
      expect(find('pickle potato'), isFalse);
      expect(const FoodFilter(words: '  ').isEmpty, isTrue);
    });
  });

  test('every month has a season', () {
    expect(seasonOf(DateTime(2026, 12)), FoodSeason.winter);
    expect(seasonOf(DateTime(2026, 2)), FoodSeason.winter);
    expect(seasonOf(DateTime(2026, 5)), FoodSeason.summer);
    expect(seasonOf(DateTime(2026, 8)), FoodSeason.monsoon);
    expect(seasonOf(DateTime(2026, 10)), FoodSeason.monsoon);
  });

  group('thali', () {
    final Food kadhi = _food(
      'gujarati-kadhi',
      const FoodInfo(type: FoodType.dalRice),
    );
    final Food milk = _food('doodhpak', const FoodInfo(type: FoodType.mithai));
    final Food wheat = _food('lapsi', const FoodInfo(type: FoodType.mithai));
    final Food winter = _food(
      'w',
      const FoodInfo(type: FoodType.shaak, season: FoodSeason.winter),
    );
    final Food allYear = _food(
      'y',
      const FoodInfo(type: FoodType.shaak, region: Region.kutch),
    );
    final Food fish = _food(
      'f',
      const FoodInfo(type: FoodType.shaak, diet: FoodDiet.nonVeg),
    );

    test('kadhi asks for a milk sweet', () {
      Thali t = const Thali().put(ThaliSlot.dalRice, kadhi);
      expect(t.tip(FoodSeason.winter), ThaliTip.kadhiMilkSweet);
      t = t.put(ThaliSlot.mithai, wheat);
      expect(t.tip(FoodSeason.winter), ThaliTip.kadhiMilkSweet);
      t = t.put(ThaliSlot.mithai, milk);
      expect(t.tip(FoodSeason.winter), isNull);
    });

    test('says what is out of season, and taking it off clears that', () {
      final Thali t = const Thali().put(ThaliSlot.shaak, winter);
      expect(t.tip(FoodSeason.summer), ThaliTip.outOfSeason);
      expect(t.tip(FoodSeason.winter), isNull);
      expect(t.put(ThaliSlot.shaak, null).isEmpty, isTrue);
    });

    test('a served thali keeps to its own advice', () {
      for (int seed = 0; seed < 30; seed++) {
        final Thali t = Thali.surprise(
          <Food>[kadhi, milk, wheat, winter, allYear, fish],
          now: FoodSeason.summer,
          random: math.Random(seed),
          region: Region.kutch,
        );
        expect(t.dishes[ThaliSlot.mithai]?.id, 'doodhpak');
        expect(t.dishes[ThaliSlot.shaak]?.id, 'y');
        expect(t.dishes.containsKey(ThaliSlot.bread), isFalse);
      }
    });
  });

  group('diary', () {
    Future<ProviderContainer> start(Map<String, Object> stored) async {
      SharedPreferences.setMockInitialValues(stored);
      final ProviderContainer c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('is stored, and tasting takes a dish off the wish list', () async {
      final ProviderContainer c = await start(<String, Object>{});
      final FoodDiaryController d = c.read(foodDiaryProvider.notifier);
      expect(await d.toggle(FoodMark.want, 'a'), isTrue);
      expect(await d.toggle(FoodMark.tasted, 'a'), isTrue);
      expect(c.read(foodDiaryProvider).has(FoodMark.want, 'a'), isFalse);
      c.invalidate(foodDiaryProvider);
      expect(c.read(foodDiaryProvider).ids(FoodMark.tasted), <String>{'a'});
      expect(
        await c.read(foodDiaryProvider.notifier).toggle(FoodMark.tasted, 'a'),
        isFalse,
      );
      expect(c.read(foodDiaryProvider).ids(FoodMark.tasted), isEmpty);
    });

    test('damaged storage is an empty diary, not a crash', () async {
      for (final String bad in <String>['{', '{}', '[1,{"kind":"x"}]']) {
        final ProviderContainer c = await start(<String, Object>{
          FoodDiaryController.storageKey: bad,
        });
        expect(c.read(foodDiaryProvider).ids(FoodMark.tasted), isEmpty);
      }
    });
  });
}
