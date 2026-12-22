import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/gallery_image.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/product_availability.dart';
import 'package:gujarat_safar/models/product_item.dart';
import 'package:gujarat_safar/models/verification_status.dart';

/// DEBUG ONLY. Placeholder data for judging the product layout. It describes
/// no real product, price or maker. Never reachable in release builds.
const ProductItem testProductItem = ProductItem(
  id: 'test-product',
  status: VerificationStatus.unverified,
  name: LocalizedText(gu: 'પરીક્ષણ વસ્તુ (TEST PRODUCT)', en: 'TEST PRODUCT'),
  images: <GalleryImage>[
    GalleryImage(
      description: LocalizedText(
        gu: 'પરીક્ષણ માટેની ખાલી છબી',
        en: 'Empty placeholder image for testing',
      ),
    ),
    GalleryImage(description: LocalizedText(gu: 'TEST PHOTO 2')),
    GalleryImage(),
  ],
  craftCategory: LocalizedText(gu: 'TEST CRAFT', en: 'TEST CRAFT'),
  location: LocalizedText(gu: 'TEST LOCATION', en: 'TEST LOCATION'),
  description: LocalizedText(
    gu: 'TEST TEXT. આ ફક્ત પરીક્ષણ લખાણ છે. તે કોઈ વાસ્તવિક વસ્તુ વિશે નથી.',
  ),
  materials: <LocalizedText>[
    LocalizedText(gu: 'TEST MATERIAL 1'),
    LocalizedText(gu: 'TEST MATERIAL 2'),
    LocalizedText(gu: 'પરીક્ષણ સામગ્રી'),
  ],
  makingProcess: LocalizedText(gu: 'TEST PROCESS. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  culturalBackground: LocalizedText(
    gu: 'TEST BACKGROUND. આ ફક્ત પરીક્ષણ લખાણ છે.',
  ),
  price: LocalizedText(gu: 'TEST PRICE 000'),
  availability: ProductAvailability.available,
  artisan: FeaturedItem(
    id: 'test-artisan',
    kind: FeaturedKind.artisan,
    title: LocalizedText(gu: 'TEST ARTISAN'),
  ),
  craft: FeaturedItem(
    id: 'test-craft',
    kind: FeaturedKind.culture,
    title: LocalizedText(gu: 'TEST CRAFT'),
  ),
  references: <String>['TEST SOURCE 1 (not a real source)'],
);
