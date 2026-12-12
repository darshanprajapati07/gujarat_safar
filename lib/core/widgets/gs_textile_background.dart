import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'textile/textile_painters.dart';
import 'textile/textile_tile.dart';

/// The Gujarat Safar background (spec sections 9, 10 and 45): warm cream
/// woven cloth with visible fine warp/weft threads and tiny gaps between them.
///
/// Recommended usage: wrap the whole Scaffold and make the Scaffold
/// transparent, so the cloth also shows behind the app bar and nav bar, and
/// each route carries its own opaque background during page transitions:
///
/// ```dart
/// GSTextileBackground(
///   child: Scaffold(
///     backgroundColor: Colors.transparent,
///     body: ...,
///   ),
/// )
/// ```
///
/// Until the tile is generated (a few frames on first launch) plain Cream is
/// shown, so nothing flashes.
class GSTextileBackground extends StatefulWidget {
  const GSTextileBackground({
    super.key,
    required this.child,
    this.showPattern = false,
    this.showBorder = false,
    this.patternOpacity = 0.12,
    this.textureOpacity = 1.0,
  }) : assert(patternOpacity >= 0 && patternOpacity <= 1),
       assert(textureOpacity >= 0 && textureOpacity <= 1);

  final Widget child;

  /// Bandhani-style dots in two opposite corners.
  final bool showPattern;

  /// Fine woven border stripes along the left and right edges.
  final bool showBorder;

  /// Strength of the corner dots (0-1).
  final double patternOpacity;

  /// Strength of the woven texture over the Cream base (0-1).
  /// 0 gives plain Cream; 1 is the full weave.
  final double textureOpacity;

  @override
  State<GSTextileBackground> createState() => _GSTextileBackgroundState();
}

class _GSTextileBackgroundState extends State<GSTextileBackground> {
  ui.Image? _tile;
  ui.Image? _corner;
  double _devicePixelRatio = 1;
  int? _loadedPitch;
  String? _cornerKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final int pitch = TextileTile.physicalPitch(_devicePixelRatio);
    if (pitch == _loadedPitch) return;
    _loadedPitch = pitch;
    TextileTile.load(_devicePixelRatio).then((ui.Image image) {
      // The cached image is shared app-wide: never dispose it here.
      if (!mounted || _loadedPitch != pitch) return;
      setState(() => _tile = image);
    });
    _loadCorner();
  }

  @override
  void didUpdateWidget(GSTextileBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadCorner();
  }

  void _loadCorner() {
    if (!widget.showPattern) return;
    final double dpr = _devicePixelRatio;
    final double opacity = widget.patternOpacity;
    final String key = '$dpr/$opacity';
    if (key == _cornerKey) return;
    _cornerKey = key;
    BandhaniCorner.load(dpr, opacity).then((ui.Image image) {
      // Shared app-wide like the tile: never dispose it here.
      if (!mounted || _cornerKey != key) return;
      setState(() => _corner = image);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            painter: TextilePainter(
              tile: _tile,
              devicePixelRatio: _devicePixelRatio,
              opacity: widget.textureOpacity,
            ),
          ),
        ),
        if (widget.showPattern)
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: BandhaniCornerPainter(corner: _corner),
              ),
            ),
          ),
        if (widget.showBorder)
          const IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: SelvedgePainter()),
            ),
          ),
        widget.child,
      ],
    );
  }
}
