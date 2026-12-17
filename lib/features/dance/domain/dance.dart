import '../../../models/culture_item.dart';
import '../../../models/dance_info.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../models/watch_video.dart';

/// A published dance, with the list-only details the culture page doesn't
/// need (whether the team features it, its small photo).
class Dance {
  const Dance({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  DanceInfo get info => item.dance ?? const DanceInfo();
  String? get image => thumbUrl ?? item.imageUrl;
  WatchVideo? get video => item.watchVideos.firstOrNull;
  bool get hasVideo => video != null || item.videoUrl != null;
}

/// Featured first, then in the order of the kinds, those with a video before
/// those without, then by name.
List<Dance> sortDances(List<Dance> dances) =>
    List<Dance>.of(dances)..sort((Dance a, Dance b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      final int byType = (a.info.type ?? DanceType.other).index.compareTo(
        (b.info.type ?? DanceType.other).index,
      );
      if (byType != 0) return byType;
      if (a.hasVideo != b.hasVideo) return a.hasVideo ? -1 : 1;
      return a.title.gu.compareTo(b.title.gu);
    });

/// What the list is narrowed to. Every choice combines.
class DanceFilter {
  const DanceFilter({
    this.type,
    this.region,
    this.dancedBy,
    this.withVideo = false,
  });

  final DanceType? type;
  final Region? region;
  final DancedBy? dancedBy;
  final bool withVideo;

  bool get isEmpty =>
      type == null && region == null && dancedBy == null && !withVideo;

  DanceFilter copyWith({
    DanceType? Function()? type,
    Region? Function()? region,
    DancedBy? Function()? dancedBy,
    bool? withVideo,
  }) => DanceFilter(
    type: type == null ? this.type : type(),
    region: region == null ? this.region : region(),
    dancedBy: dancedBy == null ? this.dancedBy : dancedBy(),
    withVideo: withVideo ?? this.withVideo,
  );

  bool matches(Dance d) =>
      (!withVideo || d.hasVideo) &&
      (type == null || d.info.type == type) &&
      (region == null || d.info.region == region) &&
      // A dance for everyone is one that women, and men, can join.
      (dancedBy == null ||
          d.info.dancedBy == dancedBy ||
          (d.info.dancedBy == DancedBy.everyone));
}

/// The dances of each kind, in the order the kinds first appear in the list
/// of kinds; those without a kind are counted as "other".
Map<DanceType, List<Dance>> groupDances(List<Dance> dances) =>
    <DanceType, List<Dance>>{
      for (final DanceType t in DanceType.values)
        if (<Dance>[
              for (final Dance d in dances)
                if ((d.info.type ?? DanceType.other) == t) d,
            ]
            case final List<Dance> list when list.isNotEmpty)
          t: list,
    };

abstract interface class DancesRepository {
  Future<List<Dance>> loadAll();
}

class EmptyDancesRepository implements DancesRepository {
  const EmptyDancesRepository();

  @override
  Future<List<Dance>> loadAll() async => const <Dance>[];
}
