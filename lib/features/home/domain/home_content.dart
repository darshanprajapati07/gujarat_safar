import '../../../models/featured_item.dart';

class HomeContent {
  const HomeContent({
    this.stories = const <FeaturedItem>[],
    this.crafts = const <FeaturedItem>[],
    this.artisans = const <FeaturedItem>[],
    this.products = const <FeaturedItem>[],
    this.places = const <FeaturedItem>[],
  });

  static const HomeContent empty = HomeContent();

  final List<FeaturedItem> stories;
  final List<FeaturedItem> crafts;
  final List<FeaturedItem> artisans;
  final List<FeaturedItem> products;
  final List<FeaturedItem> places;

  bool get isEmpty =>
      stories.isEmpty &&
      crafts.isEmpty &&
      artisans.isEmpty &&
      products.isEmpty &&
      places.isEmpty;
}
