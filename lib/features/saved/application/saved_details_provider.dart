import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/artisan_item.dart';
import '../../../models/culture_category.dart';
import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/product_item.dart';
import '../../../models/saved_item.dart';
import '../../../models/story_item.dart';
import '../../../models/video_item.dart';
import '../../artisans/application/artisan_providers.dart';
import '../../culture/application/culture_providers.dart';
import '../../products/application/product_providers.dart';
import '../../stories/application/story_providers.dart';
import '../../videos/application/video_providers.dart';

/// What the Saved page shows beside a title: a picture and, for traditions,
/// which Explore category it belongs to. Loaded one item at a time; the
/// page works without it (offline, or the item was unpublished).
class SavedDetail {
  const SavedDetail({this.imageUrl, this.category, this.subtitle});

  final String? imageUrl;
  final CultureCategory? category;
  final LocalizedText? subtitle;
}

final savedDetailProvider = FutureProvider.autoDispose
    .family<SavedDetail?, (SavedKind, String)>((ref, key) async {
      final (SavedKind kind, String id) = key;
      try {
        switch (kind) {
          case SavedKind.culture:
            final CultureItem? c = await ref.watch(
              cultureItemProvider(id).future,
            );
            return c == null
                ? null
                : SavedDetail(
                    imageUrl: c.imageUrl,
                    category: c.category,
                    subtitle: c.location,
                  );
          case SavedKind.artisan:
            final ArtisanItem? a = await ref.watch(
              artisanItemProvider(id).future,
            );
            return a == null
                ? null
                : SavedDetail(imageUrl: a.photoUrl, subtitle: a.craft);
          case SavedKind.product:
            final ProductItem? p = await ref.watch(
              productItemProvider(id).future,
            );
            return p == null
                ? null
                : SavedDetail(
                    imageUrl: p.images.firstOrNull?.url,
                    subtitle: p.artisan?.title,
                  );
          case SavedKind.story:
            final StoryItem? s = await ref.watch(storyItemProvider(id).future);
            return s == null ? null : SavedDetail(imageUrl: s.imageUrl);
          case SavedKind.video:
            final VideoItem? v = await ref.watch(videoItemProvider(id).future);
            return v == null ? null : SavedDetail(imageUrl: v.posterUrl);
        }
      } catch (_) {
        return null;
      }
    });
