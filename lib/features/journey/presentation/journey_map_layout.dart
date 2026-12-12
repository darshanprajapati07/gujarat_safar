import 'dart:math' as math;
import 'dart:ui';

import '../../../core/theme/app_colors.dart';
import '../../../models/region.dart';

/// Where each region's cloth patch sits on the journey map, in 0-1 units of
/// the map's width and height.
///
/// This is an ILLUSTRATION: six patches arranged roughly the way the regions
/// lie, with gaps between them. It never traces Gujarat's real outline or
/// any border, and must not be changed to do so (spec: no geographic map
/// data without a licensed, legally reviewed source).
class RegionPatch {
  const RegionPatch(this.rect, this.color, this.seed);

  /// Bounding box in 0-1 map units.
  final Rect rect;
  final Color color;

  /// Makes each patch's hand-cut edge different but stable.
  final int seed;

  Offset centerIn(Size size) => Offset(
        rect.center.dx * size.width,
        rect.center.dy * size.height,
      );

  /// A rounded, slightly uneven outline, like a hand-cut cloth patch.
  Path outline(Size size) {
    final Rect r = Rect.fromLTRB(
      rect.left * size.width,
      rect.top * size.height,
      rect.right * size.width,
      rect.bottom * size.height,
    );
    final math.Random random = math.Random(seed);
    const int points = 10;
    final List<Offset> p = <Offset>[];
    for (int i = 0; i < points; i++) {
      final double a = 2 * math.pi * i / points;
      // A squircle-like shape, wobbled up to 7%.
      final double c = math.cos(a);
      final double s = math.sin(a);
      final double k = 0.93 + random.nextDouble() * 0.07;
      final double x = c.sign * math.pow(c.abs(), 0.6) * k;
      final double y = s.sign * math.pow(s.abs(), 0.6) * k;
      p.add(Offset(
        r.center.dx + x * r.width / 2,
        r.center.dy + y * r.height / 2,
      ));
    }
    // Smooth closed curve through the points (Catmull-Rom as cubics).
    final Path path = Path()..moveTo(p[0].dx, p[0].dy);
    for (int i = 0; i < points; i++) {
      final Offset p0 = p[(i - 1 + points) % points];
      final Offset p1 = p[i];
      final Offset p2 = p[(i + 1) % points];
      final Offset p3 = p[(i + 2) % points];
      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }
    return path..close();
  }
}

abstract final class JourneyMapLayout {
  /// Height / width of the map.
  static const double aspect = 0.86;

  static const Map<Region, RegionPatch> patches = <Region, RegionPatch>{
    Region.kutch: RegionPatch(
      Rect.fromLTRB(0.02, 0.04, 0.50, 0.34),
      AppColors.terracotta,
      11,
    ),
    Region.northGujarat: RegionPatch(
      Rect.fromLTRB(0.54, 0.03, 0.96, 0.33),
      AppColors.gold,
      23,
    ),
    Region.saurashtra: RegionPatch(
      Rect.fromLTRB(0.04, 0.42, 0.50, 0.90),
      AppColors.maroon,
      37,
    ),
    Region.centralGujarat: RegionPatch(
      Rect.fromLTRB(0.53, 0.38, 0.75, 0.64),
      AppColors.green,
      41,
    ),
    Region.eastGujarat: RegionPatch(
      Rect.fromLTRB(0.77, 0.37, 0.98, 0.65),
      AppColors.blue,
      53,
    ),
    Region.southGujarat: RegionPatch(
      Rect.fromLTRB(0.55, 0.69, 0.92, 0.97),
      AppColors.darkMaroon,
      67,
    ),
  };
}
