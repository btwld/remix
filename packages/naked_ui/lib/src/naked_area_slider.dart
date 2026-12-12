import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'mixins/naked_mixins.dart';
import 'utilities/naked_state_scope.dart';
import 'utilities/state.dart';

/// Formats both axes of a [NakedAreaSlider] value for assistive technologies.
typedef NakedAreaSliderSemanticFormatterCallback =
    String Function(Offset value);

/// Names the two custom semantic actions that move the vertical axis.
///
/// Flutter gives a semantics node one increase and one decrease action, which
/// [NakedAreaSlider] spends on the horizontal axis. These labels name the
/// extra actions that reach the vertical one.
typedef NakedAreaSliderVerticalActionLabels = ({
  String increase,
  String decrease,
});

/// Marks the painted area whose bounds map pointer positions to values.
///
/// Place one inside [NakedAreaSlider.builder] when the painted area is inset
/// from the full hit target, for example by a margin, padding or border.
/// Without a marker, input uses the area slider's full bounds. This widget
/// adds no padding, painting, or gesture handling.
class NakedAreaSliderTrack extends StatelessWidget {
  /// Creates a geometry marker around the painted area.
  const NakedAreaSliderTrack({super.key, required this.child});

  /// The painted area, including its complete value span on both axes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_NakedAreaSliderTrackScope>();
    assert(
      scope != null,
      'NakedAreaSliderTrack must be inside NakedAreaSlider',
    );

    return KeyedSubtree(key: scope!.trackKey, child: child);
  }
}

class _NakedAreaSliderTrackScope extends InheritedWidget {
  const _NakedAreaSliderTrackScope({
    required this.trackKey,
    required super.child,
  });

  final GlobalKey trackKey;

  @override
  bool updateShouldNotify(_NakedAreaSliderTrackScope oldWidget) =>
      trackKey != oldWidget.trackKey;
}

/// Immutable view passed to [NakedAreaSlider.builder].
class NakedAreaSliderState extends NakedState {
  /// Creates an immutable snapshot of area slider state.
  NakedAreaSliderState({
    required super.states,
    required this.value,
    required this.textDirection,
    required this.isDragging,
  });

  /// Returns the nearest [NakedAreaSliderState] provided by [NakedStateScope].
  static NakedAreaSliderState of(BuildContext context) =>
      NakedState.of(context);

  /// Returns the nearest [NakedAreaSliderState] if available.
  static NakedAreaSliderState? maybeOf(BuildContext context) =>
      NakedState.maybeOf(context);

  /// The controlled value: `dx` runs from the start edge (0) to the end edge
  /// (1), `dy` from the bottom edge (0) to the top edge (1).
  final Offset value;

  /// The direction that decides which side the horizontal axis starts on.
  final TextDirection textDirection;

  /// Whether a pointer is setting the value.
  final bool isDragging;

  /// Where [value] sits inside the area, for placing a thumb with [Align].
  ///
  /// [Align] keeps the thumb inside the area, so at an edge the thumb's center
  /// sits one radius in from the value. Shift the thumb outward by its radius
  /// times this alignment to center it on the value.
  ///
  /// Right-to-left text mirrors the horizontal axis.
  Alignment get thumbAlignment {
    final visualX = textDirection == TextDirection.rtl
        ? 1 - value.dx
        : value.dx;

    return Alignment(visualX * 2 - 1, 1 - value.dy * 2);
  }

  @override
  List<Object?> get props => [...super.props, value, textDirection, isDragging];
}

/// A headless two-axis slider: one thumb that moves across an area.
///
/// The caller owns [value] and applies [onChanged] requests. Both axes are
/// fractions from 0 to 1: `dx` grows from the start edge to the end edge and
/// `dy` grows from the bottom edge to the top edge. Map them onto a domain,
/// such as saturation and brightness, at the call site.
///
/// A pointer sets the value where it lands and keeps setting it while it
/// moves; the area claims every drag that starts inside it. Positions map
/// across the widget's full bounds, or across a [NakedAreaSliderTrack] placed
/// in the builder when the painted area is inset. The area is one
/// focus stop. Arrow keys move one [step] per axis, Shift with an arrow key
/// and Page Up or Page Down move one [largeStep], and Home and End move to the
/// start and end of the horizontal axis. Right-to-left text mirrors the
/// horizontal axis for pointer and keyboard input alike.
///
/// Assistive technology sees one slider whose value comes from
/// [semanticFormatterCallback]. Its increase and decrease actions move the
/// horizontal axis; [verticalSemanticActionLabels] adds custom actions for
/// the vertical axis on platforms that support custom semantic actions.
///
/// ```dart
/// NakedAreaSlider(
///   value: Offset(saturation, brightness),
///   onChanged: (next) => setState(() {
///     saturation = next.dx;
///     brightness = next.dy;
///   }),
///   semanticLabel: 'Saturation and brightness',
///   builder: (context, state, child) => Align(
///     alignment: state.thumbAlignment,
///     child: const SizedBox.square(dimension: 20),
///   ),
/// )
/// ```
class NakedAreaSlider extends StatefulWidget {
  /// Creates a headless two-axis slider.
  const NakedAreaSlider({
    super.key,
    this.child,
    this.builder,
    required this.value,
    this.readInputValue,
    this.step = 0.01,
    this.largeStep = 0.1,
    this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.onHoverChange,
    this.onDragChange,
    this.onFocusChange,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.verticalSemanticActionLabels,
    this.excludeSemantics = false,
  }) : assert(step > 0 && step <= 1, 'step must be in (0, 1]'),
       assert(
         largeStep >= step && largeStep <= 1,
         'largeStep must be in [step, 1]',
       ),
       assert(
         child != null || builder != null,
         'Either child or builder must be provided',
       );

  /// The area's content when no [builder] is given.
  final Widget? child;

  /// Builds the area from the current [NakedAreaSliderState].
  final ValueWidgetBuilder<NakedAreaSliderState>? builder;

  /// The controlled value. Each axis is clamped to 0 through 1 when read.
  final Offset value;

  /// Reads the starting value for a pointer position, key or semantic action.
  ///
  /// Use this to include edits pending in another control or requests made
  /// since the last build. Only input invokes it. The builder and semantics
  /// always describe [value]. Without it, each new interaction uses [value].
  final ValueGetter<Offset>? readInputValue;

  /// The distance one arrow key press or semantic action moves, per axis.
  final double step;

  /// The distance Shift with an arrow key, Page Up, and Page Down move.
  final double largeStep;

  /// Called with each requested value. The area is read-only when null.
  final ValueChanged<Offset>? onChanged;

  /// Called with the current value when a pointer starts setting it.
  final ValueChanged<Offset>? onChangeStart;

  /// Called once when the pointer lifts, with the last requested value, or
  /// the starting value when nothing was requested.
  final ValueChanged<Offset>? onChangeEnd;

  /// Called when the area's hovered state changes.
  ///
  /// Changes caused by enabling or disabling the area under a stationary
  /// pointer are reported after the frame.
  final ValueChanged<bool>? onHoverChange;

  /// Called when a pointer starts or stops setting the value.
  final ValueChanged<bool>? onDragChange;

  /// Called when the area gains or loses focus.
  final ValueChanged<bool>? onFocusChange;

  /// Whether the area responds to input.
  final bool enabled;

  /// The cursor shown over an enabled area.
  final MouseCursor mouseCursor;

  /// An optional focus node the caller owns.
  final FocusNode? focusNode;

  /// Whether the area takes focus when it first builds.
  final bool autofocus;

  /// The accessible name, such as "Saturation and brightness".
  final String? semanticLabel;

  /// Formats the spoken value. Defaults to both axes as percentages.
  final NakedAreaSliderSemanticFormatterCallback? semanticFormatterCallback;

  /// Labels for the custom semantic actions that move the vertical axis.
  ///
  /// Null adds no custom actions.
  final NakedAreaSliderVerticalActionLabels? verticalSemanticActionLabels;

  /// Whether to remove the area from the semantics tree.
  final bool excludeSemantics;

  @override
  State<NakedAreaSlider> createState() => _NakedAreaSliderState();
}

class _NakedAreaSliderState extends State<NakedAreaSlider>
    with WidgetStatesMixin<NakedAreaSlider>, FocusNodeMixin<NakedAreaSlider> {
  final _trackKey = GlobalKey();
  final _inactiveNode = FocusNode(canRequestFocus: false, skipTraversal: true);
  late Offset _workingValue;
  Offset? _lastRequestedValue;
  Offset? _pointerStartValue;
  ValueChanged<Offset>? _pointerEndCallback;
  ValueChanged<bool>? _pointerDragCallback;
  bool _pointerInside = false;
  bool _reportedHover = false;

  bool get _isDragging => _pointerStartValue != null;

  bool get _isEnabled => widget.enabled && widget.onChanged != null;

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  Offset get _value => _clamp(widget.value);

  Offset _readInputValue() =>
      _clamp(widget.readInputValue?.call() ?? widget.value);

  @override
  FocusNode? get widgetProvidedNode => widget.focusNode;

  @override
  ValueChanged<bool> get onFocusChange =>
      (_) => _syncFocus();

  @override
  void dispose() {
    _inactiveNode.dispose();
    super.dispose();
  }

  @override
  void initializeWidgetStates() {
    updateDisabledState(!_isEnabled);
  }

  @override
  void didUpdateWidget(covariant NakedAreaSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    updateDisabledState(!_isEnabled);
    if (updateState(WidgetState.hovered, _pointerInside && _isEnabled)) {
      // MouseTracker updates stationary pointers in a post-frame callback.
      WidgetsBinding.instance.endOfFrame.then((_) => _reportHover());
    }
    if (!_isEnabled) {
      // The framework is mid-build here, so the end callbacks wait a frame.
      _finishPointerInteraction(deferCallbacks: true);
      // The scope records a request before Flutter applies primary focus.
      // Leave a focused builder child alone when the area becomes inactive.
      final node = effectiveFocusNode;
      if (node.enclosingScope?.focusedChild == node) {
        node.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
      }
    }
    if (oldWidget.focusNode != widget.focusNode) {
      // A replaced node can leave without notifying, for example when the
      // area is disabled in the same update and the hand-off is refused.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        FocusManager.instance.applyFocusChangesIfNeeded();
        _syncFocus();
      });
    }
  }

  void _setPointerInside(bool inside) {
    _pointerInside = inside;
    updateState(WidgetState.hovered, inside && _isEnabled);
    _reportHover();
  }

  // A rebuild and a pointer exit can change hover in the same frame.
  void _reportHover() {
    if (!mounted || isHovered == _reportedHover) return;
    _reportedHover = isHovered;
    widget.onHoverChange?.call(isHovered);
  }

  void _syncFocus() => updateFocusState(
    effectiveFocusNode.hasPrimaryFocus,
    widget.onFocusChange,
  );

  static Offset _clamp(Offset value) =>
      Offset(value.dx.clamp(0.0, 1.0), value.dy.clamp(0.0, 1.0));

  void _emit(Offset value) {
    if (value == _workingValue) return;
    _workingValue = value;
    _lastRequestedValue = value;
    widget.onChanged?.call(value);
  }

  Offset? _valueForPosition(Offset globalPosition) {
    final areaBox = context.findRenderObject() as RenderBox?;
    if (areaBox == null || !areaBox.hasSize) return null;
    final track = _trackKey.currentContext?.findRenderObject() as RenderBox?;
    final box = track != null && track.hasSize ? track : areaBox;
    if (box.size.isEmpty) return null;
    final position = box.globalToLocal(globalPosition);
    if (!position.isFinite) return null;
    // globalToLocal also returns the origin when the transform is singular.
    if (position == Offset.zero && box.getTransformTo(null).invert() == 0) {
      return null;
    }
    final x = position.dx / box.size.width;

    return _clamp(
      Offset(_isRtl ? 1 - x : x, 1 - position.dy / box.size.height),
    );
  }

  void _beginPointerInteraction(Offset globalPosition) {
    if (!_isEnabled || _isDragging) return;
    final pointerValue = _valueForPosition(globalPosition);
    if (pointerValue == null) return;
    _workingValue = _readInputValue();
    _lastRequestedValue = null;
    _pointerStartValue = _workingValue;
    _pointerEndCallback = widget.onChangeEnd;
    _pointerDragCallback = widget.onDragChange;
    updateState(WidgetState.pressed, true);
    _pointerDragCallback?.call(true);
    widget.onChangeStart?.call(_pointerStartValue!);
    effectiveFocusNode.requestFocus();
    _emit(pointerValue);
  }

  void _updatePointerInteraction(Offset globalPosition) {
    if (!_isEnabled || !_isDragging) return;
    final value = _valueForPosition(globalPosition);
    if (value == null) return;
    if (widget.readInputValue != null) _workingValue = _readInputValue();
    _emit(value);
  }

  void _finishPointerInteraction({bool deferCallbacks = false}) {
    if (!_isDragging) return;
    final result = _lastRequestedValue ?? _pointerStartValue!;
    final onDragChange = _pointerDragCallback;
    final onChangeEnd = _pointerEndCallback;
    _lastRequestedValue = null;
    _pointerStartValue = null;
    _pointerEndCallback = null;
    _pointerDragCallback = null;
    updateState(WidgetState.pressed, false);
    void notify() {
      onDragChange?.call(false);
      onChangeEnd?.call(result);
    }

    if (deferCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) notify();
      });
    } else {
      notify();
    }
  }

  /// Moves [from] by whole steps and lands on the step grid, so repeated key
  /// presses do not accumulate floating-point drift.
  double _stepped(double from, double delta) {
    final target = from + delta;
    if (target == from) return from;
    final steps = (target / widget.step).roundToDouble();
    // A tiny step overflows the quotient; snapping it would jump to a bound.
    if (!steps.isFinite) return target.clamp(0.0, 1.0);

    return (steps * widget.step).clamp(0.0, 1.0);
  }

  Offset _horizontal(Offset from, double delta) =>
      Offset(_stepped(from.dx, delta), from.dy);

  Offset _vertical(Offset from, double delta) =>
      Offset(from.dx, _stepped(from.dy, delta));

  /// Read once per action, leaving an active drag's history alone.
  void _adjust(Offset Function(Offset) move) {
    final from = _readInputValue();
    final next = move(from);
    if (next != from) widget.onChanged?.call(next);
  }

  KeyEventResult _handleKey(FocusNode _, KeyEvent event) {
    // Keys bubbling up from a focused builder child belong to that child.
    if (!_isEnabled ||
        !effectiveFocusNode.hasPrimaryFocus ||
        event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }

    final arrow = keyboard.isShiftPressed ? widget.largeStep : widget.step;
    final towardEnd = _isRtl ? -arrow : arrow;
    final Offset Function(Offset)? move = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => (from) => _horizontal(from, towardEnd),
      LogicalKeyboardKey.arrowLeft => (from) => _horizontal(from, -towardEnd),
      LogicalKeyboardKey.arrowUp => (from) => _vertical(from, arrow),
      LogicalKeyboardKey.arrowDown => (from) => _vertical(from, -arrow),
      LogicalKeyboardKey.pageUp => (from) => _vertical(from, widget.largeStep),
      LogicalKeyboardKey.pageDown => (from) => _vertical(
        from,
        -widget.largeStep,
      ),
      LogicalKeyboardKey.home => (from) => Offset(0, from.dy),
      LogicalKeyboardKey.end => (from) => Offset(1, from.dy),
      _ => null,
    };
    if (move == null) return KeyEventResult.ignored;
    _adjust(move);

    return KeyEventResult.handled;
  }

  String _semanticValue(Offset value) {
    final formatter = widget.semanticFormatterCallback;
    if (formatter != null) return formatter(value);

    return '${(value.dx * 100).round()}%, ${(value.dy * 100).round()}%';
  }

  Widget _buildSemantics(FocusNode node, Widget child) {
    final value = _value;
    Offset right(Offset from) => _horizontal(from, widget.step);
    Offset left(Offset from) => _horizontal(from, -widget.step);
    Offset up(Offset from) => _vertical(from, widget.step);
    Offset down(Offset from) => _vertical(from, -widget.step);
    final increased = right(value);
    final decreased = left(value);
    final labels = widget.verticalSemanticActionLabels;
    final focusable = _isEnabled && node.canRequestFocus;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      enabled: _isEnabled,
      slider: true,
      focusable: focusable,
      focused: focusable ? node.hasPrimaryFocus : null,
      label: widget.semanticLabel,
      value: _semanticValue(value),
      increasedValue: increased == value ? null : _semanticValue(increased),
      decreasedValue: decreased == value ? null : _semanticValue(decreased),
      onIncrease: _isEnabled && increased != value
          ? () => _adjust(right)
          : null,
      onDecrease: _isEnabled && decreased != value ? () => _adjust(left) : null,
      onFocus: focusable ? node.requestFocus : null,
      customSemanticsActions: labels == null || !_isEnabled
          ? null
          : {
              if (up(value) != value)
                CustomSemanticsAction(label: labels.increase): () =>
                    _adjust(up),
              if (down(value) != value)
                CustomSemanticsAction(label: labels.decrease): () =>
                    _adjust(down),
            },
      child: child,
    );
  }

  Widget _buildFocusTarget(FocusNode areaParent, Widget gesture) {
    // Keep both nodes attached so that the builder remains focusable when
    // the area is inactive. Flutter processes a pre-mount request before it
    // applies parentNode, so exclude focus only when the area is inactive.
    final node = effectiveFocusNode;
    return ExcludeFocus(
      excluding: !_isEnabled,
      child: Focus.withExternalFocusNode(
        focusNode: _isEnabled ? _inactiveNode : node,
        includeSemantics: false,
        child: Focus.withExternalFocusNode(
          parentNode: areaParent,
          focusNode: _isEnabled ? node : _inactiveNode,
          autofocus: widget.autofocus,
          includeSemantics: false,
          child: Builder(
            builder: (_) => ListenableBuilder(
              // canRequestFocus includes the policies of the attached ancestors.
              listenable: Listenable.merge([node, ...node.ancestors]),
              builder: (_, child) => _buildSemantics(node, child!),
              child: gesture,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Refresh the ancestor listeners when a parent replaces its focus node.
    Focus.maybeOf(context, scopeOk: true);
    final state = NakedAreaSliderState(
      states: widgetStates,
      value: _value,
      textDirection: Directionality.of(context),
      isDragging: _isDragging,
    );

    final gesture = RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: _isEnabled
          ? {
              _AreaDragRecognizer:
                  GestureRecognizerFactoryWithHandlers<_AreaDragRecognizer>(
                    () => _AreaDragRecognizer(debugOwner: this),
                    (recognizer) => recognizer
                      ..onStart = _beginPointerInteraction
                      ..onUpdate = _updatePointerInteraction
                      ..onEnd = _finishPointerInteraction,
                  ),
            }
          : const {},
      child:
          widget.builder?.call(context, state, widget.child) ?? widget.child!,
    );

    Widget result = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _handleKey,
      child: Builder(
        builder: (context) => _buildFocusTarget(Focus.of(context), gesture),
      ),
    );
    result = NakedStateScope<NakedAreaSliderState>(value: state, child: result);
    result = _NakedAreaSliderTrackScope(trackKey: _trackKey, child: result);
    result = ExcludeSemantics(
      excluding: widget.excludeSemantics,
      child: result,
    );

    return MouseRegion(
      cursor: _isEnabled ? widget.mouseCursor : SystemMouseCursors.basic,
      onEnter: (_) => _setPointerInside(true),
      onExit: (_) => _setPointerInside(false),
      child: result,
    );
  }
}

/// Claims the first primary pointer that lands and follows it until its
/// primary press ends.
///
/// A two-axis area has no free axis to give to an ancestor scrollable, so it
/// wins the gesture arena at once instead of waiting for a drag slop.
class _AreaDragRecognizer extends GestureRecognizer {
  _AreaDragRecognizer({super.debugOwner});

  ValueChanged<Offset>? onStart;
  ValueChanged<Offset>? onUpdate;
  VoidCallback? onEnd;

  PointerDownEvent? _down;
  GestureArenaEntry? _pendingEntry;

  @override
  String get debugDescription => 'area drag';

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _down == null &&
      (event.kind != PointerDeviceKind.mouse ||
          event.buttons == kPrimaryButton) &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _down = event;
    final binding = GestureBinding.instance;
    binding.pointerRouter.addRoute(event.pointer, _handleEvent);
    _pendingEntry = binding.gestureArena.add(event.pointer, this);
    _pendingEntry!.resolve(GestureDisposition.accepted);
  }

  @override
  void acceptGesture(int pointer) {
    if (pointer != _down?.pointer) return;
    _pendingEntry = null;
    invokeCallback<void>('onStart', () => onStart?.call(_down!.position));
  }

  @override
  void rejectGesture(int pointer) {
    if (pointer == _down?.pointer) _stopTracking();
  }

  void _handleEvent(PointerEvent event) {
    if (event is! PointerMoveEvent &&
        event is! PointerUpEvent &&
        event is! PointerCancelEvent) {
      return;
    }
    // A whole drag can arrive before the arena's default-win microtask.
    // Renew the claim now that the down event has closed the arena.
    _pendingEntry?.resolve(GestureDisposition.accepted);
    if (event.pointer != _down?.pointer) return;

    if (event is PointerMoveEvent &&
        (event.kind != PointerDeviceKind.mouse ||
            event.buttons & kPrimaryButton != 0)) {
      onUpdate?.call(event.position);
    } else {
      _stopTracking();
      onEnd?.call();
    }
  }

  void _stopTracking() {
    final down = _down;
    if (down == null) return;
    GestureBinding.instance.pointerRouter.removeRoute(
      down.pointer,
      _handleEvent,
    );
    _pendingEntry = null;
    _down = null;
  }

  @override
  void dispose() {
    _pendingEntry?.resolve(GestureDisposition.rejected);
    _stopTracking();
    super.dispose();
  }
}
