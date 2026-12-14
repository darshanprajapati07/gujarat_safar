import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gs_detail_loader.dart';
import '../../../models/culture_item.dart';
import '../../../models/journey_entry.dart';
import '../../../models/saved_item.dart';
import '../../journey/application/journey_recorder.dart';
import '../../saved/presentation/saved_backfill.dart';
import '../application/culture_providers.dart';
import 'culture_detail_view.dart';
import '../../../models/culture_category.dart';

class CultureDetailScreen extends ConsumerWidget {
  const CultureDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GSDetailLoader<CultureItem>(
      value: ref.watch(cultureItemProvider(id)),
      statusOf: (CultureItem c) => c.status,
      onRetry: () => ref.invalidate(cultureItemProvider(id)),
      skeletonHeight: 220,
      builder: (CultureItem c) => JourneyRecorder(
        kind: JourneyKind.culture,
        id: c.id,
        title: c.title,
        isPlace: c.category == CultureCategory.places,
        category: c.category?.name,
        child: SavedBackfill(
          kind: SavedKind.culture,
          id: c.id,
          title: c.title,
          child: CultureDetailView(item: c),
        ),
      ),
    );
  }
}
