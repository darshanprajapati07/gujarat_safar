import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// The app's photo cache. Larger and longer-lived than the package default
/// (200 files, 30 days), so photos saved in an offline region pack stay.
abstract final class GSImageCache {
  static const String key = 'gs_images_v1';

  static final CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 180),
      maxNrOfCacheObjects: 3000,
    ),
  );
}
