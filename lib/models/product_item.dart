import 'featured_item.dart';
import 'gallery_image.dart';
import 'localized_text.dart';
import 'product_availability.dart';
import 'verification_status.dart';

/// One handmade product (spec section 23). Everything except [id] and [name]
/// is optional, and the UI hides whatever is missing.
///
/// Never invent prices, availability or product claims (spec section 35).
class ProductItem {
  const ProductItem({
    required this.id,
    required this.name,
    this.status = VerificationStatus.unverified,
    this.images = const <GalleryImage>[],
    this.craftCategory,
    this.location,
    this.description,
    this.materials = const <LocalizedText>[],
    this.makingProcess,
    this.culturalBackground,
    this.price,
    this.availability = ProductAvailability.unknown,
    this.artisan,
    this.craft,
    this.references = const <String>[],
    this.priceInr,
    this.stock,
    this.sellable = false,
  });

  final String id;
  final LocalizedText name;
  final VerificationStatus status;

  /// The first image is the hero. Optimised renditions, never originals.
  final List<GalleryImage> images;

  final LocalizedText? craftCategory;
  final LocalizedText? location;
  final LocalizedText? description;
  final List<LocalizedText> materials;
  final LocalizedText? makingProcess;
  final LocalizedText? culturalBackground;

  /// Shown exactly as entered, currency included (e.g. "₹1,200"). Never
  /// parsed or calculated. Shown only on verified products.
  final LocalizedText? price;

  final ProductAvailability availability;

  /// The maker. Its `id` is used to load the artisan's consent-gated contact.
  final FeaturedItem? artisan;

  /// The craft this product belongs to (a culture page).
  final FeaturedItem? craft;

  final List<String> references;

  /// The price in whole rupees, as the maker set it. Used by the cart and
  /// checkout; the database rules check every order against it.
  final int? priceInr;

  /// Pieces in stock, when the maker counts them. Null means not counted.
  final int? stock;

  /// True when the maker sells this through the app.
  final bool sellable;

  /// Can be put in the cart: published, for sale, priced, with a maker, and
  /// not sold out.
  /// The maker's own page for this item, when its sources give one: where a
  /// buyer can order an item that is not sold in the app.
  Uri? get shopUrl {
    for (final String r in references) {
      final Match? m = RegExp(r'https://\S+').firstMatch(r);
      final Uri? u = m == null ? null : Uri.tryParse(m.group(0)!);
      if (u != null && u.host.isNotEmpty) return u;
    }
    return null;
  }

  /// Priced and published elsewhere, but not sold through the app.
  bool get buyElsewhere => !canBuy && priceInr != null && shopUrl != null;

  bool get canBuy =>
      sellable &&
      priceInr != null &&
      artisan != null &&
      (stock == null || stock! > 0) &&
      availability != ProductAvailability.unavailable;
}
