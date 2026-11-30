part of 'resizable_panels.dart';

/// One pane of a [RemixResizablePanels].
@immutable
class RemixResizablePanel {
  /// Creates a pane. [minSize] and [maxSize] are logical pixels along the
  /// group's direction.
  const RemixResizablePanel({
    required this.child,
    required this.semanticLabel,
    this.minSize = 0,
    this.maxSize = double.infinity,
    this.collapsible = false,
  });

  /// The pane's content.
  final Widget child;

  /// Localized name of the pane. The handle after it announces this name.
  final String semanticLabel;

  /// The smallest extent the pane resizes to.
  final double minSize;

  /// The largest extent the pane resizes to.
  final double maxSize;

  /// Whether Enter on a neighboring handle can hide the pane.
  final bool collapsible;
}

/// A split view whose panes people resize through the handles between them.
///
/// Behavior, keyboard, and semantics come from [NakedResizablePanels]: each
/// handle is a focusable adjustable control, arrow keys move it, Home and End
/// take it to its limits, Enter hides or shows a collapsible pane, and a
/// pointer drag moves it with the pointer. This widget adds the frame, the
/// handle's line, grip and restore tab, the glide to a new layout after a key
/// press, and the fade of a pane's content while it closes.
///
/// Sizes are relative shares. Pass [sizes] and [onSizesChanged] to own them,
/// or leave [sizes] null and start from [initialSizes]. The group needs a
/// bounded extent along [direction].
///
/// ## Example
///
/// ```dart
/// RemixResizablePanels(
///   semanticLabel: 'Mail',
///   initialSizes: const [1, 3],
///   panels: const [
///     RemixResizablePanel(
///       semanticLabel: 'Folders',
///       minSize: 120,
///       child: FolderList(),
///     ),
///     RemixResizablePanel(semanticLabel: 'Messages', child: MessageList()),
///   ],
/// )
/// ```
class RemixResizablePanels extends StatefulWidget {
  const RemixResizablePanels({
    super.key,
    required this.panels,
    this.sizes,
    this.initialSizes,
    this.onSizesChanged,
    this.direction = Axis.horizontal,
    this.enabled = true,
    this.onResizeStart,
    this.onResizeEnd,
    this.semanticLabel,
    this.semanticFormatter,
    this.style = const ResizablePanelsStyler.create(),
    this.styleSpec,
  });

  static final styleFrom = ResizablePanelsStyler.new;

  /// The panes in reading order.
  final List<RemixResizablePanel> panels;

  /// The share of each pane, owned by the caller. A change glides unless a
  /// drag is under way.
  final List<double>? sizes;

  /// The starting shares when [sizes] is null. Defaults to equal shares.
  final List<double>? initialSizes;

  /// Receives every pane's share, adding up to 1, once per proposed layout.
  final ValueChanged<List<double>>? onSizesChanged;

  /// The axis the panes share. [Axis.horizontal] puts them side by side.
  final Axis direction;

  final bool enabled;

  /// Called with the handle's index when a pointer drag starts.
  final ValueChanged<int>? onResizeStart;

  /// Called with the handle's index when a pointer drag ends.
  final ValueChanged<int>? onResizeEnd;

  /// The localized accessible name of the group.
  final String? semanticLabel;

  /// Formats a handle's value for assistive technology. Defaults to the
  /// rounded percentage.
  final NakedResizableSemanticFormatter? semanticFormatter;

  final ResizablePanelsStyler style;

  /// Optional raw spec that bypasses fluent style resolution.
  final ResizablePanelsSpec? styleSpec;

  @override
  State<RemixResizablePanels> createState() => _RemixResizablePanelsState();
}

class _RemixResizablePanelsState extends State<RemixResizablePanels>
    with SingleTickerProviderStateMixin {
  late List<double> _ownSizes = _initialSizes();
  late List<NakedResizablePanel> _nakedPanels = _convertPanels();

  /// Each pane's extent in the last layout, which is where a glide starts.
  late List<double> _extents = List.filled(widget.panels.length, 0);

  /// A glide starts one frame in. A pane coming back from hidden then has
  /// room on the frame that commits the change, and a pane with no room has
  /// an empty rect that drops it from the semantics tree.
  static const double _glideLead = 1 / 60;

  Ticker? _ticker;
  _SizeGlide? _glide;
  double _glideSeconds = 0;
  List<double>? _layoutSizes;
  bool _dragging = false;

  // The motion values of the last build. A new layout arrives in a callback,
  // outside any build that could resolve them.
  AnimationConfig? _resizeMotion;
  AnimationConfig? _collapseMotion;
  bool _reduced = false;

  List<double> get _sizes => widget.sizes ?? _ownSizes;

  List<double> _initialSizes() =>
      widget.initialSizes ?? List<double>.filled(widget.panels.length, 1);

  List<NakedResizablePanel> _convertPanels() => [
    for (final panel in widget.panels)
      NakedResizablePanel(
        semanticLabel: panel.semanticLabel,
        minSize: panel.minSize,
        maxSize: panel.maxSize,
        collapsible: panel.collapsible,
        child: panel.child,
      ),
  ];

  @override
  void didUpdateWidget(RemixResizablePanels oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.panels, oldWidget.panels)) {
      _nakedPanels = _convertPanels();
    }
    if (widget.panels.length != oldWidget.panels.length) {
      _ownSizes = _initialSizes();
      _extents = List.filled(widget.panels.length, 0);
      _stopGlide();
    } else if (widget.sizes != null &&
        !listEquals(widget.sizes, oldWidget.sizes)) {
      _glideTo(widget.sizes!);
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  void _stopGlide() {
    _ticker?.stop();
    _glide = null;
    _layoutSizes = null;
  }

  /// Glides from the layout on screen to [target], or jumps when a drag is
  /// under way, motion is reduced, or the style names no motion.
  void _glideTo(List<double> target) {
    final shown = _extents.fold<double>(0, (sum, extent) => sum + extent);
    final targetTotal = target.fold<double>(0, (sum, share) => sum + share);
    if (_dragging || _reduced || shown <= 0 || targetTotal <= 0) {
      _stopGlide();

      return;
    }
    final from = [for (final extent in _extents) extent / shown];
    final to = [for (final share in target) share / targetTotal];
    final hides = [
      for (var i = 0; i < to.length; i++) (from[i] <= 0) != (to[i] <= 0),
    ].contains(true);
    final velocity = _glide?.velocityAt(_glideSeconds);
    final glide = _SizeGlide.start(
      config: hides ? _collapseMotion : _resizeMotion,
      from: from,
      velocity: velocity ?? List<double>.filled(to.length, 0),
      target: to,
    );
    _stopGlide();
    if (glide == null) return;
    _glide = glide;
    _glideSeconds = _glideLead;
    _layoutSizes = glide.at(_glideLead);
    (_ticker ??= createTicker(_tick)).start();
  }

  void _tick(Duration elapsed) {
    final glide = _glide;
    if (glide == null) return;
    final seconds =
        _glideLead + elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    setState(() {
      _glideSeconds = seconds;
      if (glide.isDone(seconds)) {
        _stopGlide();
      } else {
        _layoutSizes = glide.at(seconds);
      }
    });
  }

  void _handleSizesChanged(List<double> next) {
    if (widget.sizes == null) {
      setState(() {
        _ownSizes = next;
        _glideTo(next);
      });
    }
    widget.onSizesChanged?.call(next);
  }

  void _handleResizeStart(int handle) {
    setState(() {
      _dragging = true;
      _stopGlide();
    });
    widget.onResizeStart?.call(handle);
  }

  void _handleResizeEnd(int handle) {
    setState(() => _dragging = false);
    widget.onResizeEnd?.call(handle);
  }

  Widget _buildPanel(
    BuildContext context,
    NakedResizablePanelState panel,
    Widget child,
  ) {
    _extents[panel.index] = panel.extent;

    return Opacity(
      // A pane squeezed below its minimum, on its way to or from hidden,
      // fades with the room it has left.
      opacity: panel.minExtent > 0
          ? (panel.extent / panel.minExtent).clamp(0.0, 1.0)
          : (panel.isCollapsed ? 0 : 1),
      alwaysIncludeSemantics: true,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RemixStyleSpecBuilder<ResizablePanelsSpec>(
      style: widget.style,
      styleSpec: widget.styleSpec,
      builder: (context, spec) => RemixReducedMotionBuilder(
        builder: (context, reduced) {
          _resizeMotion = spec.resizeMotion;
          _collapseMotion = spec.collapseMotion;
          _reduced = reduced;
          final handleExtent = spec.handleExtent ?? 1;

          return RemixBoxAdapter(
            styleSpec: spec.container,
            child: NakedResizablePanels(
              panels: _nakedPanels,
              sizes: _sizes,
              layoutSizes: _layoutSizes,
              onSizesChanged: _handleSizesChanged,
              direction: widget.direction,
              handleExtent: handleExtent,
              handleHitExtent: spec.handleHitExtent ?? 24,
              enabled: widget.enabled,
              onResizeStart: _handleResizeStart,
              onResizeEnd: _handleResizeEnd,
              semanticLabel: widget.semanticLabel,
              semanticFormatter: widget.semanticFormatter,
              panelBuilder: _buildPanel,
              handleBuilder: (context, handle) => _ResizableHandle(
                handle: handle,
                style: spec.handle,
                extent: handleExtent,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ResizableHandle extends StatefulWidget {
  const _ResizableHandle({
    required this.handle,
    required this.style,
    required this.extent,
  });

  final NakedResizableHandleState handle;
  final Style<ResizableHandleSpec>? style;
  final double extent;

  @override
  State<_ResizableHandle> createState() => _ResizableHandleState();
}

class _ResizableHandleState extends State<_ResizableHandle> {
  late final WidgetStatesController _states = WidgetStatesController(
    _statesOf(widget.handle),
  );

  // Pressed means dragged: the look starts with the first movement and
  // holds after the pointer leaves the handle, until the release.
  static Set<WidgetState> _statesOf(NakedResizableHandleState handle) => {
    if (handle.isHovered) .hovered,
    if (handle.isFocused) .focused,
    if (handle.isDragging) .pressed,
    if (handle.isDisabled) .disabled,
  };

  @override
  void didUpdateWidget(_ResizableHandle oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _statesOf(widget.handle);
    for (final state in const <WidgetState>[
      .hovered,
      .focused,
      .pressed,
      .disabled,
    ]) {
      _states.update(state, next.contains(state));
    }
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  Widget _visuals(BuildContext context, ResizableHandleSpec spec) {
    final collapsed = widget.handle.collapsed;
    // Next to a hidden pane the hit area lies over the shown pane, so the
    // line sits on the edge it shares with the hidden one.
    final AlignmentGeometry lineAlignment = switch (collapsed) {
      null => Alignment.center,
      .before => AlignmentDirectional.centerStart,
      .after => AlignmentDirectional.centerEnd,
    };
    final pointsToEnd = collapsed == NakedResizablePanelSide.before;
    final restoreIcon = spec.restoreIcon.spec.icon;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Align(
          alignment: lineAlignment,
          child: SizedBox(
            width: widget.extent,
            height: double.infinity,
            child: RemixBoxAdapter(
              styleSpec: spec.container,
              containerEffects: spec.containerEffects,
            ),
          ),
        ),
        if (collapsed == null)
          Center(child: Box(styleSpec: spec.grip))
        else
          Align(
            alignment: lineAlignment,
            child: Padding(
              padding: pointsToEnd
                  ? EdgeInsetsDirectional.only(start: spec.restoreGap ?? 0)
                  : EdgeInsetsDirectional.only(end: spec.restoreGap ?? 0),
              child: Box(
                styleSpec: spec.restore,
                child: Transform.flip(
                  flipX:
                      pointsToEnd ==
                      (Directionality.of(context) == TextDirection.rtl),
                  child: restoreIcon == null
                      ? RemixPathIcon(
                          glyph: RemixPathGlyph.chevronRight,
                          styleSpec: spec.restoreIcon,
                        )
                      : StyledIcon(
                          icon: restoreIcon,
                          styleSpec: spec.restoreIcon,
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget result = FocusVisibilityScope(
      child: StyleBuilder<ResizableHandleSpec>(
        style: widget.style ?? const ResizableHandleStyler.create(),
        controller: _states,
        builder: _visuals,
      ),
    );
    // The handle is styled as a vertical line. A vertical group turns it, in
    // a fixed reading direction so the pane before stays on the top side.
    if (widget.handle.direction == Axis.vertical) {
      result = RotatedBox(
        quarterTurns: 1,
        child: Directionality(textDirection: TextDirection.ltr, child: result),
      );
    }

    return ExcludeSemantics(child: result);
  }
}
