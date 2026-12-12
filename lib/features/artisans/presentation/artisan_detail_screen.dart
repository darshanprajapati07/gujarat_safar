import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gs_detail_loader.dart';
import '../../../models/artisan_item.dart';
import '../../../models/journey_entry.dart';
import '../../../models/saved_item.dart';
import '../../journey/presentation/journey_recorder.dart';
import '../../saved/presentation/saved_backfill.dart';
import '../application/artisan_providers.dart';
import 'artisan_detail_view.dart';

class ArtisanDetailScreen extends ConsumerWidget {
  const ArtisanDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GSDetailLoader<ArtisanItem>(
      value: ref.watch(artisanItemProvider(id)),
      statusOf: (ArtisanItem a) => a.status,
      onRetry: () => ref.invalidate(artisanItemProvider(id)),
      skeletonHeight: 260,
      builder: (ArtisanItem a) => JourneyRecorder(
        kind: JourneyKind.artisan,
        id: a.id,
        title: a.name,
        child: SavedBackfill(
          kind: SavedKind.artisan,
          id: a.id,
          title: a.name,
          child: ArtisanDetailView(item: a),
        ),
      ),
    );
  }
}