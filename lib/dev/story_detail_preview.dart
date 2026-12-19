import 'package:flutter/material.dart';

import '../core/widgets/gs_textile_background.dart';
import '../features/stories/presentation/story_detail_view.dart';
import 'dev_test_banner.dart';
import 'test_story_item.dart';

/// DEBUG ONLY. Registered only when `kDebugMode` is true.
class StoryDetailPreview extends StatelessWidget {
  const StoryDetailPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const GSTextileBackground(
      child: StoryDetailView(
        item: testStoryItem,
        banner: DevTestBanner(
          'TEST DATA · placeholder story, not real. Debug builds only.',
        ),
      ),
    );
  }
}
