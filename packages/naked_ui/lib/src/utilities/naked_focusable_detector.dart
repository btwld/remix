import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../mixins/naked_mixins.dart';

/// A focus boundary with optional hover detection, actions, and shortcuts.
///
/// Disabling this widget suppresses hover callbacks and omits its actions and
/// shortcuts. It does not suppress [onFocusChange] or [onKeyEvent]. In
/// directional navigation mode, focus requests still follow [canRequestFocus].
class NakedFocusableDetector extends StatefulWidget {
  /// Creates an interaction detector around [child].
  const NakedFocusableDetector({
    super.key,
    required this.child,
    this.enabled = true,
    this.autofocus = false,
    this.canRequestFocus = true,
    this.descendantsAreFocusable = true,
    this.descendantsAreTraversable = true,
    this.skipTraversal = false,
    this.includeSemantics = true,
    this.onFocusChange,
    this.onHoverChange,
    this.onEnableChange,
    this.onKeyEvent,

    this.focusNode,
    this.mouseCursor,
    this.shortcuts,
    this.actions,
    this.debugLabel,
  });

  /// The widget to wrap with interaction detection.
  final Widget child;

  /// Whether this widget is enabled for interaction.
  final bool enabled;

  /// Whether to autofocus when first built.
  final bool autofocus;

  /// Whether this node can request focus.
  final bool canRequestFocus;

  /// Whether descendants can receive focus.
  final bool descendantsAreFocusable;

  /// Whether descendants participate in focus traversal.
  final bool descendantsAreTraversable;

  /// Whether focus traversal skips this widget's focus node.
  final bool skipTraversal;

  /// Whether to include focus semantics.
  final bool includeSemantics;

  /// Called when the focus state changes.
  final ValueChanged<bool>? onFocusChange;

  /// Called when the hover state changes while [enabled] is true.
  ///
  /// Providing this callback adds a [MouseRegion].
  final ValueChanged<bool>? onHoverChange;

  /// Called when the enabled state changes.
  final ValueChanged<bool>? onEnableChange;

  /// The handler for key events received by the focus node.
  final FocusOnKeyEventCallback? onKeyEvent;

  /// The externally managed focus node, if provided.
  final FocusNode? focusNode;

  /// The mouse cursor, used only when [onHoverChange] is provided.
  final MouseCursor? mouseCursor;

  /// The keyboard shortcuts available while [enabled] is true.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The intent actions available while [enabled] is true.
  final Map<Type, Action<Intent>>? actions;

  /// The debug label for the internally managed focus node.
  final String? debugLabel;

  @override
  State<NakedFocusableDetector> createState() => _NakedFocusableDetectorState();
}

class _NakedFocusableDetectorState extends State<NakedFocusableDetector>
    with FocusNodeMixin<NakedFocusableDetector> {
  bool _wasEnabled = true;

  @override
  FocusNode? get widgetProvidedNode => widget.focusNode;

  @override
  String get focusNodeDebugLabel =>
      widget.debugLabel ?? 'NakedFocusableDetector';

  @override
  void initState() {
    super.initState();
    _wasEnabled = widget.enabled;
  }

  void _handleEnabledChange() {
    if (widget.onEnableChange != null && widget.enabled != _wasEnabled) {
      widget.onEnableChange!(widget.enabled);
    }
    _wasEnabled = widget.enabled;
  }

  @override
  void didUpdateWidget(NakedFocusableDetector oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.enabled != oldWidget.enabled) {
      _handleEnabledChange();
    }
  }

  // Focus updates the node during build, but its cached semantics wait for
  // the focus notification. Read the attached node below Focus so an enabled
  // change and its accessibility action land in the same frame.
  Widget _buildFocusSemantics(BuildContext context) {
    final node = Focus.of(context, scopeOk: true);
    final focusable = node.canRequestFocus;
    return Semantics(
      focusable: focusable,
      focused: focusable ? node.hasPrimaryFocus : null,
      onFocus: focusable && defaultTargetPlatform != TargetPlatform.iOS
          ? node.requestFocus
          : null,
      child: widget.child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigationMode =
        MediaQuery.maybeNavigationModeOf(context) ?? NavigationMode.traditional;
    // Preserve directional focus navigation when interaction is disabled.
    final effectiveCanRequestFocus =
        navigationMode == NavigationMode.directional
        ? widget.canRequestFocus
        : widget.enabled && widget.canRequestFocus;

    Widget result = Focus(
      focusNode: effectiveFocusNode,
      autofocus: widget.autofocus,
      onFocusChange: widget.onFocusChange,
      onKeyEvent: widget.onKeyEvent,

      canRequestFocus: effectiveCanRequestFocus,
      skipTraversal: widget.skipTraversal,
      descendantsAreFocusable: widget.descendantsAreFocusable,
      descendantsAreTraversable: widget.descendantsAreTraversable,
      includeSemantics: false,
      child: widget.includeSemantics
          ? Builder(builder: _buildFocusSemantics)
          : widget.child,
    );

    // Keep the hover region and cursor when disabled, but suppress callbacks.
    if (widget.onHoverChange != null) {
      result = MouseRegion(
        onEnter: widget.enabled ? (_) => widget.onHoverChange!(true) : null,
        onExit: widget.enabled ? (_) => widget.onHoverChange!(false) : null,
        cursor: widget.mouseCursor ?? MouseCursor.defer,
        child: result,
      );
    }

    // Keep the child mounted when disabling the bindings.
    final actions = widget.actions;
    if (actions != null && actions.isNotEmpty) {
      result = Actions(
        actions: widget.enabled ? actions : const {},
        child: result,
      );
    }

    final shortcuts = widget.shortcuts;
    if (shortcuts != null && shortcuts.isNotEmpty) {
      result = Shortcuts(
        shortcuts: widget.enabled ? shortcuts : const {},
        child: result,
      );
    }

    return result;
  }
}
