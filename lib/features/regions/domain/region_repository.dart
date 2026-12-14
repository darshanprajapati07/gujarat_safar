import '../../../models/region.dart';
import '../../../models/region_info.dart';

abstract interface class RegionRepository {
  Future<RegionInfo> load(Region region);
}
