import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import 'timing.dart';

/// Draws [path] as a round-capped stroke up to [drawn], a fraction of its
/// whole length, and travels along it on [timing] whenever [drawn] changes.
///
/// [path] is in a square [viewBox] of units that scales to [size], as an SVG
/// icon's does; [strokeWidth] is in the same units. With [from] set, the
/// stroke starts there when it first builds, so a mark can draw itself in.
/// Under reduced motion it jumps to [drawn].
class FortalDrawnStroke extends StatelessWidget {
  const FortalDrawnStroke({
    super.key,
    required this.path,
    required this.color,
    this.drawn = 1,
    this.from,
    this.timing = FortalTiming.enter,
    this.size = 24,
    this.viewBox = 24,
    this.strokeWidth = 2,
  });

  final Path path;
  final Color color;
  final double drawn;
  final double? from;
  final FortalTiming timing;
  final double size;
  final double viewBox;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return RemixReducedMotionBuilder(
      builder: (context, reduceMotion) =>
          _DrawnStroke(stroke: this, reduceMotion: reduceMotion),
    );
  }
}

class _DrawnStroke extends StatefulWidget {
  const _DrawnStroke({required this.stroke, required this.reduceMotion});

  final FortalDrawnStroke stroke;
  final bool reduceMotion;

  @override
  State<_DrawnStroke> createState() => _DrawnStrokeState();
}

class _DrawnStrokeState extends State<_DrawnStroke>
    with SingleTickerProviderStateMixin {
  late final FortalMotionClock _clock = FortalMotionClock(this, _handleFrame);
  late final FortalChannel _drawn = _clock.channel(
    widget.stroke.from ?? widget.stroke.drawn,
  );

  @override
  void initState() {
    super.initState();
    _retarget();
  }

  @override
  void didUpdateWidget(_DrawnStroke oldWidget) {
    super.didUpdateWidget(oldWidget);
    _retarget();
  }

  void _retarget() => _clock.animate(
    _drawn,
    widget.stroke.drawn,
    widget.stroke.timing,
    jump: widget.reduceMotion,
  );

  void _handleFrame() => setState(() {});

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stroke = widget.stroke;

    return CustomPaint(
      size: Size.square(stroke.size),
      painter: _StrokePainter(
        path: stroke.path,
        color: stroke.color,
        drawn: _drawn.value.clamp(0.0, 1.0),
        scale: stroke.size / stroke.viewBox,
        strokeWidth: stroke.strokeWidth,
      ),
    );
  }
}

class _StrokePainter extends CustomPainter {
  const _StrokePainter({
    required this.path,
    required this.color,
    required this.drawn,
    required this.scale,
    required this.strokeWidth,
  });

  final Path path;
  final Color color;
  final double drawn;
  final double scale;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (drawn <= 0) return;
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var remaining = total * drawn;
    final visible = Path();
    for (final PathMetric metric in metrics) {
      if (remaining <= 0) break;
      visible.addPath(metric.extractPath(0, remaining), Offset.zero);
      remaining -= metric.length;
    }
    canvas
      ..save()
      ..scale(scale)
      ..drawPath(
        visible,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_StrokePainter old) =>
      old.path != path ||
      old.color != color ||
      old.drawn != drawn ||
      old.scale != scale ||
      old.strokeWidth != strokeWidth;
}
