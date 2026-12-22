import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/gallery_image.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/story_item.dart';
import 'package:gujarat_safar/models/verification_status.dart';

/// DEBUG ONLY. Placeholder story. It describes no real person or place.
const StoryItem testStoryItem = StoryItem(
  id: 'test-story',
  status: VerificationStatus.unverified,
  title: LocalizedText(gu: 'પરીક્ષણ વાર્તા (TEST STORY)', en: 'TEST STORY'),
  imageDescription: LocalizedText(
    gu: 'પરીક્ષણ માટેની ખાલી છબી',
    en: 'Empty placeholder image for testing',
  ),
  location: LocalizedText(gu: 'TEST LOCATION', en: 'TEST LOCATION'),
  summary: LocalizedText(
    gu: 'TEST SUMMARY. આ ફક્ત પરીક્ષણ માટેનો પ્રારંભિક ફકરો છે.',
  ),
  body: <LocalizedText>[
    LocalizedText(gu: 'TEST PARAGRAPH 1. આ ફક્ત પરીક્ષણ લખાણ છે.'),
    LocalizedText(gu: 'TEST PARAGRAPH 2. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  ],
  photos: <GalleryImage>[
    GalleryImage(description: LocalizedText(gu: 'TEST PHOTO 1')),
    GalleryImage(),
  ],
  videos: <FeaturedItem>[
    FeaturedItem(
      id: 'test-video',
      kind: FeaturedKind.video,
      title: LocalizedText(gu: 'TEST VIDEO'),
    ),
  ],
  crafts: <FeaturedItem>[
    FeaturedItem(
      id: 'test-craft',
      kind: FeaturedKind.culture,
      title: LocalizedText(gu: 'TEST CRAFT'),
    ),
  ],
  artisans: <FeaturedItem>[
    FeaturedItem(
      id: 'test-artisan',
      kind: FeaturedKind.artisan,
      title: LocalizedText(gu: 'TEST ARTISAN'),
    ),
  ],
  references: <String>['TEST SOURCE 1 (not a real source)'],
);
