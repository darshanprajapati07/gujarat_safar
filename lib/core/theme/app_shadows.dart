import 'package:flutter/painting.dart';

/// Shadow system (spec sections 11 and 30).
/// All shadows are tinted with Deep Brown (#3B2922), never pure black.
abstract final class AppShadows {
  static const List<BoxShadow> none = <BoxShadow>[];

  /// Standard card: blur 8, offset (0, 3), ~8% opacity.
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: Color(0x143B2922), blurRadius: 8, offset: Offset(0, 3)),
  ];

  /// Floating elements (sheets, menus).
  static const List<BoxShadow> raised = <BoxShadow>[
    BoxShadow(color: Color(0x1A3B2922), blurRadius: 16, offset: Offset(0, 6)),
  ];

  /// Upward shadow for bars pinned to the bottom edge.
  static const List<BoxShadow> bottomBar = <BoxShadow>[
    BoxShadow(color: Color(0x0F3B2922), blurRadius: 8, offset: Offset(0, -2)),
  ];
}
