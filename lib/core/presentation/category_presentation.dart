import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/culture_category.dart';
import '../theme/app_colors.dart';

/// Labels, icons, images and accent colours for categories.
extension CultureCategoryPresentation on CultureCategory {
  String label(AppLocalizations l10n) => switch (this) {
        CultureCategory.crafts => l10n.catCrafts,
        CultureCategory.folkMusic => l10n.catFolkMusic,
        CultureCategory.folkDance => l10n.catFolkDance,
        CultureCategory.food => l10n.catFood,
        CultureCategory.literature => l10n.catLiterature,
        CultureCategory.festivals => l10n.catFestivals,
        CultureCategory.heritage => l10n.catHeritage,
        CultureCategory.places => l10n.catPlaces,
        CultureCategory.people => l10n.catPeople,
        CultureCategory.localProducts => l10n.catLocalProducts,
      };

  IconData get icon => switch (this) {
        CultureCategory.crafts => Icons.brush_outlined,
        CultureCategory.folkMusic => Icons.music_note_outlined,
        CultureCategory.folkDance => Icons.groups_outlined,
        CultureCategory.food => Icons.restaurant_outlined,
        CultureCategory.literature => Icons.menu_book_outlined,
        CultureCategory.festivals => Icons.celebration_outlined,
        CultureCategory.heritage => Icons.account_balance_outlined,
        CultureCategory.places => Icons.place_outlined,
        CultureCategory.people => Icons.people_outline_rounded,
        CultureCategory.localProducts => Icons.storefront_outlined,
      };

  String get imageAssetPath => switch (this) {
        CultureCategory.crafts => 'assets/icons/categories/cat_crafts.png',
        CultureCategory.folkMusic =>
          'assets/icons/categories/cat_folk_music.png',
        CultureCategory.folkDance =>
          'assets/icons/categories/cat_folk_dance.png',
        CultureCategory.food => 'assets/icons/categories/cat_food.png',
        CultureCategory.literature =>
          'assets/icons/categories/cat_literature.png',
        CultureCategory.festivals =>
          'assets/icons/categories/cat_festivals.png',
        CultureCategory.heritage =>
          'assets/icons/categories/cat_heritage.png',
        CultureCategory.places => 'assets/icons/categories/cat_places.png',
        CultureCategory.people => 'assets/icons/categories/cat_people.png',
        CultureCategory.localProducts =>
          'assets/icons/categories/cat_local_products.png',
      };

  /// Visual variety only; the colours carry no cultural meaning. Gold is
  /// left out because it is too light to work as an icon colour on cream.
  Color get accent => switch (this) {
        CultureCategory.crafts => AppColors.maroon,
        CultureCategory.folkMusic => AppColors.blue,
        CultureCategory.folkDance => AppColors.green,
        CultureCategory.food => AppColors.terracotta,
        CultureCategory.literature => AppColors.blue,
        CultureCategory.festivals => AppColors.maroon,
        CultureCategory.heritage => AppColors.terracotta,
        CultureCategory.places => AppColors.green,
        CultureCategory.people => AppColors.maroon,
        CultureCategory.localProducts => AppColors.blue,
      };
}
