import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'mixins/naked_mixins.dart';
import 'utilities/naked_state_scope.dart';
import 'utilities/state.dart';

/// One pane of a [NakedResizablePanels] group.
@immutable
class NakedResizablePanel {
  /// Creates a pane. [minSize] and [maxSize] are logical pixels along the
  /// group's [NakedResizablePanels.direction].
  const NakedResizablePanel({
    required this.child,
    required this.semanticLabel,
    this.minSize = 0,
    this.maxSize = double.infinity,
    this.collapsible = false,
  }) : assert(semanticLabel != ''),
       assert(minSize >= 0),
       assert(maxSize >= minSize);

  /// The pane's content.
  final Widget child;

  /// Localized name of the pane. The handle after this pane announces it,
  /// because that handle's value is this pane's share of the group.
  final String semanticLabel;

  /// The smallest extent the pane resizes to, in logical pixels.
  ///
  /// When the group is too small for every minimum, the minimums shrink
  /// in proportion.
  final double minSize;

  /// The largest extent the pane resizes to, in logical pixels.
  final double maxSize;

  /// Whether the pane can be hidden by taking a size of zero.
  final bool collapsible;
}

/// Which pane next to a handle is meant: the one before it or the one after
/// it in reading order.
enum NakedResizablePanelSide {
  /// The pane before the handle.
  before,

  /// The pane after the handle.
  after,
}

/// The layout of one pane, passed to [NakedResizablePanels.panelBuilder].
@immutable
class NakedResizablePanelState {
  /// Creates an immutable snapshot of a pane's layout.
  const NakedResizablePanelState({
    required this.index,
    required this.extent,
    required this.minExtent,
    required this.isCollapsed,
  });

  /// The pane's position in [NakedResizablePanels.panels].
  final int index;

  /// The pane's current extent along the group's direction.
  final double extent;

  /// The pane's minimum extent in the current layout. The content never
  /// lays out narrower than this; it clips instead.
  final double minExtent;

  /// Whether the pane is hidden. A hidden pane leaves focus traversal and
  /// the semantics tree.
  final bool isCollapsed;

  @override
  bool operator ==(Object other) =>
      other is NakedResizablePanelState &&
      other.index == index &&
      other.extent == extent &&
      other.minExtent == minExtent &&
      other.isCollapsed == isCollapsed;

  @override
  int get hashCode => Object.hash(index, extent, minExtent, isCollapsed);
}

/// The state of one handle of a [NakedResizablePanels] group.
///
/// Descendants of the handle read it with
/// `NakedState.of<NakedResizableHandleState>(context)`.
class NakedResizableHandleState extends NakedState {
  /// Creates an immutable snapshot of a handle's state.
  NakedResizableHandleState({
    required super.states,
    required this.index,
    required this.direction,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.isDragging,
    required this.collapsed,
  });

  /// The handle's position: it sits between panes [index] and `index + 1`.
  final int index;

  /// The direction the group lays its panes out in. The handle itself runs
  /// across it.
  final Axis direction;

  /// The share of the group the pane before the handle takes, from 0 to 1.
  final double value;

  /// The smallest [value] the handle can move to.
  final double minValue;

  /// The largest [value] the handle can move to.
  final double maxValue;

  /// Whether a pointer that went down on the handle has moved since.
  final bool isDragging;

  /// The hidden pane next to the handle, or null when both are shown.
  final NakedResizablePanelSide? collapsed;

  @override
  bool operator ==(Object other) =>
      other is NakedResizableHandleState &&
      setEquals(other.states, states) &&
      other.index == index &&
      other.direction == direction &&
      other.value == value &&
      other.minValue == minValue &&
      other.maxValue == maxValue &&
      other.isDragging == isDragging &&
      other.collapsed == collapsed;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(states),
    index,
    direction,
    value,
    minValue,
    maxValue,
    isDragging,
    collapsed,
  );
}

/// Builds the visuals of one handle. The result fills the handle's hit area,
/// which is wider than the gap the layout reserves for it.
typedef NakedResizableHandleBuilder =
    Widget Function(BuildContext context, NakedResizableHandleState state);

/// Wraps one pane's content, for example to fade it while it closes.
typedef NakedResizablePanelBuilder =
    Widget Function(
      BuildContext context,
      NakedResizablePanelState state,
      Widget child,
    );

/// Formats a handle's value for assistive technology.
typedef NakedResizableSemanticFormatter =
    String Function(NakedResizableHandleState state);

/// Headless split view: panes share one axis and people resize them through
/// the handles between them.
///
/// It follows the WAI-ARIA window splitter pattern. Each handle is a focusable
/// adjustable control whose value is the share of the pane before it. Arrow
/// keys along [direction] move the handle by [keyboardStep] (Shift takes
/// [largeKeyboardStep]), Home and End move it to its limits, and Enter hides
/// or restores a [NakedResizablePanel.collapsible] pane. A pointer drag moves
/// the handle with the pointer. A resize only moves space between the two
/// panes next to the handle.
///
/// Sizes are relative shares, one per pane; they need not add up to 1. Pass
/// [sizes] and handle [onSizesChanged] to own them, or leave [sizes] null and
/// let the widget keep them, starting from [initialSizes]. A size of zero
/// hides a collapsible pane.
///
/// The group needs a bounded extent along [direction].
///
/// ```dart
/// NakedResizablePanels(
///   semanticLabel: 'Mail',
///   panels: const [
///     NakedResizablePanel(
///       semanticLabel: 'Folders',
///       minSize: 120,
///       child: FolderList(),
///     ),
///     NakedResizablePanel(semanticLabel: 'Messages', child: MessageList()),
///   ],
///   initialSizes: const [1, 3],
///   handleBuilder: (context, state) => Center(
///     child: ColoredBox(
///       color: state.isFocused ? Colors.blue : Colors.grey,
///       child: const SizedBox(width: 1, height: double.infinity),
///     ),
///   ),
/// )
/// ```
class NakedResizablePanels extends StatefulWidget {
  /// Creates a group of resizable panes.
  const NakedResizablePanels({
    super.key,
    required this.panels,
    required this.handleBuilder,
    this.sizes,
    this.initialSizes,
    this.onSizesChanged,
    this.layoutSizes,
    this.direction = Axis.horizontal,
    this.handleExtent = 1,
    this.handleHitExtent = 24,
    this.keyboardStep = 16,
    this.largeKeyboardStep = 64,
    this.enabled = true,
    this.onResizeStart,
    this.onResizeEnd,
    this.panelBuilder,
    this.mouseCursor,
    this.semanticLabel,
    this.semanticFormatter,
    this.excludeSemantics = false,
  }) : assert(panels.length > 0),
       assert(sizes == null || sizes.length == panels.length),
       assert(initialSizes == null || initialSizes.length == panels.length),
       assert(layoutSizes == null || layoutSizes.length == panels.length),
       assert(handleExtent >= 0),
       assert(handleHitExtent >= handleExtent),
       assert(keyboardStep > 0),
       assert(largeKeyboardStep > 0);

  /// The panes in reading order.
  final List<NakedResizablePanel> panels;

  /// Builds each handle's visuals.
  final NakedResizableHandleBuilder handleBuilder;

  /// The caller-owned share of each pane. When non-null the widget shows
  /// exactly these (fitted to the panes' limits) and a declined
  /// [onSizesChanged] leaves the layout where it is.
  final List<double>? sizes;

  /// The starting shares when [sizes] is null. Defaults to equal shares.
  final List<double>? initialSizes;

  /// Called with every pane's share, adding up to 1, each time a drag, a key
  /// or an assistive action proposes a new layout.
  final ValueChanged<List<double>>? onSizesChanged;

  /// Shares to lay the panes out at while a styling layer animates toward
  /// [sizes]. Interaction and semantics always read [sizes]. These are used
  /// as given and are not fitted to the panes' limits, so a pane can pass
  /// through extents below its minimum on its way to or from zero.
  final List<double>? layoutSizes;

  /// The axis the panes share. [Axis.horizontal] puts them side by side.
  final Axis direction;

  /// The gap the layout reserves between two panes, where the handle's line
  /// is drawn.
  final double handleExtent;

  /// The extent of each handle's hit area, centred on its gap. It overlaps
  /// the panes on both sides. Next to a hidden pane the hit area starts at
  /// the gap and lies over the shown pane only.
  final double handleHitExtent;

  /// How far an arrow key moves a handle, in logical pixels.
  final double keyboardStep;

  /// How far an arrow key moves a handle while Shift is held.
  final double largeKeyboardStep;

  /// Whether the handles respond to input.
  final bool enabled;

  /// Called with the handle's index when a pointer that went down on it
  /// first moves. A press that never moves starts nothing.
  final ValueChanged<int>? onResizeStart;

  /// Called with the handle's index when a pointer drag ends or is cancelled.
  /// Not called when the group leaves the tree in the middle of a drag.
  final ValueChanged<int>? onResizeEnd;

  /// Wraps each pane's content.
  final NakedResizablePanelBuilder? panelBuilder;

  /// The cursor over an enabled handle. Defaults to the resize cursor for
  /// [direction].
  final MouseCursor? mouseCursor;

  /// Localized name of the group.
  final String? semanticLabel;

  /// Formats a handle's value. Defaults to the rounded percentage.
  final NakedResizableSemanticFormatter? semanticFormatter;

  /// Whether to leave the handles and the group out of the semantics tree.
  /// The panes' own semantics stay.
  final bool excludeSemantics;

  @override
  State<NakedResizablePanels> createState() => _NakedResizablePanelsState();
}

/// The resolved pixel layout of a group and the moves a handle can make in it.
///
/// Every move changes only the two panes next to the handle, so the rest of
/// the layout never shifts under the pointer.
@immutable
class _PanelLayout {
  const _PanelLayout._(
    this.extents,
    this.mins,
    this.maxes,
    this.collapsed,
    this.collapsible,
  );

  /// Fits [shares] into [available] pixels within each pane's limits.
  factory _PanelLayout.fit(
    List<double> shares,
    List<NakedResizablePanel> panels,
    double available,
  ) {
    final count = panels.length;
    final minTotal = panels.fold<double>(0, (sum, p) => sum + p.minSize);
    final minScale = minTotal > available && minTotal > 0
        ? available / minTotal
        : 1.0;
    final mins = [for (final p in panels) p.minSize * minScale];
    final maxes = [
      for (var i = 0; i < count; i++) math.max(mins[i], panels[i].maxSize),
    ];
    final collapsed = [
      for (var i = 0; i < count; i++) panels[i].collapsible && shares[i] <= 0,
    ];
    final extents = List<double>.filled(count, 0);

    // The flex algorithm: hand out the room by share, freeze whichever panes
    // break a limit in the dominant direction, and repeat with the rest.
    final free = [
      for (var i = 0; i < count; i++)
        if (!collapsed[i]) i,
    ];
    var room = available;
    while (free.isNotEmpty) {
      final shareTotal = free.fold<double>(
        0,
        (sum, i) => sum + math.max(0, shares[i]),
      );
      var violation = 0.0;
      for (final i in free) {
        final wanted = shareTotal > 0
            ? room * math.max(0, shares[i]) / shareTotal
            : room / free.length;
        extents[i] = wanted.clamp(mins[i], maxes[i]);
        violation += extents[i] - wanted;
      }
      if (violation.abs() < precisionErrorTolerance) break;
      final frozen = [
        for (final i in free)
          if (violation > 0 ? extents[i] <= mins[i] : extents[i] >= maxes[i]) i,
      ];
      for (final i in frozen) {
        room -= extents[i];
        free.remove(i);
      }
      // Every pane at its maximum with room left over: the last shown pane
      // takes the rest, because the group has to stay full.
      if (free.isEmpty && room > precisionErrorTolerance) {
        final last = collapsed.lastIndexOf(false);
        if (last >= 0) extents[last] += room;
      }
    }

    return _PanelLayout._(extents, mins, maxes, collapsed, [
      for (final p in panels) p.collapsible,
    ]);
  }

  final List<double> extents;
  final List<double> mins;
  final List<double> maxes;
  final List<bool> collapsed;
  final List<bool> collapsible;

  double get total => extents.fold(0, (sum, extent) => sum + extent);

  NakedResizablePanelSide? collapsedAt(int handle) => collapsed[handle]
      ? NakedResizablePanelSide.before
      : collapsed[handle + 1]
      ? NakedResizablePanelSide.after
      : null;

  double _pair(int handle) => extents[handle] + extents[handle + 1];

  /// The smallest extent the pane before [handle] can take while both stay
  /// shown.
  double lowerLimit(int handle) =>
      math.max(mins[handle], _pair(handle) - maxes[handle + 1]);

  /// The largest extent the pane before [handle] can take while both stay
  /// shown.
  double upperLimit(int handle) =>
      math.min(maxes[handle], _pair(handle) - mins[handle + 1]);

  /// The same layout with the pane before [handle] at [before] and the pane
  /// on the [hidden] side, if any, marked as hidden.
  _PanelLayout _withBefore(
    int handle,
    double before,
    NakedResizablePanelSide? hidden,
  ) {
    final next = List<double>.of(extents)
      ..[handle] = before
      ..[handle + 1] = _pair(handle) - before;
    final nextCollapsed = List<bool>.of(collapsed)
      ..[handle] = hidden == NakedResizablePanelSide.before
      ..[handle + 1] = hidden == NakedResizablePanelSide.after;

    return _PanelLayout._(next, mins, maxes, nextCollapsed, collapsible);
  }

  /// Moves [handle] so the pane before it takes [target], within both
  /// panes' limits. A hidden pane stays hidden until [target] reaches its
  /// minimum, then follows.
  _PanelLayout moveTo(int handle, double target) {
    final lo = lowerLimit(handle), hi = upperLimit(handle);
    if (lo > hi) return this;
    switch (collapsedAt(handle)) {
      case null:
        return _withBefore(handle, target.clamp(lo, hi), null);
      case NakedResizablePanelSide.before:
        return target < lo
            ? this
            : _withBefore(handle, target.clamp(lo, hi), null);
      case NakedResizablePanelSide.after:
        return target > hi
            ? this
            : _withBefore(handle, target.clamp(lo, hi), null);
    }
  }

  /// Moves [handle] one [step]; [forward] grows the pane before it. A step
  /// past a limit hides the pane it runs into when that pane allows it, and
  /// a step out of a hidden pane opens it at its minimum or by one step
  /// when the minimum is zero.
  _PanelLayout stepped(int handle, bool forward, double step) {
    final side = collapsedAt(handle);
    final before = extents[handle];
    if (side != null) {
      return forward == (side == NakedResizablePanelSide.before)
          ? restore(handle, step: step)
          : this;
    }
    if (!forward && before <= lowerLimit(handle) + precisionErrorTolerance) {
      return collapse(handle, NakedResizablePanelSide.before);
    }
    if (forward && before >= upperLimit(handle) - precisionErrorTolerance) {
      return collapse(handle, NakedResizablePanelSide.after);
    }

    return moveTo(handle, before + (forward ? step : -step));
  }

  bool canCollapse(int handle, NakedResizablePanelSide side) {
    if (collapsedAt(handle) != null) return false;
    final hidden = side == NakedResizablePanelSide.before ? handle : handle + 1;
    final other = side == NakedResizablePanelSide.before ? handle + 1 : handle;

    return collapsible[hidden] &&
        _pair(handle) <= maxes[other] + precisionErrorTolerance;
  }

  /// Hides the pane on [side] of [handle]; its neighbour takes the room.
  _PanelLayout collapse(int handle, NakedResizablePanelSide side) =>
      !canCollapse(handle, side)
      ? this
      : _withBefore(
          handle,
          side == NakedResizablePanelSide.before ? 0 : _pair(handle),
          side,
        );

  /// Restores the remembered [extent] or opens at the first feasible size.
  /// Zero would leave the pane hidden, so use one [step] for an arrow or
  /// share the pair equally for an explicit restore.
  _PanelLayout restore(int handle, {double? extent, double? step}) {
    final side = collapsedAt(handle);
    final lo = lowerLimit(handle), hi = upperLimit(handle);
    if (side == null || lo > hi) return this;
    final pair = _pair(handle);
    final before = side == NakedResizablePanelSide.before;
    final minimum = before ? lo : pair - hi;
    final size = extent ?? (minimum > 0 ? minimum : step ?? pair / 2);

    return _withBefore(
      handle,
      (before ? size : pair - size).clamp(lo, hi),
      null,
    );
  }
}

class _Drag {
  _Drag(this.handle, this.origin, this.start);

  final int handle;

  /// Whether the pointer has moved since it went down. A press that never
  /// moves is not a resize.
  bool moved = false;

  /// Pointer position along the axis at pointer down, in global coordinates.
  final double origin;

  /// The layout at pointer down. Every update is computed from it, so a
  /// declined update never accumulates drift.
  final _PanelLayout start;
}

class _NakedResizablePanelsState extends State<NakedResizablePanels> {
  late List<double> _sizes = _initialSizes();
  double _available = 0;
  _Drag? _drag;

  /// The extent each pane had when it was last hidden, by pane index.
  final Map<int, double> _extentBeforeCollapse = {};

  bool get _dragging => _drag?.moved ?? false;

  List<double> get _effectiveSizes => widget.sizes ?? _sizes;

  List<double> _initialSizes() =>
      widget.initialSizes ?? List<double>.filled(widget.panels.length, 1);

  @override
  void didUpdateWidget(NakedResizablePanels oldWidget) {
    super.didUpdateWidget(oldWidget);
    final countChanged = widget.panels.length != oldWidget.panels.length;
    if (countChanged) {
      _sizes = _initialSizes();
      _extentBeforeCollapse.clear();
    }
    if (countChanged || !widget.enabled) _endDrag(deferCallback: true);
  }

  _PanelLayout _layout() =>
      _PanelLayout.fit(_effectiveSizes, widget.panels, _available);

  /// Proposes [next] as the new layout. Returns whether it differs from the
  /// current one.
  bool _propose(_PanelLayout current, _PanelLayout next) {
    if (identical(current, next) || listEquals(current.extents, next.extents)) {
      return false;
    }
    final total = next.total;
    if (total <= 0) return false;
    for (var i = 0; i < next.extents.length; i++) {
      if (next.collapsed[i] && !current.collapsed[i]) {
        _extentBeforeCollapse[i] = current.extents[i];
      }
    }
    final shares = [for (final extent in next.extents) extent / total];
    if (widget.sizes == null) setState(() => _sizes = shares);
    widget.onSizesChanged?.call(shares);

    return true;
  }

  double? _rememberedExtent(_PanelLayout layout, int handle) {
    final side = layout.collapsedAt(handle);
    if (side == null) return null;

    return _extentBeforeCollapse[side == NakedResizablePanelSide.before
        ? handle
        : handle + 1];
  }

  void _step(int handle, bool forward, double step) {
    final layout = _layout();
    _propose(layout, layout.stepped(handle, forward, step));
  }

  void _moveToLimit(int handle, {required bool upper}) {
    final layout = _layout();
    if (layout.collapsedAt(handle) != null) return;
    _propose(
      layout,
      layout.moveTo(
        handle,
        upper ? layout.upperLimit(handle) : layout.lowerLimit(handle),
      ),
    );
  }

  bool _canToggle(int handle) =>
      widget.panels[handle].collapsible ||
      widget.panels[handle + 1].collapsible;

  void _restore(int handle) {
    final layout = _layout();
    _propose(
      layout,
      layout.restore(handle, extent: _rememberedExtent(layout, handle)),
    );
  }

  void _collapse(int handle) {
    final layout = _layout();
    final before = layout.collapse(handle, NakedResizablePanelSide.before);
    _propose(
      layout,
      identical(before, layout)
          ? layout.collapse(handle, NakedResizablePanelSide.after)
          : before,
    );
  }

  void _toggle(int handle) {
    if (_layout().collapsedAt(handle) != null) {
      _restore(handle);
    } else {
      _collapse(handle);
    }
  }

  bool get _isRtlHorizontal =>
      widget.direction == Axis.horizontal &&
      Directionality.of(context) == TextDirection.rtl;

  KeyEventResult _handleKey(int handle, KeyEvent event) {
    if (!widget.enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final horizontal = widget.direction == Axis.horizontal;
    final backKey = horizontal
        ? (_isRtlHorizontal
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft)
        : LogicalKeyboardKey.arrowUp;
    final forwardKey = horizontal
        ? (_isRtlHorizontal
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight)
        : LogicalKeyboardKey.arrowDown;

    if (key == backKey || key == forwardKey) {
      _step(
        handle,
        key == forwardKey,
        keyboard.isShiftPressed
            ? widget.largeKeyboardStep
            : widget.keyboardStep,
      );
    } else if (key == LogicalKeyboardKey.home) {
      _moveToLimit(handle, upper: false);
    } else if (key == LogicalKeyboardKey.end) {
      _moveToLimit(handle, upper: true);
    } else if ((key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter) &&
        _canToggle(handle)) {
      // A held Enter would flip the pane open and shut.
      if (event is KeyDownEvent) _toggle(handle);
    } else {
      return KeyEventResult.ignored;
    }

    return KeyEventResult.handled;
  }

  double _alongAxis(Offset global) =>
      widget.direction == Axis.horizontal ? global.dx : global.dy;

  void _startDrag(int handle, Offset global) {
    _endDrag();
    _drag = _Drag(handle, _alongAxis(global), _layout());
  }

  void _updateDrag(Offset global) {
    final drag = _drag;
    if (drag == null) return;
    final travel = _alongAxis(global) - drag.origin;
    if (!drag.moved) {
      setState(() => drag.moved = true);
      widget.onResizeStart?.call(drag.handle);
    }
    final target =
        drag.start.extents[drag.handle] + (_isRtlHorizontal ? -travel : travel);
    _propose(_layout(), drag.start.moveTo(drag.handle, target));
  }

  void _endDrag({bool deferCallback = false}) {
    final drag = _drag;
    if (drag == null) return;
    _drag = null;
    if (!drag.moved) return;
    if (deferCallback) {
      // didUpdateWidget already triggers a build. Let the owner rebuild
      // safely in response to cancellation once this frame is complete.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onResizeEnd?.call(drag.handle);
      });
    } else {
      if (mounted) setState(() {});
      widget.onResizeEnd?.call(drag.handle);
    }
  }

  String _format(NakedResizableHandleState state) =>
      widget.semanticFormatter?.call(state) ??
      '${(state.value * 100).round()}%';

  Widget _buildPanel(int index, double extent, _PanelLayout layout) {
    final horizontal = widget.direction == Axis.horizontal;
    final panel = widget.panels[index];
    final collapsed = layout.collapsed[index];
    final contentExtent = math.max(extent, layout.mins[index]);
    final state = NakedResizablePanelState(
      index: index,
      extent: extent,
      minExtent: layout.mins[index],
      isCollapsed: collapsed,
    );
    // The first pane closes toward the start, so its content stays pinned
    // to the moving edge and slides out like a drawer instead of reflowing.
    final pinnedToEnd = index == 0 && widget.panels.length > 1;

    return SizedBox(
      width: horizontal ? extent : null,
      height: horizontal ? null : extent,
      child: ClipRect(
        child: OverflowBox(
          alignment: horizontal
              ? (pinnedToEnd
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart)
              : (pinnedToEnd ? Alignment.bottomCenter : Alignment.topCenter),
          minWidth: horizontal ? contentExtent : null,
          maxWidth: horizontal ? contentExtent : null,
          minHeight: horizontal ? null : contentExtent,
          maxHeight: horizontal ? null : contentExtent,
          child: ExcludeFocus(
            excluding: collapsed,
            child: ExcludeSemantics(
              excluding: collapsed,
              child: IgnorePointer(
                // Content under a moving handle must not flicker through
                // hover states.
                ignoring: collapsed || _dragging,
                child:
                    widget.panelBuilder?.call(context, state, panel.child) ??
                    panel.child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHandle(int handle, _PanelLayout layout, double offset) {
    final horizontal = widget.direction == Axis.horizontal;
    final total = math.max(layout.total, precisionErrorTolerance);
    final side = layout.collapsedAt(handle);
    final value = layout.extents[handle] / total;
    final lo = layout.lowerLimit(handle), hi = layout.upperLimit(handle);
    final stuck = lo > hi;
    // What one assistive step would announce, or null when it changes nothing.
    ({double value, NakedResizablePanelSide? collapsed})? step(bool forward) {
      final next = layout.stepped(handle, forward, widget.keyboardStep);

      return listEquals(next.extents, layout.extents)
          ? null
          : (
              value: next.extents[handle] / total,
              collapsed: next.collapsedAt(handle),
            );
    }

    final child = _Handle(
      index: handle,
      direction: widget.direction,
      value: value,
      // A hidden pane sits outside the open range, so the range widens to
      // include where the handle is.
      minValue: stuck ? value : math.min(lo / total, value),
      maxValue: stuck ? value : math.max(hi / total, value),
      collapsed: side,
      isDragging: _dragging && _drag?.handle == handle,
      enabled: widget.enabled,
      canToggle: _canToggle(handle),
      canCollapse:
          layout.canCollapse(handle, NakedResizablePanelSide.before) ||
          layout.canCollapse(handle, NakedResizablePanelSide.after),
      increased: step(true),
      decreased: step(false),
      semanticLabel: widget.panels[handle].semanticLabel,
      excludeSemantics: widget.excludeSemantics,
      format: _format,
      mouseCursor:
          widget.mouseCursor ??
          (horizontal
              ? SystemMouseCursors.resizeColumn
              : SystemMouseCursors.resizeRow),
      builder: widget.handleBuilder,
      onKeyEvent: (event) => _handleKey(handle, event),
      onStep: (forward) => _step(handle, forward, widget.keyboardStep),
      onCollapse: () => _collapse(handle),
      onRestore: () => _restore(handle),
      onDragStart: (global) => _startDrag(handle, global),
      onDragUpdate: _updateDrag,
      onDragEnd: _endDrag,
    );
    // Next to a hidden pane the whole hit area moves onto the shown pane:
    // the hidden side has no room for it, and may be the group's clipped edge.
    final start = switch (side) {
      null => offset + (widget.handleExtent - widget.handleHitExtent) / 2,
      NakedResizablePanelSide.before => offset,
      NakedResizablePanelSide.after =>
        offset + widget.handleExtent - widget.handleHitExtent,
    };

    return horizontal
        ? PositionedDirectional(
            key: ValueKey(handle),
            start: start,
            top: 0,
            bottom: 0,
            width: widget.handleHitExtent,
            child: child,
          )
        : Positioned(
            key: ValueKey(handle),
            top: start,
            left: 0,
            right: 0,
            height: widget.handleHitExtent,
            child: child,
          );
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.direction == Axis.horizontal;
    final count = widget.panels.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final main = horizontal ? constraints.maxWidth : constraints.maxHeight;
        final cross = horizontal ? constraints.maxHeight : constraints.maxWidth;
        if (!main.isFinite) {
          throw FlutterError.fromParts([
            ErrorSummary(
              'NakedResizablePanels needs a bounded '
              '${horizontal ? 'width' : 'height'}.',
            ),
            ErrorHint(
              'The panes share the room the group is given. Wrap the group '
              'in a SizedBox or an Expanded.',
            ),
          ]);
        }
        _available = math.max(0, main - widget.handleExtent * (count - 1));
        final layout = _layout();
        final raw = widget.layoutSizes;
        final rawTotal = raw?.fold<double>(0, (sum, s) => sum + s) ?? 0;
        final extents = raw != null && rawTotal > 0
            ? [for (final share in raw) _available * share / rawTotal]
            : layout.extents;

        final handles = <Widget>[];
        var offset = 0.0;
        for (var i = 0; i < count - 1; i++) {
          offset += extents[i];
          handles.add(_buildHandle(i, layout, offset));
          offset += widget.handleExtent;
        }

        Widget result = Stack(
          children: [
            Flex(
              direction: widget.direction,
              crossAxisAlignment: cross.isFinite
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < count; i++) ...[
                  if (i > 0)
                    SizedBox(
                      width: horizontal ? widget.handleExtent : null,
                      height: horizontal ? null : widget.handleExtent,
                    ),
                  _buildPanel(i, extents[i], layout),
                ],
              ],
            ),
            ...handles,
          ],
        );
        if (!widget.excludeSemantics) {
          result = Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.semanticLabel,
            child: result,
          );
        }

        return result;
      },
    );
  }
}

class _Handle extends StatefulWidget {
  const _Handle({
    required this.index,
    required this.direction,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.collapsed,
    required this.isDragging,
    required this.enabled,
    required this.canToggle,
    required this.canCollapse,
    required this.increased,
    required this.decreased,
    required this.semanticLabel,
    required this.excludeSemantics,
    required this.format,
    required this.mouseCursor,
    required this.builder,
    required this.onKeyEvent,
    required this.onStep,
    required this.onCollapse,
    required this.onRestore,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final int index;
  final Axis direction;
  final double value;
  final double minValue;
  final double maxValue;
  final NakedResizablePanelSide? collapsed;
  final bool isDragging;
  final bool enabled;
  final bool canToggle;
  final bool canCollapse;
  final ({double value, NakedResizablePanelSide? collapsed})? increased;
  final ({double value, NakedResizablePanelSide? collapsed})? decreased;
  final String semanticLabel;
  final bool excludeSemantics;
  final NakedResizableSemanticFormatter format;
  final MouseCursor mouseCursor;
  final NakedResizableHandleBuilder builder;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;
  final ValueChanged<bool> onStep;
  final VoidCallback onCollapse;
  final VoidCallback onRestore;
  final ValueChanged<Offset> onDragStart;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback onDragEnd;

  @override
  State<_Handle> createState() => _HandleState();
}

class _HandleState extends State<_Handle> with WidgetStatesMixin<_Handle> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'NakedResizableHandle');

  @override
  void initializeWidgetStates() {
    updateDisabledState(!widget.enabled);
  }

  @override
  void didUpdateWidget(_Handle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      syncWidgetStates();
      if (!widget.enabled) {
        updateState(WidgetState.hovered, false);
        updateState(WidgetState.pressed, false);
      }
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  NakedResizableHandleState _state([
    ({double value, NakedResizablePanelSide? collapsed})? other,
  ]) => NakedResizableHandleState(
    states: {...widgetStates, if (widget.isDragging) WidgetState.dragged},
    index: widget.index,
    direction: widget.direction,
    value: other?.value ?? widget.value,
    minValue: widget.minValue,
    maxValue: widget.maxValue,
    isDragging: widget.isDragging,
    collapsed: other == null ? widget.collapsed : other.collapsed,
  );

  Widget _withSemantics(NakedResizableHandleState state, Widget child) {
    final enabled = widget.enabled;
    final increased = widget.increased, decreased = widget.decreased;

    return Semantics(
      container: true,
      enabled: enabled,
      slider: true,
      focused: enabled ? _focusNode.hasFocus : null,
      expanded: widget.canToggle ? widget.collapsed == null : null,
      label: widget.semanticLabel,
      value: widget.format(state),
      minValue: '${(widget.minValue * 100).round()}',
      maxValue: '${(widget.maxValue * 100).round()}',
      increasedValue: increased == null
          ? null
          : widget.format(_state(increased)),
      decreasedValue: decreased == null
          ? null
          : widget.format(_state(decreased)),
      onIncrease: enabled && increased != null
          ? () => widget.onStep(true)
          : null,
      onDecrease: enabled && decreased != null
          ? () => widget.onStep(false)
          : null,
      onExpand: enabled && widget.collapsed != null ? widget.onRestore : null,
      onCollapse: enabled && widget.canCollapse ? widget.onCollapse : null,
      onFocus: enabled ? _focusNode.requestFocus : null,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final horizontal = widget.direction == Axis.horizontal;
    final state = _state();

    Widget result = NakedStateScope<NakedResizableHandleState>(
      value: state,
      child: Builder(builder: (context) => widget.builder(context, state)),
    );
    if (!widget.excludeSemantics) result = _withSemantics(state, result);

    void onStart(DragStartDetails details) =>
        widget.onDragStart(details.globalPosition);
    void onUpdate(DragUpdateDetails details) =>
        widget.onDragUpdate(details.globalPosition);
    void onEnd(DragEndDetails _) => widget.onDragEnd();

    return MouseRegion(
      cursor: enabled ? widget.mouseCursor : MouseCursor.defer,
      onEnter: enabled ? (_) => updateState(WidgetState.hovered, true) : null,
      onExit: enabled ? (_) => updateState(WidgetState.hovered, false) : null,
      child: Listener(
        onPointerDown: enabled
            ? (_) {
                updateState(WidgetState.pressed, true);
                _focusNode.requestFocus();
              }
            : null,
        onPointerUp: (_) => updateState(WidgetState.pressed, false),
        onPointerCancel: (_) => updateState(WidgetState.pressed, false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          // The drag is measured from where the pointer went down, so the
          // handle stays under the pointer once the gesture is recognized.
          dragStartBehavior: DragStartBehavior.down,
          // A tap recognizer would delay every drag by the touch slop, so it
          // only joins while there is a hidden pane to bring back.
          onTap: enabled && widget.collapsed != null ? widget.onRestore : null,
          onHorizontalDragStart: enabled && horizontal ? onStart : null,
          onHorizontalDragUpdate: enabled && horizontal ? onUpdate : null,
          onHorizontalDragEnd: enabled && horizontal ? onEnd : null,
          onHorizontalDragCancel: enabled && horizontal
              ? widget.onDragEnd
              : null,
          onVerticalDragStart: enabled && !horizontal ? onStart : null,
          onVerticalDragUpdate: enabled && !horizontal ? onUpdate : null,
          onVerticalDragEnd: enabled && !horizontal ? onEnd : null,
          onVerticalDragCancel: enabled && !horizontal
              ? widget.onDragEnd
              : null,
          child: Focus(
            focusNode: _focusNode,
            canRequestFocus: enabled,
            skipTraversal: !enabled,
            includeSemantics: false,
            onFocusChange: (focused) =>
                updateState(WidgetState.focused, focused),
            onKeyEvent: (_, event) => widget.onKeyEvent(event),
            child: result,
          ),
        ),
      ),
    );
  }
}
