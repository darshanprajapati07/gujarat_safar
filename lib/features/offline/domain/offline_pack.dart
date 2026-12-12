import '../../../models/region.dart';

/// A region saved for offline use: which content documents and photos it
/// holds, so it can be updated or removed later.
class OfflinePack {
  const OfflinePack({
    required this.region,
    required this.savedAt,
    required this.items,
    required this.images,
    required this.bytes,
    this.failedImages = 0,
  });

  final Region region;
  final DateTime savedAt;

  /// Content documents, as "collection/id".
  final List<String> items;

  /// Photo links held in the image cache.
  final List<String> images;

  /// Size of the photos on the phone.
  final int bytes;

  /// Photos that couldn't be downloaded (shown so the user can retry).
  final int failedImages;

  Map<String, Object?> toJson() => <String, Object?>{
    'r': region.name,
    'at': savedAt.toIso8601String(),
    'items': items,
    'images': images,
    'bytes': bytes,
    'failed': failedImages,
  };

  static OfflinePack? tryFromJson(Object? j) {
    if (j is! Map) return null;
    final Region? region = Region.values.asNameMap()[j['r']];
    final DateTime? at = DateTime.tryParse('${j['at']}');
    if (region == null || at == null) return null;
    List<String> strings(Object? v) =>
        v is List ? v.whereType<String>().toList() : const <String>[];
    return OfflinePack(
      region: region,
      savedAt: at,
      items: strings(j['items']),
      images: strings(j['images']),
      bytes: j['bytes'] is int ? j['bytes'] as int : 0,
      failedImages: j['failed'] is int ? j['failed'] as int : 0,
    );
  }
}

/// Where a download has got to.
class PackProgress {
  const PackProgress({this.photosDone = 0, this.photosTotal = 0});

  /// Still fetching content (photo count not known yet).
  bool get fetchingContent => photosTotal == 0;

  final int photosDone;
  final int photosTotal;

  double? get fraction =>
      photosTotal == 0 ? null : (photosDone / photosTotal).clamp(0.0, 1.0);
}

/// Friendly size, e.g. "4.2 MB".
String formatBytes(int bytes) {
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).ceil()} KB';
  }
  final double mb = bytes / (1024 * 1024);
  return '${mb < 10 ? mb.toStringAsFixed(1) : mb.round()} MB';
}
