import '../../../models/culture_item.dart';
import '../../../models/dance_info.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';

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
}

/// Featured first, then in the order of the kinds, then by name.
List<Dance> sortDances(List<Dance> dances) =>
    List<Dance>.of(dances)..sort((Dance a, Dance b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      final int byType = (a.info.type ?? DanceType.other).index.compareTo(
        (b.info.type ?? DanceType.other).index,
      );
      return byType != 0 ? byType : a.title.gu.compareTo(b.title.gu);
    });

/// What the list is narrowed to. Every choice combines.
class DanceFilter {
  const DanceFilter({this.type, this.region, this.dancedBy});

  final DanceType? type;
  final Region? region;
  final DancedBy? dancedBy;

  bool get isEmpty => type == null && region == null && dancedBy == null;

  DanceFilter copyWith({
    DanceType? Function()? type,
    Region? Function()? region,
    DancedBy? Function()? dancedBy,
  }) => DanceFilter(
    type: type == null ? this.type : type(),
    region: region == null ? this.region : region(),
    dancedBy: dancedBy == null ? this.dancedBy : dancedBy(),
  );

  bool matches(Dance d) =>
      (type == null || d.info.type == type) &&
      (region == null || d.info.region == region) &&
      // A dance for everyone is one that women, and men, can join.
      (dancedBy == null ||
          d.info.dancedBy == dancedBy ||
          (d.info.dancedBy == DancedBy.everyone));
}

abstract interface class DancesRepository {
  Future<List<Dance>> loadAll();
}

class EmptyDancesRepository implements DancesRepository {
  const EmptyDancesRepository();

  @override
  Future<List<Dance>> loadAll() async => const <Dance>[];
}
