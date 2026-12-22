import 'package:gujarat_safar/models/featured_item.dart';
import 'package:gujarat_safar/models/featured_kind.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/models/video_item.dart';

import 'test_video_source.dart';

/// DEBUG ONLY. Placeholder metadata around a sample clip. It describes no
/// real craft, person or place.
const VideoItem testVideoItem = VideoItem(
  id: 'test-video',
  status: VerificationStatus.unverified,
  title: LocalizedText(gu: 'પરીક્ષણ વિડિઓ (TEST VIDEO)', en: 'TEST VIDEO'),
  videoUrl: testVideoUrl,
  duration: Duration(seconds: 30),
  description: LocalizedText(
    gu: 'TEST TEXT. આ ફક્ત પરીક્ષણ લખાણ છે. વિડિઓ કોઈ વાસ્તવિક કળા વિશે નથી.',
  ),
  transcript: LocalizedText(gu: 'TEST TRANSCRIPT. આ ફક્ત પરીક્ષણ લખાણ છે.'),
  related: <FeaturedItem>[
    FeaturedItem(
      id: 'test-craft',
      kind: FeaturedKind.culture,
      title: LocalizedText(gu: 'TEST CRAFT'),
    ),
    FeaturedItem(
      id: 'test-story',
      kind: FeaturedKind.story,
      title: LocalizedText(gu: 'TEST STORY'),
    ),
  ],
  references: <String>['TEST SOURCE 1 (not a real source)'],
);
