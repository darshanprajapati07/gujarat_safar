import '../../models/region_info.dart';
import '../../models/featured_item.dart';
import '../../models/featured_kind.dart';
import '../../models/food_info.dart';
import '../../models/gallery_image.dart';
import '../../models/localized_text.dart';
import '../../models/verification_status.dart';
import '../../models/watch_video.dart';
import '../../core/utils/media_url.dart';

abstract final class DocParsing {
  static String? str(Object? v) =>
      (v is String && v.trim().isNotEmpty) ? v : null;

  /// Only https links are accepted for images and video.
  static String? httpsUrl(Object? v) {
    final String? value = str(v);
    if (value == null) return null;
    final Uri? uri = Uri.tryParse(value.trim());
    return (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty)
        ? value.trim()
        : null;
  }

  /// An https link that is an image, not a web page (see [MediaUrl]).
  static String? imageUrl(Object? v) => MediaUrl.image(str(v))?.toString();

  /// An https link that is a playable video file (see [MediaUrl]).
  static String? videoUrl(Object? v) => MediaUrl.video(str(v))?.toString();

  /// YouTube videos, leaving out any without a usable link or a credit.
  static List<WatchVideo> watchVideos(Object? v) => <WatchVideo>[
    if (v is List)
      for (final Object? e in v)
        if (e is Map)
          if ((WatchVideo.idFrom(str(e['url'])), str(e['by'])) case (
            final String id,
            final String by,
          ))
            WatchVideo(youtubeId: id, by: by, title: text(e['title'])),
  ];

  /// An https link that is a playable audio file (see [MediaUrl]).
  static String? audioUrl(Object? v) => MediaUrl.audio(str(v))?.toString();

  static LocalizedText? text(Object? v) {
    if (v is! Map) return null;
    final String? gu = str(v['gu']);
    return gu == null ? null : LocalizedText(gu: gu, en: str(v['en']));
  }

  static List<LocalizedText> texts(Object? v) => v is List
      ? v.map(text).whereType<LocalizedText>().toList()
      : const <LocalizedText>[];

  /// A timeline: each step needs when and what.
  static List<RegionStep> steps(Object? v) => <RegionStep>[
    if (v is List)
      for (final Object? e in v)
        if (e is Map)
          if ((text(e), text(e['when'])) case (
            final LocalizedText t,
            final LocalizedText w,
          ))
            RegionStep(when: w, text: t),
  ];

  static int? _count(Object? v) => (v is int && v > 0) ? v : null;

  static List<RegionDistrict> districts(Object? v) => <RegionDistrict>[
    if (v is List)
      for (final Object? e in v)
        if (e is Map)
          if (text(e) case final LocalizedText name)
            RegionDistrict(
              name: name,
              hq: text(e['hq']),
              formed: DateTime.tryParse(str(e['formed']) ?? ''),
              areaKm2: _count(e['areaKm2']),
              people2011: _count(e['people2011']),
              lat: (e['lat'] is num && e['lng'] is num)
                  ? (e['lat'] as num).toDouble()
                  : null,
              lng: (e['lat'] is num && e['lng'] is num)
                  ? (e['lng'] as num).toDouble()
                  : null,
            ),
  ];

  static double? _amount(Object? v) =>
      (v is num && v.isFinite && v > 0) ? v.toDouble() : null;

  static List<Ingredient> ingredients(Object? v) => <Ingredient>[
    if (v is List)
      for (final Object? e in v)
        if (e is Map)
          if (text(e) case final LocalizedText name)
            Ingredient(
              name,
              qty: _amount(e['qty']),
              qtyTo: _amount(e['qtyTo']),
              unit: FoodUnit.values.asNameMap()[e['unit']],
              part: text(e['part']),
            ),
  ];

  static List<String> strings(Object? v) =>
      v is List ? v.map(str).whereType<String>().toList() : const <String>[];

  /// Anything unrecognised is `unverified`, which the app then hides.
  static VerificationStatus status(Object? v) =>
      (v is String ? VerificationStatus.values.asNameMap()[v] : null) ??
      VerificationStatus.unverified;

  static int? positiveInt(Object? v) => (v is int && v > 0) ? v : null;

  static Duration? seconds(Object? v) =>
      (v is num && v > 0) ? Duration(seconds: v.round()) : null;

  static FeaturedItem? featured(Object? v, {FeaturedKind? fallbackKind}) {
    if (v is! Map) return null;
    final String? id = str(v['id']) ?? str(v['_id']);
    final LocalizedText? title = text(v['title']) ?? text(v['name']);
    if (id == null || title == null) return null;
    final String? kindName = str(v['kind']);
    return FeaturedItem(
      id: id,
      title: title,
      subtitle: text(v['subtitle']) ?? text(v['location']) ?? text(v['craft']),
      imageUrl:
          imageUrl(v['imageUrl']) ??
          imageUrl(v['thumbUrl']) ??
          imageUrl(v['photoUrl']),
      kind:
          (kindName == null
              ? null
              : FeaturedKind.values.asNameMap()[kindName]) ??
          fallbackKind,
    );
  }

  static List<FeaturedItem> featuredList(
    Object? v, {
    FeaturedKind? fallbackKind,
  }) => v is List
      ? v
            .map((Object? e) => featured(e, fallbackKind: fallbackKind))
            .whereType<FeaturedItem>()
            .toList()
      : const <FeaturedItem>[];

  static GalleryImage? image(Object? v) {
    if (v is! Map) return null;
    final String? url = imageUrl(v['url']);
    return url == null
        ? null
        : GalleryImage(url: url, description: text(v['description']));
  }

  static List<GalleryImage> images(Object? v) => v is List
      ? v.map(image).whereType<GalleryImage>().toList()
      : const <GalleryImage>[];
}
