import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/verification_status.dart';

import 'test_video_source.dart';

/// DEBUG ONLY. Placeholder data for judging the detail layout. It describes
/// no real craft, person or place. Never reachable in release builds.
const CultureItem testCultureItem = CultureItem(
  id: 'test-artisan',
  status: VerificationStatus.unverified,
  title: LocalizedText(gu: 'પરીક્ષણ કળા (TEST CRAFT)', en: 'TEST CRAFT'),
  imageDescription: LocalizedText(
    gu: 'પરીક્ષણ માટેની ખાલી છબી',
    en: 'Empty placeholder image for testing',
  ),
  location: LocalizedText(gu: 'TEST LOCATION', en: 'TEST LOCATION'),
  tags: <LocalizedText>[
    LocalizedText(gu: 'TEST TAG 1'),
    LocalizedText(gu: 'TEST TAG 2'),
    LocalizedText(gu: 'પરીક્ષણ ટેગ'),
  ],
  about: LocalizedText(
    gu:
        'TEST TEXT. આ ફક્ત પરીક્ષણ લખાણ છે. તે કોઈ વાસ્તવિક કળા વિશે નથી. '
        'તેનો ઉપયોગ ફક્ત લખાણની લંબાઈ, લાઇન-ઊંચાઈ અને ગુજરાતી અક્ષરો ચકાસવા માટે થાય છે.',
    en: 'TEST TEXT. This is placeholder text, not about any real craft.',
  ),
  history: LocalizedText(gu: 'TEST HISTORY. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  howItsMade: LocalizedText(gu: 'TEST PROCESS. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  significance: LocalizedText(gu: 'TEST SIGNIFICANCE. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  makers: <FeaturedItem>[
    FeaturedItem(
      id: 'test-maker',
      kind: FeaturedKind.artisan,
      title: LocalizedText(gu: 'TEST ARTISAN'),
      subtitle: LocalizedText(gu: 'TEST'),
    ),
  ],
  products: <FeaturedItem>[
    FeaturedItem(
      id: 'test-product',
      kind: FeaturedKind.product,
      title: LocalizedText(gu: 'TEST PRODUCT'),
    ),
  ],
  places: <FeaturedItem>[
    FeaturedItem(
      id: 'test-place',
      kind: FeaturedKind.place,
      title: LocalizedText(gu: 'TEST PLACE'),
    ),
  ],
  videoUrl: testVideoUrl,
  stories: <FeaturedItem>[
    FeaturedItem(
      id: 'test-story',
      kind: FeaturedKind.story,
      title: LocalizedText(gu: 'TEST STORY'),
    ),
  ],
  references: <String>['TEST SOURCE 1 (not a real source)'],
);
