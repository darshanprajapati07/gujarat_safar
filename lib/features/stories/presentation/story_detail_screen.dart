import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gs_detail_loader.dart';
import '../../../models/story_item.dart';
import '../application/story_providers.dart';
import 'story_detail_view.dart';
import '../../people/presentation/tale_reader_view.dart';
import '../../journey/application/journey_recorder.dart';
import '../../../models/journey_entry.dart';
import '../../../models/saved_item.dart';
import '../../saved/presentation/saved_backfill.dart';

class StoryDetailScreen extends ConsumerWidget {
  const StoryDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GSDetailLoader<StoryItem>(
      value: ref.watch(storyItemProvider(id)),
      statusOf: (StoryItem s) => s.status,
      onRetry: () => ref.invalidate(storyItemProvider(id)),
      builder: (StoryItem s) => JourneyRecorder(
        kind: JourneyKind.story,
        id: s.id,
        title: s.title,
        child: SavedBackfill(
          kind: SavedKind.story,
          id: s.id,
          title: s.title,
          child: s.isTale ? TaleReaderView(item: s) : StoryDetailView(item: s),
        ),
      ),
    );
  }
}
