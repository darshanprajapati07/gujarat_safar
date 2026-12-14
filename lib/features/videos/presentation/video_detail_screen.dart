import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gs_detail_loader.dart';
import '../../../models/video_item.dart';
import '../application/video_providers.dart';
import 'video_detail_view.dart';
import '../../journey/application/journey_recorder.dart';
import '../../../models/journey_entry.dart';
import '../../../models/saved_item.dart';
import '../../saved/presentation/saved_backfill.dart';

class VideoDetailScreen extends ConsumerWidget {
  const VideoDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GSDetailLoader<VideoItem>(
      value: ref.watch(videoItemProvider(id)),
      statusOf: (VideoItem v) => v.status,
      onRetry: () => ref.invalidate(videoItemProvider(id)),
      skeletonHeight: 200,
      builder: (VideoItem v) => JourneyRecorder(
        kind: JourneyKind.video,
        id: v.id,
        title: v.title,
        child: SavedBackfill(
          kind: SavedKind.video,
          id: v.id,
          title: v.title,
          child: VideoDetailView(item: v),
        ),
      ),
    );
  }
}
