import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'mixins/naked_mixins.dart';
import 'utilities/naked_state_scope.dart';
import 'utilities/state.dart';

/// Relative tolerance for residue from slider spacing arithmetic.
///
/// Exactly four times binary64 machine epsilon (2^-52), covering the
/// add/subtract and comparison without erasing headroom on small domains.
const double _spacingResidueTolerance = 8.881784197001252e-16;

/// Formats one slider thumb's value for assistive technologies.
typedef NakedSliderSemanticFormatterCallback = String Function(double value);

/// Marks the rendered rail whose bounds map pointer positions to values.
///
/// Place one inside [NakedSlider.builder] when the painted rail is inset from
/// the full hit target. Without a marker, input uses the slider's full bounds.
/// This widget adds no padding, painting, or gesture handling.
class NakedSliderTrack extends StatelessWidget {
  /// Creates a geometry marker around the slider's rail.
  const NakedSliderTrack({super.key, required this.child});

  /// The rail, including its complete value span.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_NakedSliderTrackScope>();
    assert(scope != null, 'NakedSliderTrack must be inside NakedSlider');

    return _RailLayoutNotifier(
      key: scope!.trackKey,
      onGeometryChange: scope.onGeometryChange,
      child: child,
    );
  }
}

class _NakedSliderTrackScope extends InheritedWidget {
  const _NakedSliderTrackScope({
    required this.trackKey,
    required this.onGeometryChange,
    required super.child,
  });

  final GlobalKey trackKey;
  final VoidCallback onGeometryChange;

  @override
  bool updateShouldNotify(_NakedSliderTrackScope oldWidget) =>
      trackKey != oldWidget.trackKey;
}

/// Immutable view passed to [NakedSlider.builder].
class NakedSliderState extends NakedState {
  /// Creates an immutable snapshot of slider state.
  NakedSliderState({
    required super.states,
    required List<double> values,
    required this.min,
    required this.max,
    required this.step,
    required this.minSpacing,
    required this.orientation,
    required this.inverted,
    required this.textDirection,
    required this.isDragging,
    this.activeThumbIndex,
    this.focusedThumbIndex,
  }) : values = List<double>.unmodifiable(values);

  /// The current controlled values, in ascending order.
  final List<double> values;

  /// The minimum value of the slider.
  final double min;

  /// The maximum value of the slider.
  final double max;

  /// The interval used for pointer, keyboard, and semantic changes.
  final double step;

  /// The minimum value-space distance between adjacent thumbs.
  final double minSpacing;

  /// The axis along which thumbs move.
  final Axis orientation;

  /// Whether the visual value direction is reversed.
  final bool inverted;

  /// The ambient text direction used for horizontal placement.
  final TextDirection textDirection;

  /// Whether a pointer interaction is active.
  final bool isDragging;

  /// The thumb currently controlled by a pointer, if any.
  final int? activeThumbIndex;

  /// The thumb with keyboard focus, if any.
  final int? focusedThumbIndex;

  /// Returns the nearest [NakedSliderState] provided by [NakedStateScope].
  static NakedSliderState of(BuildContext context) => NakedState.of(context);

  /// Returns the nearest [NakedSliderState] if one is available.
  static NakedSliderState? maybeOf(BuildContext context) =>
      NakedState.maybeOf(context);

  /// Returns the [WidgetStatesController] from the nearest scope.
  static WidgetStatesController controllerOf(BuildContext context) =>
      NakedState.controllerOf<NakedSliderState>(context);

  /// Returns the [WidgetStatesController] from the nearest scope, if any.
  static WidgetStatesController? maybeControllerOf(BuildContext context) =>
      NakedState.maybeControllerOf<NakedSliderState>(context);

  /// The logical percentage for the value at [index].
  double percentageAt(int index) => (values[index] - min) / (max - min);

  /// The logical percentage for every thumb.
  List<double> get percentages => List<double>.unmodifiable(
    List<double>.generate(values.length, percentageAt),
  );

  /// The physical alignment along [orientation] for a logical [percentage].
  ///
  /// [percentage] is a logical fraction where zero is [min] and one is [max].
  /// The result is zero at the left/top edge and one at the right/bottom edge,
  /// accounting for [orientation], [textDirection], and [inverted]. Use this for
  /// track decorations that are not tied to a thumb, such as the origin of a
  /// range fill, where [visualPercentageAt] (keyed by thumb index) does not fit.
  double visualPercentageOf(double percentage) {
    var result = percentage;
    if (orientation == Axis.horizontal && textDirection == TextDirection.rtl) {
      result = 1 - result;
    } else if (orientation == Axis.vertical) {
      result = 1 - result;
    }
    if (inverted) result = 1 - result;

    return result;
  }

  /// The physical alignment along [orientation] for the thumb at [index].
  ///
  /// The result is zero at the left/top edge and one at the right/bottom edge.
  double visualPercentageAt(int index) =>
      visualPercentageOf(percentageAt(index));

  @override
  List<Object?> get props => [
    ...super.props,
    min,
    max,
    step,
    minSpacing,
    orientation,
    inverted,
    textDirection,
    isDragging,
    activeThumbIndex,
    focusedThumbIndex,
    values,
  ];
}

/// A headless, controlled, arbitrary multi-thumb slider.
///
/// [values] must be nonempty, ascending, in range, and separated by at least
/// [minSpacing]. Pointer input selects the nearest thumb. Pointer, keyboard,
/// and semantic changes snap to [step] and never cross adjacent thumbs.
///
/// Each thumb owns an independent focus and slider semantics node. Supply
/// [focusNodes], [semanticLabels], or [semanticFormatterCallbacks] when a
/// product needs to customize them.
///
/// ```dart
/// NakedSlider(
///   values: values,
///   onChanged: (next) => setState(() => values = next),
///   builder: (context, state, child) => MySlider(
///     percentages: state.percentages,
///     activeThumbIndex: state.activeThumbIndex,
///   ),
/// )
/// ```
class NakedSlider extends StatefulWidget {
  /// Creates a headless slider controlled by [values].
  const NakedSlider({
    super.key,
    this.child,
    this.builder,
    required this.values,
    this.readInputValues,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.minSpacing = 0,
    this.orientation = Axis.horizontal,
    this.inverted = false,
    this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.onHoverChange,
    this.onDragChange,
    this.onFocusChange,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.focusNodes,
    this.autofocusThumbIndex,
    this.semanticLabels,
    this.semanticFormatterCallbacks,
    this.excludeSemantics = false,
  }) : assert(values.length > 0, 'values must not be empty'),
       assert(
         min > double.negativeInfinity &&
             min < double.infinity &&
             max > double.negativeInfinity &&
             max < double.infinity,
         'min and max must be finite',
       ),
       assert(min < max, 'min must be less than max'),
       assert(
         step > 0 && step < double.infinity,
         'step must be finite and positive',
       ),
       assert(
         minSpacing >= 0 && minSpacing < double.infinity,
         'minSpacing must be finite and non-negative',
       ),
       assert(
         focusNodes == null || focusNodes.length == values.length,
         'focusNodes must have one entry per value',
       ),
       assert(
         semanticLabels == null || semanticLabels.length == values.length,
         'semanticLabels must have one entry per value',
       ),
       assert(
         semanticFormatterCallbacks == null ||
             semanticFormatterCallbacks.length == values.length,
         'semanticFormatterCallbacks must have one entry per value',
       ),
       assert(
         autofocusThumbIndex == null ||
             (autofocusThumbIndex >= 0 && autofocusThumbIndex < values.length),
         'autofocusThumbIndex must identify a value',
       ),
       assert(
         child != null || builder != null,
         'Either child or builder must be provided',
       );

  /// The slider content (track, range, and visual thumbs).
  final Widget? child;

  /// Builds the visual slider using the current [NakedSliderState].
  final ValueWidgetBuilder<NakedSliderState>? builder;

  /// The current controlled values, in ascending order.
  final List<double> values;

  /// Reads the starting values for a pointer position, key or semantic action.
  ///
  /// Use this to include edits pending in another control or requests made
  /// since the last build. Return one value per thumb, in the same order and
  /// with the same constraints as [values]. Only input invokes it. The builder
  /// and semantics always describe [values]. Without it, each new interaction
  /// uses [values].
  final ValueGetter<List<double>>? readInputValues;

  /// The minimum value of the range.
  final double min;

  /// The maximum value of the range.
  final double max;

  /// The interval used for pointer, keyboard, and semantic changes.
  final double step;

  /// The minimum value-space distance between adjacent thumbs.
  final double minSpacing;

  /// The axis along which thumbs move.
  final Axis orientation;

  /// Whether the visual value direction is reversed.
  final bool inverted;

  /// Called with the complete value list when one thumb changes.
  final ValueChanged<List<double>>? onChanged;

  /// Called with the value list at the start of a pointer interaction.
  final ValueChanged<List<double>>? onChangeStart;

  /// Called with the last requested value list at the end of an interaction.
  ///
  /// The callback present at the start owns the complete pointer interaction.
  /// Disabling or changing the thumb count or interaction configuration ends
  /// that interaction with its previous value list, after the current frame.
  final ValueChanged<List<double>>? onChangeEnd;

  /// Called when pointer hover changes.
  final ValueChanged<bool>? onHoverChange;

  /// Called when pointer-drag state changes.
  final ValueChanged<bool>? onDragChange;

  /// Called when aggregate thumb focus changes.
  final ValueChanged<bool>? onFocusChange;

  /// Whether user interaction is enabled.
  final bool enabled;

  /// The mouse cursor when enabled.
  final MouseCursor mouseCursor;

  /// Whether to provide platform feedback on value changes.
  final bool enableFeedback;

  /// Optional externally owned focus nodes, one per thumb.
  ///
  /// A null entry asks the slider to own that thumb's node.
  final List<FocusNode?>? focusNodes;

  /// The thumb that should request focus when first built.
  final int? autofocusThumbIndex;

  /// Optional semantic labels, one per thumb.
  final List<String?>? semanticLabels;

  /// Optional semantic formatters, one per thumb.
  final List<NakedSliderSemanticFormatterCallback?>? semanticFormatterCallbacks;

  /// Whether to hide all slider nodes from the semantic tree.
  final bool excludeSemantics;

  @override
  State<NakedSlider> createState() {
    assert(
      _debugValidSliderValues(values, min, max, minSpacing),
      'values must be finite, ascending, in range, and honor minSpacing',
    );

    return _NakedSliderState();
  }
}

bool _debugValidSliderValues(
  List<double> values,
  double min,
  double max,
  double minSpacing,
) {
  for (var index = 0; index < values.length; index++) {
    final value = values[index];
    if (!value.isFinite || value < min || value > max) return false;
    if (index > 0 &&
        (value < values[index - 1] ||
            value - values[index - 1] < minSpacing - precisionErrorTolerance)) {
      // A constrained request such as .7 - .1 can round just above .6.
      // Accept floating-point spacing noise while keeping ordering strict.
      return false;
    }
  }

  return true;
}

class _NakedSliderState extends State<NakedSlider>
    with WidgetStatesMixin<NakedSlider> {
  late List<FocusNode> _effectiveFocusNodes;
  late List<FocusNode> _ownedFocusNodes;
  late List<double> _workingValues;

  bool _isDragging = false;
  int? _activeThumbIndex;
  int? _focusedThumbIndex;
  final Set<int> _focusedThumbIndices = <int>{};
  int _focusLossGeneration = 0;
  List<double>? _lastRequestedValues;
  final _trackKey = GlobalKey();
  List<double>? _pointerStartValues;
  ValueChanged<List<double>>? _pointerEndCallback;
  ValueChanged<bool>? _pointerDragCallback;

  bool get _isEnabled => widget.enabled && widget.onChanged != null;

  List<double> _readInputValues() {
    final values = widget.readInputValues?.call();
    if (values == null) return List<double>.unmodifiable(widget.values);
    assert(values.length == widget.values.length);
    assert(
      _debugValidSliderValues(
        values,
        widget.min,
        widget.max,
        widget.minSpacing,
      ),
    );

    return List<double>.unmodifiable(values);
  }

  TextDirection get _textDirection => Directionality.of(context);

  MouseCursor get _cursor =>
      _isEnabled ? widget.mouseCursor : SystemMouseCursors.basic;

  void _invalidateThumbGeometry() {
    if (!mounted || widget.excludeSemantics) return;
    final root = context.findRenderObject();
    if (root == null || !root.attached) return;
    void invalidate(RenderObject node) {
      if (node is _RailThumbRender) {
        node.markNeedsSemanticsUpdate();
      } else if (node is! _RailLayoutRender) {
        // The marker's decorative subtree cannot contain this slider's thumbs.
        node.visitChildren(invalidate);
      }
    }

    invalidate(root);
  }

  @override
  void initState() {
    super.initState();
    _workingValues = List<double>.of(widget.values);
    _createFocusNodes();
  }

  void _createFocusNodes() {
    final supplied = widget.focusNodes;
    _ownedFocusNodes = <FocusNode>[];
    _effectiveFocusNodes = List<FocusNode>.generate(widget.values.length, (
      index,
    ) {
      final external = supplied?[index];
      if (external != null) return external;

      final owned = FocusNode(debugLabel: 'NakedSlider thumb $index');
      _ownedFocusNodes.add(owned);

      return owned;
    });
  }

  bool _focusConfigurationChanged() {
    // Compare with mounted nodes: callers may mutate the supplied lists before
    // rebuilding, so oldWidget can already contain the new configuration.
    if (_effectiveFocusNodes.length != widget.values.length) return true;
    for (var index = 0; index < widget.values.length; index++) {
      final node = _effectiveFocusNodes[index];
      final oldExternal = _ownedFocusNodes.contains(node) ? null : node;
      if (!identical(oldExternal, widget.focusNodes?[index])) return true;
    }

    return false;
  }

  bool _hasCurrentFocusRequest(FocusNode node) {
    if (!node.hasFocus) return false;
    // Scope history changes as soon as requestFocus is called, even before
    // FocusManager applies primaryFocus. A parent build may already have
    // requested another control while the retiring thumb is still primary.
    var child = node;
    for (final scope in node.ancestors.whereType<FocusScopeNode>()) {
      if (scope.focusedChild != child) return false;
      child = scope;
    }
    return true;
  }

  void _replaceFocusNodes() {
    final oldOwned = _ownedFocusNodes;
    final oldEffective = _effectiveFocusNodes;
    final transferIndex = _focusedThumbIndex;
    final focusedNode = transferIndex == null
        ? null
        : oldEffective[transferIndex];
    _ownedFocusNodes = <FocusNode>[];
    _effectiveFocusNodes = List<FocusNode>.generate(widget.values.length, (
      index,
    ) {
      final external = widget.focusNodes?[index];
      if (external != null) return external;
      final node =
          index < oldEffective.length && oldOwned.contains(oldEffective[index])
          ? oldEffective[index]
          : FocusNode(debugLabel: 'NakedSlider thumb $index');
      _ownedFocusNodes.add(node);

      return node;
    });
    _focusedThumbIndices.clear();
    for (var index = 0; index < _effectiveFocusNodes.length; index++) {
      if (_effectiveFocusNodes[index].hasFocus) _focusedThumbIndices.add(index);
    }
    _focusedThumbIndex = _focusedThumbIndices.firstOrNull;
    final transferNode =
        focusedNode != null &&
            !_effectiveFocusNodes.contains(focusedNode) &&
            oldEffective.length == widget.values.length &&
            transferIndex != null
        ? _effectiveFocusNodes[transferIndex]
        : null;
    final retiredNodes = oldOwned
        .where((node) => !_ownedFocusNodes.contains(node))
        .toList();
    if (transferNode != null &&
        _isEnabled &&
        _hasCurrentFocusRequest(focusedNode!)) {
      // FocusNode defers this until the replacement attaches during this
      // rebuild. Later application requests must win, including requests that
      // FocusManager has not applied yet when the frame ends.
      transferNode.requestFocus();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final node in retiredNodes) {
        node.dispose();
      }
      if (!mounted) return;
      // Reconcile aggregate focus after Flutter applies the winning request,
      // without reporting a transient blur while the replacement attaches.
      FocusManager.instance.applyFocusChangesIfNeeded();
      if (mounted && _focusedThumbIndices.isEmpty && isFocused) {
        updateFocusState(false, widget.onFocusChange);
      }
    });
  }

  @override
  void initializeWidgetStates() {
    updateDisabledState(!_isEnabled);
  }

  @override
  void didUpdateWidget(covariant NakedSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    assert(
      _debugValidSliderValues(
        widget.values,
        widget.min,
        widget.max,
        widget.minSpacing,
      ),
      'values must be finite, ascending, in range, and honor minSpacing',
    );
    final focusChanged = _focusConfigurationChanged();
    // Values have no stable identity across topology/configuration changes.
    // End the old transaction before adopting the new controlled contract.
    if (focusChanged ||
        !_isEnabled ||
        oldWidget.min != widget.min ||
        oldWidget.max != widget.max ||
        oldWidget.step != widget.step ||
        oldWidget.minSpacing != widget.minSpacing ||
        oldWidget.orientation != widget.orientation ||
        oldWidget.inverted != widget.inverted) {
      _finishPointerInteraction(deferCallbacks: true);
    }
    if (focusChanged) _replaceFocusNodes();

    _workingValues = List<double>.of(widget.values);
    syncWidgetStates();

    if (!_isEnabled) {
      updateState(WidgetState.hovered, false);
      updateState(WidgetState.pressed, false);
    }
  }

  @override
  void dispose() {
    for (final node in _ownedFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  double _snap(double value) {
    final steps = ((value - widget.min) / widget.step).round();

    return (widget.min + steps * widget.step).clamp(widget.min, widget.max);
  }

  double _constrainThumb(int index, double value, List<double> sourceValues) {
    final current = sourceValues[index];
    var lower = index == 0
        ? widget.min
        : math.max(widget.min, sourceValues[index - 1] + widget.minSpacing);
    var upper = index == sourceValues.length - 1
        ? widget.max
        : math.min(widget.max, sourceValues[index + 1] - widget.minSpacing);
    // Normalize only spacing arithmetic residue, scaled to its operands.
    // Four double-precision rounding units cover the add/subtract and compare;
    // an absolute epsilon would erase real headroom on small domains. Only
    // correct bounds that exclude the current value: nearby bounds on the
    // other side still leave real headroom, even on large-offset domains. With
    // zero spacing the neighbor bound is exact, so no normalization is needed.
    double spacingResidue(double neighbor) => widget.minSpacing == 0
        ? 0
        : math.max(current.abs(), math.max(neighbor.abs(), widget.minSpacing)) *
              _spacingResidueTolerance;
    if (index > 0 &&
        lower > current &&
        (lower - current).abs() <= spacingResidue(sourceValues[index - 1])) {
      lower = current;
    }
    if (index < sourceValues.length - 1 &&
        upper < current &&
        (upper - current).abs() <= spacingResidue(sourceValues[index + 1])) {
      upper = current;
    }
    if (lower > upper) return current;
    final constrained = value.clamp(lower, upper);
    // Do not snap a blocked, possibly off-grid controlled value into a request.
    if (constrained == current) return current;
    final snapped = _snap(constrained);

    return snapped.clamp(lower, upper);
  }

  List<double> _replaceThumb(
    List<double> sourceValues,
    int index,
    double value,
  ) {
    final result = List<double>.of(sourceValues);
    result[index] = _constrainThumb(index, value, sourceValues);

    return result;
  }

  void _emitValues(List<double> values) {
    if (listEquals(values, _workingValues)) return;
    _workingValues = List<double>.of(values);
    _lastRequestedValues = List<double>.unmodifiable(values);
    if (widget.enableFeedback) Feedback.forTap(context);
    widget.onChanged?.call(_lastRequestedValues!);
  }

  double? _valueForPosition(Offset localPosition, RenderBox sliderBox) {
    final trackBox = _trackKey.currentContext?.findRenderObject() as RenderBox?;
    final box = trackBox != null && trackBox.hasSize ? trackBox : sliderBox;
    final position = box.globalToLocal(sliderBox.localToGlobal(localPosition));
    final size = box.size;
    final extent = widget.orientation == Axis.horizontal
        ? size.width
        : size.height;
    if (extent <= 0) return null;

    var percentage = widget.orientation == Axis.horizontal
        ? position.dx / extent
        : 1 - position.dy / extent;
    if (widget.orientation == Axis.horizontal &&
        _textDirection == TextDirection.rtl) {
      percentage = 1 - percentage;
    }
    if (widget.inverted) percentage = 1 - percentage;

    return widget.min + percentage.clamp(0.0, 1.0) * (widget.max - widget.min);
  }

  ({double anchor, int first, int last})? _pendingThumbSelection;

  int _nearestThumbIndex(double value) {
    var nearestIndex = 0;
    var nearestDistance = double.infinity;
    for (var index = 0; index < _workingValues.length; index++) {
      final distance = (_workingValues[index] - value).abs();
      if (distance < nearestDistance) {
        nearestIndex = index;
        nearestDistance = distance;
      } else if ((distance - nearestDistance).abs() /
                  (widget.max - widget.min) <
              precisionErrorTolerance &&
          index == _focusedThumbIndex) {
        nearestIndex = index;
      }
    }

    // Equal values have stable identities. A position on either side selects
    // the outer thumb that can open that side; an exact-center press waits for
    // movement before locking the transaction's thumb.
    final coincident = <int>[
      for (var i = 0; i < _workingValues.length; i++)
        if (_workingValues[i] == _workingValues[nearestIndex]) i,
    ];
    if (coincident.length > 1) {
      final center = _workingValues[nearestIndex];
      final offset = (value - center) / (widget.max - widget.min);
      if (offset < -precisionErrorTolerance) return coincident.first;
      if (offset > precisionErrorTolerance) return coincident.last;
      _pendingThumbSelection = (
        anchor: center,
        first: coincident.first,
        last: coincident.last,
      );
    }
    return nearestIndex;
  }

  void _beginPointerInteraction(Offset localPosition) {
    if (!_isEnabled || _isDragging) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final pointerValue = _valueForPosition(localPosition, box);
    if (pointerValue == null) return;
    _workingValues = _readInputValues();
    _pendingThumbSelection = null;
    final thumbIndex = _nearestThumbIndex(pointerValue);
    _isDragging = true;
    _activeThumbIndex = thumbIndex;
    _lastRequestedValues = null;
    _pointerStartValues = _workingValues;
    _pointerEndCallback = widget.onChangeEnd;
    _pointerDragCallback = widget.onDragChange;
    updateState(WidgetState.pressed, true);
    _pointerDragCallback?.call(true);
    widget.onChangeStart?.call(_pointerStartValues!);
    _effectiveFocusNodes[thumbIndex].requestFocus();
    // Controlled values need not lie on the step grid. Grabbing their exact
    // painted center must not snap them before the pointer moves.
    if ((pointerValue - _workingValues[thumbIndex]).abs() /
            (widget.max - widget.min) >
        precisionErrorTolerance) {
      _emitValues(_replaceThumb(_workingValues, thumbIndex, pointerValue));
    }
  }

  void _updatePointerInteraction(Offset localPosition) {
    var thumbIndex = _activeThumbIndex;
    if (!_isEnabled || !_isDragging || thumbIndex == null) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final value = _valueForPosition(localPosition, box);
    if (value == null) return;
    final pending = _pendingThumbSelection;
    if (pending != null) {
      if ((value - pending.anchor).abs() / (widget.max - widget.min) <
          precisionErrorTolerance) {
        return;
      }
      thumbIndex = value < pending.anchor ? pending.first : pending.last;
      _pendingThumbSelection = null;
      _activeThumbIndex = thumbIndex;
      _effectiveFocusNodes[thumbIndex].requestFocus();
    }
    if (widget.readInputValues != null) _workingValues = _readInputValues();
    _emitValues(_replaceThumb(_workingValues, thumbIndex, value));
  }

  void _finishPointerInteraction({bool deferCallbacks = false}) {
    if (!_isDragging) return;
    final result = _lastRequestedValues ?? _pointerStartValues!;
    final onDragChange = _pointerDragCallback;
    final onChangeEnd = _pointerEndCallback;
    _isDragging = false;
    _pendingThumbSelection = null;
    _activeThumbIndex = null;
    _lastRequestedValues = null;
    _pointerStartValues = null;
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

  void _handleHorizontalDragStart(DragStartDetails details) {
    _updatePointerInteraction(details.localPosition);
  }

  void _handleHorizontalDragDown(DragDownDetails details) =>
      _beginPointerInteraction(details.localPosition);

  void _handleHorizontalDragUpdate(DragUpdateDetails details) =>
      _updatePointerInteraction(details.localPosition);

  void _handleHorizontalDragEnd(DragEndDetails details) =>
      _finishPointerInteraction();

  void _handleVerticalDragStart(DragStartDetails details) {
    _updatePointerInteraction(details.localPosition);
  }

  void _handleVerticalDragDown(DragDownDetails details) =>
      _beginPointerInteraction(details.localPosition);

  void _handleVerticalDragUpdate(DragUpdateDetails details) =>
      _updatePointerInteraction(details.localPosition);

  void _handleVerticalDragEnd(DragEndDetails details) =>
      _finishPointerInteraction();

  void _handleTapUp(TapUpDetails details) {
    _finishPointerInteraction();
  }

  void _handleThumbFocusChange(FocusNode node, bool focused) {
    final index = _effectiveFocusNodes.indexOf(node);
    if (index < 0) return;
    if (focused) {
      _focusLossGeneration++;
      _focusedThumbIndices.add(index);
      _focusedThumbIndex = index;
      if (!isFocused) {
        updateFocusState(true, widget.onFocusChange);
      } else if (mounted) {
        setState(() {});
      }

      return;
    }

    _focusedThumbIndices.remove(index);
    if (_focusedThumbIndex == index) {
      _focusedThumbIndex = _focusedThumbIndices.firstOrNull;
    }
    if (_focusedThumbIndices.isNotEmpty) {
      if (mounted) setState(() {});

      return;
    }

    final generation = ++_focusLossGeneration;
    if (mounted) setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          generation != _focusLossGeneration ||
          _focusedThumbIndices.isNotEmpty) {
        return;
      }
      if (isFocused) {
        updateFocusState(false, widget.onFocusChange);
      }
    });
  }

  double _keyboardDelta(LogicalKeyboardKey key) {
    final large = HardwareKeyboard.instance.isShiftPressed;
    var magnitude = widget.step * (large ? 10 : 1);
    var positive =
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.pageUp;
    if (key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.pageDown) {
      magnitude = math.max(magnitude, (widget.max - widget.min) / 10);
    }
    if (widget.orientation == Axis.horizontal &&
        _textDirection == TextDirection.rtl &&
        (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight)) {
      positive = !positive;
    }
    if (widget.inverted) positive = !positive;

    return positive ? magnitude : -magnitude;
  }

  void _adjustThumb(int index, double Function(double) move) {
    _workingValues = _readInputValues();
    _emitValues(
      _replaceThumb(_workingValues, index, move(_workingValues[index])),
    );
  }

  KeyEventResult _handleThumbKey(int index, KeyEvent event) {
    if (!_isEnabled || event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.home) {
      _adjustThumb(index, (_) => widget.min);
    } else if (key == LogicalKeyboardKey.end) {
      _adjustThumb(index, (_) => widget.max);
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.pageDown) {
      _adjustThumb(index, (value) => value + _keyboardDelta(key));
    } else {
      return KeyEventResult.ignored;
    }

    return KeyEventResult.handled;
  }

  String _percentString(double value) {
    final percentage = ((value - widget.min) / (widget.max - widget.min) * 100)
        .round();

    return '$percentage%';
  }

  String _semanticValue(int index, double value) {
    final formatter = widget.semanticFormatterCallbacks?[index];

    return formatter?.call(value) ?? _percentString(value);
  }

  Widget _buildThumbSemantics(NakedSliderState state, int index) {
    final focusNode = _effectiveFocusNodes[index];
    final value = widget.values[index];
    final increased = _constrainThumb(
      index,
      value + widget.step,
      widget.values,
    );
    final decreased = _constrainThumb(
      index,
      value - widget.step,
      widget.values,
    );
    final visualPercentage = state.visualPercentageAt(index);
    final alignment = widget.orientation == Axis.horizontal
        ? Alignment(visualPercentage * 2 - 1, 0)
        : Alignment(0, visualPercentage * 2 - 1);

    return _RailThumbPosition(
      key: ObjectKey(focusNode),
      trackKey: _trackKey,
      percentage: visualPercentage,
      axis: widget.orientation,
      alignment: alignment,
      child: Focus(
        focusNode: focusNode,
        autofocus: widget.autofocusThumbIndex == index,
        canRequestFocus: _isEnabled,
        skipTraversal: !_isEnabled,
        includeSemantics: false,
        onFocusChange: (focused) => _handleThumbFocusChange(focusNode, focused),
        onKeyEvent: (_, event) => _handleThumbKey(index, event),
        child: Semantics(
          container: true,
          enabled: _isEnabled,
          slider: true,
          focused: _isEnabled ? _focusedThumbIndex == index : null,
          label: widget.semanticLabels?[index],
          value: _semanticValue(index, value),
          increasedValue: increased == value
              ? null
              : _semanticValue(index, increased),
          decreasedValue: decreased == value
              ? null
              : _semanticValue(index, decreased),
          onIncrease: _isEnabled && increased != value
              ? () => _adjustThumb(index, (from) => from + widget.step)
              : null,
          onDecrease: _isEnabled && decreased != value
              ? () => _adjustThumb(index, (from) => from - widget.step)
              : null,
          onFocus: _isEnabled
              ? () => _effectiveFocusNodes[index].requestFocus()
              : null,
          child: const SizedBox.square(dimension: 48),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sliderState = NakedSliderState(
      states: widgetStates,
      values: widget.values,
      min: widget.min,
      max: widget.max,
      step: widget.step,
      minSpacing: widget.minSpacing,
      orientation: widget.orientation,
      inverted: widget.inverted,
      textDirection: _textDirection,
      isDragging: _isDragging,
      activeThumbIndex: _activeThumbIndex,
      focusedThumbIndex: _focusedThumbIndex,
    );

    Widget result = NakedStateScope<NakedSliderState>(
      value: sliderState,
      child: Builder(
        builder: (context) {
          final content =
              widget.builder?.call(context, sliderState, widget.child) ??
              widget.child!;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: _isEnabled ? _handleTapUp : null,
            onHorizontalDragDown:
                _isEnabled && widget.orientation == Axis.horizontal
                ? _handleHorizontalDragDown
                : null,
            onHorizontalDragStart:
                _isEnabled && widget.orientation == Axis.horizontal
                ? _handleHorizontalDragStart
                : null,
            onHorizontalDragUpdate:
                _isEnabled && widget.orientation == Axis.horizontal
                ? _handleHorizontalDragUpdate
                : null,
            onHorizontalDragEnd:
                _isEnabled && widget.orientation == Axis.horizontal
                ? _handleHorizontalDragEnd
                : null,
            onHorizontalDragCancel:
                _isEnabled && widget.orientation == Axis.horizontal
                ? _finishPointerInteraction
                : null,
            onVerticalDragStart:
                _isEnabled && widget.orientation == Axis.vertical
                ? _handleVerticalDragStart
                : null,
            onVerticalDragDown:
                _isEnabled && widget.orientation == Axis.vertical
                ? _handleVerticalDragDown
                : null,
            onVerticalDragUpdate:
                _isEnabled && widget.orientation == Axis.vertical
                ? _handleVerticalDragUpdate
                : null,
            onVerticalDragEnd: _isEnabled && widget.orientation == Axis.vertical
                ? _handleVerticalDragEnd
                : null,
            onVerticalDragCancel:
                _isEnabled && widget.orientation == Axis.vertical
                ? _finishPointerInteraction
                : null,
            child: Stack(
              clipBehavior: Clip.none,
              fit: StackFit.passthrough,
              children: [
                content,
                Positioned.fill(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: List<Widget>.generate(
                      widget.values.length,
                      (index) => _buildThumbSemantics(sliderState, index),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    result = _NakedSliderTrackScope(
      trackKey: _trackKey,
      onGeometryChange: _invalidateThumbGeometry,
      child: result,
    );
    if (widget.excludeSemantics) result = ExcludeSemantics(child: result);

    return MouseRegion(
      cursor: _cursor,
      onEnter: _isEnabled
          ? (_) => updateHoverState(true, widget.onHoverChange)
          : null,
      onExit: _isEnabled
          ? (_) => updateHoverState(false, widget.onHoverChange)
          : null,
      child: result,
    );
  }
}

// The marker invalidates its known semantic siblings during layout, including
// layouts contained by a RepaintBoundary. A position-only ancestor change can
// reuse the marker's layout; painting its rail then invalidates semantics too.
// Neither callback measures siblings or waits for a later frame.
class _RailLayoutNotifier extends SingleChildRenderObjectWidget {
  const _RailLayoutNotifier({
    super.key,
    required this.onGeometryChange,
    required super.child,
  });
  final VoidCallback onGeometryChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RailLayoutRender(onGeometryChange);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RailLayoutRender renderObject,
  ) {
    renderObject.onGeometryChange = onGeometryChange;
  }
}

class _RailLayoutRender extends RenderProxyBox {
  _RailLayoutRender(this.onGeometryChange);
  VoidCallback onGeometryChange;

  @override
  void performLayout() {
    super.performLayout();
    onGeometryChange();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    onGeometryChange();
    super.paint(context, offset);
  }
}

// Keep the focus/semantic subtree in index order. Its transform reads current
// rail geometry after layout, including during the semantics flush when this
// sibling is not painted. Never read sibling sizes during performLayout.
class _RailThumbPosition extends SingleChildRenderObjectWidget {
  const _RailThumbPosition({
    super.key,
    required this.trackKey,
    required this.percentage,
    required this.axis,
    required this.alignment,
    required super.child,
  });
  final GlobalKey trackKey;
  final double percentage;
  final Axis axis;
  final Alignment alignment;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RailThumbRender(trackKey, percentage, axis, alignment);
  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RailThumbRender renderObject,
  ) {
    renderObject
      ..trackKey = trackKey
      ..percentage = percentage
      ..axis = axis
      ..alignment = alignment;
    renderObject.markNeedsLayout();
  }
}

class _RailThumbRender extends RenderShiftedBox {
  _RailThumbRender(this.trackKey, this.percentage, this.axis, this.alignment)
    : super(null);
  GlobalKey trackKey;
  double percentage;
  Axis axis;
  Alignment alignment;
  Offset? _lastPaintedOffset;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.hasBoundedWidth ? constraints.maxWidth : 48,
      constraints.hasBoundedHeight ? constraints.maxHeight : 48,
    ),
  );

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
    final thumbConstraints = const BoxConstraints.tightFor(
      width: 48,
      height: 48,
    );
    child!.layout(
      thumbConstraints.enforce(constraints.loosen()),
      parentUsesSize: true,
    );
    (child!.parentData! as BoxParentData).offset = alignment.alongOffset(
      Offset(size.width - child!.size.width, size.height - child!.size.height),
    );
  }

  void _updateOffset() {
    if (!attached || !hasSize || child == null || !child!.hasSize) return;
    final rail = trackKey.currentContext?.findRenderObject() as RenderBox?;
    Offset center;
    if (rail != null && rail.attached && rail.hasSize) {
      final point = axis == Axis.horizontal
          ? Offset(rail.size.width * percentage, rail.size.height / 2)
          : Offset(rail.size.width / 2, rail.size.height * percentage);
      center = globalToLocal(rail.localToGlobal(point));
    } else {
      center =
          alignment.alongOffset(
            Offset(
              size.width - child!.size.width,
              size.height - child!.size.height,
            ),
          ) +
          child!.size.center(Offset.zero);
    }
    (child!.parentData! as BoxParentData).offset =
        center - child!.size.center(Offset.zero);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    _updateOffset();
    super.applyPaintTransform(child, transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    _updateOffset();
    return super.hitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _updateOffset();
    final currentOffset = (child!.parentData! as BoxParentData).offset;
    if (_lastPaintedOffset != currentOffset) {
      // Padding can move a cached rail layer without invoking its layout or
      // paint. The visible thumb still paints: invalidate cached semantics in
      // this frame, while keeping invalidation out of applyPaintTransform
      // (which is also called during the semantics flush).
      _lastPaintedOffset = currentOffset;
      markNeedsSemanticsUpdate();
    }
    super.paint(context, offset);
  }
}
