import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';

extension RegionPresentation on Region {
  String label(AppLocalizations l10n) => switch (this) {
        Region.kutch => l10n.regionKutch,
        Region.northGujarat => l10n.regionNorthGujarat,
        Region.centralGujarat => l10n.regionCentralGujarat,
        Region.eastGujarat => l10n.regionEastGujarat,
        Region.saurashtra => l10n.regionSaurashtra,
        Region.southGujarat => l10n.regionSouthGujarat,
      };

  String get imageAssetPath => switch (this) {
        Region.kutch => 'assets/images/regions/region_kutch.jpg',
        Region.northGujarat => 'assets/images/regions/region_north_gujarat.jpg',
        Region.centralGujarat =>
          'assets/images/regions/region_central_gujarat.jpg',
        Region.eastGujarat => 'assets/images/regions/region_east_gujarat.jpg',
        Region.saurashtra => 'assets/images/regions/region_saurashtra.jpg',
        Region.southGujarat => 'assets/images/regions/region_south_gujarat.jpg',
      };
}
