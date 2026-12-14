import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motif_colors.dart';

/// Pull to refresh with an Uttarayan kite (patang) instead of a spinner:
/// pulling down raises the kite on its string, and it flies while the
/// content refreshes. With animations off, the kite just appears and
/// stays still.
class GSKiteRefresh extends StatefulWidget {
  const GSKiteRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.semanticsLabel,
  });

  /// Shortest time the kite stays up, so a fast refresh is still visible.
  static const Duration minFlight = Duration(milliseconds: 900);

  final Future<void> Function() onRefresh;
  final Widget child;
  final String? semanticsLabel;

  @override
  State<GSKiteRefresh> createState() => _GSKiteRefreshState();
}

class _GSKiteRefreshState extends State<GSKiteRefresh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  double _pull = 0;
  bool _refreshing = false;
  RefreshIndicatorStatus? _status;

  static const double _full = 110;

  @override
  void dispose() {
    _fly.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    if (!MediaQuery.disableAnimationsOf(context)) _fly.repeat();
    final bool animate = !MediaQuery.disableAnimationsOf(context);
    try {
      // Cached content can refresh in a few milliseconds; keep the kite in
      // the air long enough to be seen as feedback.
      await Future.wait<void>(<Future<void>>[
        widget.onRefresh(),
        if (animate) Future<void>.delayed(GSKiteRefresh.minFlight),
      ]);
    } finally {
      if (mounted) {
        _fly.stop();
        setState(() {
          _refreshing = false;
          _pull = 0;
        });
      }
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is OverscrollNotification &&
        n.overscroll < 0 &&
        n.dragDetails != null) {
      setState(() => _pull = (_pull - n.overscroll).clamp(0, _full * 1.4));
    } else if (n is ScrollUpdateNotification &&
        n.metrics.pixels < n.metrics.minScrollExtent &&
        n.dragDetails != null) {
      // iOS-style bouncing physics report the pull as negative pixels.
      setState(
        () => _pull = (n.metrics.minScrollExtent - n.metrics.pixels).clamp(
          0,
          _full * 1.4,
        ),
      );
    } else if (n is ScrollEndNotification && !_refreshing) {
      if (_pull != 0) setState(() => _pull = 0);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bool show =
        _refreshing ||
        (_pull > 4 &&
            _status != RefreshIndicatorStatus.canceled &&
            _status != RefreshIndicatorStatus.done);
    return Stack(
      children: <Widget>[
        RefreshIndicator.noSpinner(
          onRefresh: _refresh,
          onStatusChange: (RefreshIndicatorStatus? s) =>
              setState(() => _status = s),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.child,
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: show ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Semantics(
                label: _refreshing ? widget.semanticsLabel : null,
                liveRegion: _refreshing,
                child: SizedBox(
                  height: _full,
                  child: AnimatedBuilder(
                    animation: _fly,
                    builder: (BuildContext context, Widget? child) =>
                        CustomPaint(
                          painter: KitePainter(
                            lift: _refreshing ? 1 : (_pull / _full).clamp(0, 1),
                            flight: _refreshing ? _fly.value : 0,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A patang on its string. [lift] 0..1 raises it from the bottom of the
/// box; [flight] 0..1 loops a gentle swoop while refreshing.
class KitePainter extends CustomPainter {
  const KitePainter({required this.lift, this.flight = 0});

  final double lift;
  final double flight;

  @override
  void paint(Canvas canvas, Size size) {
    if (lift <= 0) return;
    final double w = size.width;
    final double h = size.height;
    final double swoop = math.sin(flight * 2 * math.pi);
    final double k = 15 + 7 * lift; // half-diagonal of the kite
    final Offset kite = Offset(
      w / 2 + swoop * 26,
      h -
          8 -
          (h - 2 * k - 6) * Curves.easeOut.transform(lift) +
          math.cos(flight * 4 * math.pi) * 3,
    );
    final double tilt = -0.25 + swoop * 0.3;

    // String (manjha) from the bottom-left, sagging a little.
    final Offset hand = Offset(w * 0.18, h + 30);
    final Path string = Path()
      ..moveTo(hand.dx, hand.dy)
      ..quadraticBezierTo(
        (hand.dx + kite.dx) / 2,
        (hand.dy + kite.dy) / 2 + 18,
        kite.dx,
        kite.dy + k * 0.2,
      );
    canvas.drawPath(
      string,
      Paint()
        ..color = MotifColors.maroon.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    canvas.save();
    canvas.translate(kite.dx, kite.dy);
    canvas.rotate(tilt);
    final Path body = Path()
      ..moveTo(0, -k)
      ..lineTo(k, 0)
      ..lineTo(0, k)
      ..lineTo(-k, 0)
      ..close();
    canvas.drawPath(body, Paint()..color = MotifColors.marigold);
    // Two-colour patang: a contrasting top triangle and a centre patch.
    canvas.drawPath(
      Path()
        ..moveTo(0, -k)
        ..lineTo(k * 0.5, -k * 0.5)
        ..lineTo(-k * 0.5, -k * 0.5)
        ..close(),
      Paint()..color = MotifColors.maroon,
    );
    canvas.drawCircle(
      Offset.zero,
      k * 0.22,
      Paint()..color = MotifColors.peacock,
    );
    // Spine (kanni) and bow.
    final Paint stick = Paint()
      ..color = const Color(0xFF6B4433)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, -k), Offset(0, k), stick);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, k * 0.15), radius: k * 0.98),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      stick,
    );
    // Tail (phoomta).
    final Path tail = Path()
      ..moveTo(0, k)
      ..lineTo(-k * 0.35, k * 1.45)
      ..lineTo(k * 0.35, k * 1.45)
      ..close();
    canvas.drawPath(tail, Paint()..color = MotifColors.peacock);
    canvas.restore();
  }

  @override
  bool shouldRepaint(KitePainter old) =>
      old.lift != lift || old.flight != flight;
}
