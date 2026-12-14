import '../../../models/region.dart';
import '../../../models/region_info.dart';
import '../domain/region_repository.dart';

/// Used until verified content exists. Replaced by a Firestore repository
/// in Phase 14.
class EmptyRegionRepository implements RegionRepository {
  const EmptyRegionRepository();

  @override
  Future<RegionInfo> load(Region region) async => RegionInfo(region: region);
}
