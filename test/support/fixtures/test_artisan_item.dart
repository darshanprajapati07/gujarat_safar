import 'package:gujarat_safar/models/artisan_contact.dart';
import 'package:gujarat_safar/models/artisan_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/gallery_image.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/verification_status.dart';

import 'test_video_source.dart';

/// DEBUG ONLY. Placeholder data for judging the artisan layout. It describes
/// no real person, family or craft. Never reachable in release builds.
const ArtisanItem testArtisanItem = ArtisanItem(
  id: 'test-artisan',
  status: VerificationStatus.unverified,
  name: LocalizedText(gu: 'પરીક્ષણ કારીગર (TEST ARTISAN)', en: 'TEST ARTISAN'),
  photoDescription: LocalizedText(
    gu: 'પરીક્ષણ માટેની ખાલી છબી',
    en: 'Empty placeholder image for testing',
  ),
  location: LocalizedText(gu: 'TEST LOCATION', en: 'TEST LOCATION'),
  craft: LocalizedText(gu: 'TEST CRAFT', en: 'TEST CRAFT'),
  yearsActive: 25,
  generations: 3,
  about: LocalizedText(
    gu: 'TEST TEXT. આ ફક્ત પરીક્ષણ લખાણ છે. તે કોઈ વાસ્તવિક વ્યક્તિ વિશે નથી.',
  ),
  story: LocalizedText(gu: 'TEST STORY. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  familyTradition: LocalizedText(
    gu: 'TEST FAMILY TRADITION. આ ફક્ત પરીક્ષણ લખાણ છે.',
  ),
  howTheyLearned: LocalizedText(gu: 'TEST LEARNING. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  gallery: <GalleryImage>[
    GalleryImage(description: LocalizedText(gu: 'TEST PHOTO 1')),
    GalleryImage(description: LocalizedText(gu: 'TEST PHOTO 2')),
    GalleryImage(),
  ],
  crafts: <FeaturedItem>[
    FeaturedItem(
      id: 'test-craft',
      kind: FeaturedKind.culture,
      title: LocalizedText(gu: 'TEST CRAFT'),
    ),
  ],
  products: <FeaturedItem>[
    FeaturedItem(
      id: 'test-product',
      kind: FeaturedKind.product,
      title: LocalizedText(gu: 'TEST PRODUCT'),
    ),
  ],
  contactConsent: true,
  contact: ArtisanContact(
    phone: '+00 00000 00000',
    whatsapp: '+00 00000 00000',
    email: 'test@example.invalid',
    website: 'https://example.invalid',
  ),
  videoUrl: testVideoUrl,
  references: <String>['TEST SOURCE 1 (not a real source)'],
);
