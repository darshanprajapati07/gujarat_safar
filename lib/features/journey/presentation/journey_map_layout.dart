import 'dart:math' as math;
import 'dart:ui';

import '../../../core/theme/app_colors.dart';
import '../../../models/region.dart';

/// A hand-drawn Gujarat for the journey map.
///
/// The outline is traced by hand through well-known coastal and border
/// points (longitude, latitude) and then given a hand-cut wobble. It is an
/// ARTISTIC ILLUSTRATION, not survey data: shapes and borders are
/// approximate and the map is not to scale. The screen says so under it.
/// Do not present it as an official map or use it for measurement.
abstract final class GujaratMapGeometry {
  // Traced clockwise from Sir Creek (west of Kutch).
  static const List<Offset> outline = <Offset>[
    // Kutch, along the north of the Great Rann.
    Offset(68.15, 23.75), Offset(68.75, 24.00), Offset(69.20, 24.25),
    Offset(70.00, 24.30), Offset(70.60, 24.35), Offset(71.05, 24.55),
    // North, along Rajasthan.
    Offset(71.60, 24.60), Offset(72.20, 24.65), Offset(72.60, 24.70),
    Offset(73.00, 24.50), Offset(73.30, 24.20), Offset(73.50, 23.95),
    Offset(73.90, 23.70), Offset(74.20, 23.45), Offset(74.45, 23.20),
    // East, along Madhya Pradesh.
    Offset(74.40, 22.85), Offset(74.20, 22.50), Offset(74.05, 22.20),
    Offset(73.90, 21.90),
    // South-east, along Maharashtra, down to the coast.
    Offset(74.10, 21.60), Offset(73.85, 21.35), Offset(73.90, 21.10),
    Offset(73.60, 20.90), Offset(73.80, 20.65), Offset(73.50, 20.35),
    Offset(73.10, 20.20), Offset(72.75, 20.15),
    // South coast, north to the head of the Gulf of Khambhat.
    Offset(72.90, 20.60), Offset(72.80, 21.00), Offset(72.65, 21.20),
    Offset(72.60, 21.60), Offset(72.55, 21.85), Offset(72.75, 22.20),
    Offset(72.60, 22.32),
    // Saurashtra coast, round the peninsula.
    Offset(72.30, 22.30), Offset(72.15, 21.80), Offset(72.20, 21.40),
    Offset(71.75, 21.05), Offset(71.35, 20.85), Offset(71.00, 20.73),
    Offset(70.40, 20.88), Offset(70.10, 21.10), Offset(69.60, 21.62),
    Offset(69.20, 21.95), Offset(68.95, 22.25), Offset(69.07, 22.47),
    // Gulf of Kutch: south shore in, north shore out.
    Offset(69.50, 22.40), Offset(70.05, 22.50), Offset(70.35, 22.75),
    Offset(70.55, 22.95), Offset(70.25, 23.00), Offset(69.75, 22.83),
    Offset(69.35, 22.82), Offset(69.00, 22.95), Offset(68.72, 23.20),
    Offset(68.50, 23.55),
  ];

  /// Zones that split the state into the app's six regions. Each is clipped
  /// to the outline; neighbouring zones share their edges exactly.
  static const Map<Region, List<Offset>> zones = <Region, List<Offset>>{
    Region.kutch: <Offset>[
      Offset(67, 25),
      Offset(71.15, 25),
      Offset(71.15, 23.75),
      Offset(70.8, 23.3),
      Offset(70.6, 23.0),
      Offset(70.4, 22.78),
      Offset(67, 22.78),
    ],
    Region.northGujarat: <Offset>[
      Offset(71.15, 25),
      Offset(75, 25),
      Offset(75, 23.7),
      Offset(73.9, 23.55),
      Offset(73.2, 23.3),
      Offset(72.4, 23.25),
      Offset(71.4, 23.2),
      Offset(70.8, 23.3),
      Offset(71.15, 23.75),
    ],
    Region.saurashtra: <Offset>[
      Offset(67, 22.78),
      Offset(70.4, 22.78),
      Offset(70.6, 23.0),
      Offset(70.8, 23.3),
      Offset(71.4, 23.2),
      Offset(71.9, 22.6),
      Offset(72.3, 22.2),
      Offset(72.3, 19),
      Offset(67, 19),
    ],
    Region.centralGujarat: <Offset>[
      Offset(71.4, 23.2),
      Offset(72.4, 23.25),
      Offset(73.2, 23.3),
      Offset(73.45, 22.7),
      Offset(73.75, 22.35),
      Offset(75, 22.35),
      Offset(75, 21.95),
      Offset(72.5, 21.95),
      Offset(72.3, 22.2),
      Offset(71.9, 22.6),
    ],
    Region.eastGujarat: <Offset>[
      Offset(73.2, 23.3),
      Offset(73.9, 23.55),
      Offset(75, 23.7),
      Offset(75, 22.35),
      Offset(73.75, 22.35),
      Offset(73.45, 22.7),
    ],
    Region.southGujarat: <Offset>[
      Offset(72.5, 21.95),
      Offset(75, 21.95),
      Offset(75, 19),
      Offset(72.3, 19),
      Offset(72.3, 22.2),
    ],
  };

  /// Per region: where its name, its visited knots and the thread sit, and
  /// how wide the name may be (fraction of map width).
  static const Map<Region, RegionMarks> marks = <Region, RegionMarks>{
    Region.kutch: RegionMarks(
      color: AppColors.terracotta,
      label: Offset(69.75, 23.62),
      knots: Offset(69.75, 23.34),
      thread: Offset(69.75, 23.12),
      labelWidth: 0.26,
    ),
    Region.northGujarat: RegionMarks(
      color: AppColors.gold,
      label: Offset(72.45, 24.12),
      knots: Offset(72.45, 23.84),
      thread: Offset(72.45, 23.58),
      labelWidth: 0.24,
    ),
    Region.saurashtra: RegionMarks(
      color: AppColors.maroon,
      label: Offset(70.75, 22.28),
      knots: Offset(70.75, 21.98),
      thread: Offset(70.75, 21.70),
      labelWidth: 0.26,
    ),
    Region.centralGujarat: RegionMarks(
      color: AppColors.green,
      label: Offset(72.85, 22.92),
      knots: Offset(72.85, 22.62),
      thread: Offset(72.85, 22.40),
      labelWidth: 0.17,
    ),
    Region.eastGujarat: RegionMarks(
      color: AppColors.blue,
      label: Offset(73.98, 23.12),
      knots: Offset(73.95, 22.78),
      thread: Offset(73.95, 22.56),
      labelWidth: 0.15,
    ),
    Region.southGujarat: RegionMarks(
      color: AppColors.darkMaroon,
      label: Offset(73.25, 21.30),
      knots: Offset(73.25, 20.98),
      thread: Offset(73.25, 20.70),
      labelWidth: 0.15,
    ),
  };

  /// Small wave marks in the sea (lon, lat), and where the sea is named.
  static const List<Offset> waves = <Offset>[
    Offset(68.55, 22.35),
    Offset(69.15, 21.25),
    Offset(68.60, 21.75),
    Offset(70.10, 20.55),
    Offset(71.60, 20.45),
    Offset(72.40, 20.90),
  ];
  static const Offset seaLabel = Offset(69.35, 20.75);

  static const double _minLon = 68.0;
  static const double _maxLon = 74.6;
  static const double _minLat = 20.0;
  static const double _maxLat = 24.85;

  /// Gujarat's mid latitude, to keep east-west distances in proportion.
  static final double _lonScale = math.cos(22.4 * math.pi / 180);

  /// Height / width of the map.
  static double get aspect =>
      (_maxLat - _minLat) / ((_maxLon - _minLon) * _lonScale);

  /// (lon, lat) → position on a map of [size].
  static Offset project(Offset lonLat, Size size) => Offset(
    (lonLat.dx - _minLon) / (_maxLon - _minLon) * size.width,
    (_maxLat - lonLat.dy) / (_maxLat - _minLat) * size.height,
  );
}

class RegionMarks {
  const RegionMarks({
    required this.color,
    required this.label,
    required this.knots,
    required this.thread,
    required this.labelWidth,
  });

  final Color color;
  final Offset label;
  final Offset knots;
  final Offset thread;
  final double labelWidth;
}

/// The map's paths for one size, built once and reused.
class GujaratMapShapes {
  GujaratMapShapes._(this.size, this.outline, this.regions);

  factory GujaratMapShapes.of(Size size) {
    final GujaratMapShapes? cached = _cache;
    if (cached != null && cached.size == size) return cached;
    final Path outline = _handCut(
      GujaratMapGeometry.outline
          .map((Offset p) => GujaratMapGeometry.project(p, size))
          .toList(),
      wobble: size.width * 0.004,
      seed: 7,
    );
    final Map<Region, Path> regions = <Region, Path>{
      for (final MapEntry<Region, List<Offset>> z
          in GujaratMapGeometry.zones.entries)
        z.key: Path.combine(
          PathOperation.intersect,
          outline,
          Path()..addPolygon(
            z.value
                .map((Offset p) => GujaratMapGeometry.project(p, size))
                .toList(),
            true,
          ),
        ),
    };
    return _cache = GujaratMapShapes._(size, outline, regions);
  }

  static GujaratMapShapes? _cache;

  final Size size;
  final Path outline;
  final Map<Region, Path> regions;

  Offset at(Offset lonLat) => GujaratMapGeometry.project(lonLat, size);

  /// The region under [point], if any.
  Region? regionAt(Offset point) {
    for (final MapEntry<Region, Path> e in regions.entries) {
      if (e.value.contains(point)) return e.key;
    }
    return null;
  }

  /// Splits each edge into short steps, nudges each step a little sideways
  /// (always the same way for the same seed), then joins them with a smooth
  /// curve: a hand-cut edge rather than a ruled one.
  static Path _handCut(
    List<Offset> corners, {
    required double wobble,
    required int seed,
  }) {
    final math.Random random = math.Random(seed);
    final List<Offset> pts = <Offset>[];
    final double step = math.max(4, wobble * 4);
    for (int i = 0; i < corners.length; i++) {
      final Offset a = corners[i];
      final Offset b = corners[(i + 1) % corners.length];
      final Offset d = b - a;
      final double len = d.distance;
      final int n = math.max(1, (len / step).round());
      final Offset normal = len == 0 ? Offset.zero : Offset(-d.dy, d.dx) / len;
      for (int k = 0; k < n; k++) {
        final double t = k / n;
        final double jitter = k == 0 ? 0 : (random.nextDouble() - 0.5) * wobble;
        pts.add(a + d * t + normal * jitter);
      }
    }
    final int m = pts.length;
    final Path path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 0; i < m; i++) {
      final Offset p0 = pts[(i - 1 + m) % m];
      final Offset p1 = pts[i];
      final Offset p2 = pts[(i + 1) % m];
      final Offset p3 = pts[(i + 2) % m];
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
