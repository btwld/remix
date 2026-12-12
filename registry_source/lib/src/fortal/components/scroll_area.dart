import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

/// Which axes a [FortalScrollArea] decorates.
enum FortalScrollAreaOrientation { vertical, horizontal, both }

/// When a [FortalScrollArea] shows its scrollbars.
enum FortalScrollbars {
  /// While scrolling, while the pointer is over the area, and for
  /// [FortalScrollArea.hideDelay] after scrolling stops.
  auto,

  /// Whenever the content overflows.
  always,
}

/// Thin overlay scrollbars and proportional edge fades over a scrollable.
///
/// [child] is the caller's scrollable and keeps all of its behaviour:
/// wheel, touch, keyboard, thumb drag and track paging are Flutter's own.
/// Give the scrollable the same [controller]; for
/// [FortalScrollAreaOrientation.both], nest a horizontal scrollable driven
/// by [horizontalController] inside the vertical one.
///
/// Each bar is a 5px pill of the foreground at 30%, 4px from the outer
/// edge, 3px short of each end and at least 28px long. Under the pointer or
/// while dragged it thickens to 7px and darkens to 46%. With both axes each
/// bar stops 13px short of the corner. Bars sit on the right and bottom
/// edges in either text direction.
///
/// [FortalScrollbars.auto] shows the bars while scrolling and while the
/// pointer is over the area, and hides them [hideDelay] after scrolling
/// stops, fading over 360ms. Under reduced motion they appear and hide at
/// once.
///
/// Each edge with content beyond it fades out over the hidden distance, up
/// to [fade] px, so the fade grows in with the first pixels of scroll. A
/// [fade] of 0 turns the fades off.
///
/// Under the theme's high contrast the bars are gray 10, and gray 11 under
/// the pointer, and the edges do not fade.
///
/// ```dart
/// FortalScrollArea(
///   controller: controller,
///   child: ListView(controller: controller, children: rows),
/// )
/// ```
class FortalScrollArea extends StatefulWidget {
  const FortalScrollArea({
    super.key,
    required this.controller,
    this.horizontalController,
    this.orientation = .vertical,
    this.fade = 28,
    this.scrollbars = .auto,
    this.hideDelay = const Duration(milliseconds: 900),
    this.semanticLabel,
    required this.child,
  }) : assert(fade >= 0),
       assert(
         (orientation == FortalScrollAreaOrientation.both) ==
             (horizontalController != null),
         'Pass horizontalController exactly when orientation is both.',
       );

  /// Drives the vertical bar, or the horizontal bar of a
  /// [FortalScrollAreaOrientation.horizontal] area.
  final ScrollController controller;

  /// Drives the horizontal bar of a [FortalScrollAreaOrientation.both] area.
  final ScrollController? horizontalController;

  final FortalScrollAreaOrientation orientation;

  /// The longest edge fade, in logical pixels.
  final double fade;

  final FortalScrollbars scrollbars;

  /// How long the bars stay after scrolling stops.
  final Duration hideDelay;

  /// Names the area as a region.
  final String? semanticLabel;

  final Widget child;

  @override
  State<FortalScrollArea> createState() => _FortalScrollAreaState();
}

class _FortalScrollAreaState extends State<FortalScrollArea> {
  final _edges = ValueNotifier(EdgeInsets.zero);
  bool _hovered = false;

  int get _maxDepth => widget.orientation == .both ? 1 : 0;

  bool _tracks(ScrollMetrics metrics, int depth) =>
      depth <= _maxDepth &&
      switch (widget.orientation) {
        .vertical => metrics.axis == Axis.vertical,
        .horizontal => metrics.axis == Axis.horizontal,
        .both => true,
      };

  bool _onMetrics(ScrollMetrics metrics, int depth) {
    if (!_tracks(metrics, depth)) return false;

    final before = metrics.extentBefore;
    final after = metrics.extentAfter;
    final edges = _edges.value;
    _edges.value = switch (metrics.axisDirection) {
      .down => edges.copyWith(top: before, bottom: after),
      .up => edges.copyWith(top: after, bottom: before),
      .right => edges.copyWith(left: before, right: after),
      .left => edges.copyWith(left: after, right: before),
    };

    return false;
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  void dispose() {
    _edges.dispose();
    super.dispose();
  }

  Widget _bar({
    required bool reduceMotion,
    required ScrollController controller,
    required Axis axis,
    required Widget child,
  }) {
    final highContrast = FortalTheme.maybeOf(context)?.highContrast ?? false;
    final rest = highContrast
        ? FortalTokens.gray10.resolve(context)
        : FortalTokens.gray12.resolve(context).withValues(alpha: _restAlpha);
    final active = highContrast
        ? FortalTokens.gray11.resolve(context)
        : FortalTokens.gray12.resolve(context).withValues(alpha: _activeAlpha);
    final corner = widget.orientation == .both ? _cornerGap : 0.0;
    bool isActive(Set<WidgetState> states) =>
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.dragged);

    return NakedScrollbar(
      controller: controller,
      thumbVisibility: widget.scrollbars == .always || _hovered,
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => isActive(states) ? active : rest,
      ),
      thickness: WidgetStateProperty.resolveWith(
        (states) => isActive(states) ? _activeThickness : _restThickness,
      ),
      radius: const Radius.circular(_activeThickness / 2),
      minThumbLength: _minThumb,
      mainAxisMargin: _endMargin,
      crossAxisMargin: _edgeInset,
      padding: axis == Axis.vertical
          ? EdgeInsets.only(bottom: corner)
          : EdgeInsets.only(right: corner),
      fadeDuration: reduceMotion ? Duration.zero : FortalMotion.considered,
      timeToFade: widget.hideDelay,
      scrollbarOrientation: axis == Axis.vertical
          ? ScrollbarOrientation.right
          : ScrollbarOrientation.bottom,
      notificationPredicate: (notification) =>
          notification.depth <= _maxDepth && notification.metrics.axis == axis,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    // High contrast keeps the edges sharp without replacing the scrollable.
    final fade = fortalThemeHighContrast(context) ? 0.0 : widget.fade;
    final content = NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _onMetrics(n.metrics, n.depth),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _onMetrics(n.metrics, n.depth),
        child: ValueListenableBuilder<EdgeInsets>(
          valueListenable: _edges,
          child: widget.child,
          builder: (context, edges, child) {
            Widget masked = child!;
            if (widget.orientation != .vertical) {
              masked = _EdgeFade(
                axis: Axis.horizontal,
                start: math.min(fade, edges.left),
                end: math.min(fade, edges.right),
                child: masked,
              );
            }
            if (widget.orientation != .horizontal) {
              masked = _EdgeFade(
                axis: Axis.vertical,
                start: math.min(fade, edges.top),
                end: math.min(fade, edges.bottom),
                child: masked,
              );
            }

            return masked;
          },
        ),
      ),
    );

    final area = RemixReducedMotionBuilder(
      builder: (context, reduceMotion) => switch (widget.orientation) {
        .vertical => _bar(
          reduceMotion: reduceMotion,
          controller: widget.controller,
          axis: Axis.vertical,
          child: content,
        ),
        .horizontal => _bar(
          reduceMotion: reduceMotion,
          controller: widget.controller,
          axis: Axis.horizontal,
          child: content,
        ),
        .both => _bar(
          reduceMotion: reduceMotion,
          controller: widget.controller,
          axis: Axis.vertical,
          child: _bar(
            reduceMotion: reduceMotion,
            controller: widget.horizontalController!,
            axis: Axis.horizontal,
            child: content,
          ),
        ),
      },
    );

    final label = widget.semanticLabel;

    return ScrollConfiguration(
      // The overlay bars replace the platform's own.
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: Semantics(container: label != null, label: label, child: area),
      ),
    );
  }
}

/// Keep the child in place even when both edges are sharp.
class _EdgeFade extends SingleChildRenderObjectWidget {
  const _EdgeFade({
    required this.axis,
    required this.start,
    required this.end,
    required super.child,
  });

  final Axis axis;
  final double start;
  final double end;

  bool get _enabled => start > 0 || end > 0;

  Shader _gradient(Rect rect) {
    final extent = axis == Axis.vertical ? rect.height : rect.width;
    final a = extent == 0 ? 0.0 : start / extent;
    final b = extent == 0 ? 0.0 : end / extent;

    return LinearGradient(
      begin: axis == Axis.vertical ? Alignment.topCenter : Alignment.centerLeft,
      end: axis == Axis.vertical
          ? Alignment.bottomCenter
          : Alignment.centerRight,
      colors: const [
        Color(0x00000000),
        Color(0xFF000000),
        Color(0xFF000000),
        Color(0x00000000),
      ],
      stops: [0, math.min(a, 0.5), math.max(1 - b, 0.5), 1],
    ).createShader(rect);
  }

  @override
  _RenderEdgeFade createRenderObject(BuildContext context) =>
      _RenderEdgeFade(_enabled, shaderCallback: _gradient);

  @override
  void updateRenderObject(BuildContext context, _RenderEdgeFade renderObject) {
    renderObject
      ..enabled = _enabled
      ..shaderCallback = _gradient;
  }
}

/// Skip the shader layer entirely when the fade is off.
class _RenderEdgeFade extends RenderShaderMask {
  _RenderEdgeFade(this._enabled, {required super.shaderCallback})
    : super(blendMode: BlendMode.dstIn);

  bool _enabled;

  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _enabled && super.alwaysNeedsCompositing;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_enabled) {
      super.paint(context, offset);
    } else {
      layer = null;
      if (child case final child?) context.paintChild(child, offset);
    }
  }
}

const _restThickness = 5.0;
const _activeThickness = 7.0;
const _restAlpha = 0.3;
const _activeAlpha = 0.46;
const _edgeInset = 4.0;
const _endMargin = 3.0;
const _cornerGap = 10.0;
const _minThumb = 28.0;
