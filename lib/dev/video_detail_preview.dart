import 'package:flutter/material.dart';

import '../core/widgets/gs_textile_background.dart';
import '../features/videos/presentation/video_detail_view.dart';
import 'dev_test_banner.dart';
import 'test_video_item.dart';

/// DEBUG ONLY. Registered only when `kDebugMode` is true.
class VideoDetailPreview extends StatelessWidget {
  const VideoDetailPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const GSTextileBackground(
      child: VideoDetailView(
        item: testVideoItem,
        banner: DevTestBanner(
          'TEST DATA · placeholder text around a sample clip. '
              'Debug builds only.',
        ),
      ),
    );
  }
}