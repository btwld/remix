part of 'textfield.dart';

/// A customizable text field component that supports various styles and behaviors.
/// The text field integrates with the Mix styling system and follows Remix design patterns.
///
/// ## Example
///
/// ```dart
/// RemixTextField(
///   controller: _controller,
///   hintText: 'Enter your name',
///   helperText: 'Required field',
///   errorText: _nameError,
///   onChanged: (value) {
///     debugPrint('Value changed: $value');
///   },
///   style: TextFieldStyler(),
/// )
/// ```
class RemixTextField extends StatelessWidget {
  const RemixTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.error = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = .none,
    this.textDirection,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.maxLength,
    this.maxLengthEnforcement,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.onAppPrivateCommand,
    this.inputFormatters,
    this.showCursor,
    this.obscuringCharacter = '•',
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.smartDashesType,
    this.smartQuotesType,
    this.dragStartBehavior = .start,
    this.enableInteractiveSelection = true,
    this.selectionControls,
    this.onTap,
    this.onTapOutside,
    this.onPressUpOutside,
    this.onTapAlwaysCalled = false,
    this.scrollController,
    this.scrollPhysics,
    this.autofillHints,
    this.contentInsertionConfiguration,
    this.clipBehavior = .hardEdge,
    this.restorationId,
    this.stylusHandwritingEnabled = true,
    this.enableIMEPersonalizedLearning = true,
    this.contextMenuBuilder,
    this.spellCheckConfiguration,
    this.magnifierConfiguration,
    this.canRequestFocus = true,
    this.ignorePointers,
    this.undoController,
    this.groupId = EditableText,
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.semanticHint,
    this.excludeSemantics = false,
    this.style = const TextFieldStyler.create(),
    this.styleSpec,
  });

  /// Controls the text being edited.
  final TextEditingController? controller;

  /// Defines the keyboard focus for this widget.
  final FocusNode? focusNode;

  /// Undo controller for managing undo/redo operations.
  final UndoHistoryController? undoController;

  /// The group ID for the text field.
  final Object groupId;

  /// The type of keyboard to use for editing the text.
  final TextInputType? keyboardType;

  /// The type of action button to use for the keyboard.
  final TextInputAction? textInputAction;

  /// Configures how the platform keyboard will select an uppercase or lowercase keyboard.
  final TextCapitalization textCapitalization;

  /// The directionality of the text.
  final TextDirection? textDirection;

  /// Whether the text can be changed.
  final bool readOnly;

  /// Whether to show cursor.
  final bool? showCursor;

  /// Whether this text field should focus itself if nothing else is already focused.
  final bool autofocus;

  /// Whether to hide the text being edited.
  final bool obscureText;

  /// Character used for obscuring text if obscureText is true.
  final String obscuringCharacter;

  /// Whether to enable autocorrect.
  final bool autocorrect;

  /// Whether to show input suggestions as the user types.
  final bool enableSuggestions;

  /// Configuration for smart dashes.
  final SmartDashesType? smartDashesType;

  /// Configuration for smart quotes.
  final SmartQuotesType? smartQuotesType;

  /// The maximum number of lines for the text to span.
  final int? maxLines;

  /// The minimum number of lines to occupy when the content spans fewer lines.
  final int? minLines;

  /// Whether this widget's height will be sized to fill its parent.
  final bool expands;

  /// The maximum number of characters to allow in the text field.
  final int? maxLength;

  /// How the maxLength limit should be enforced.
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// Called when the user initiates a change to the TextField's value.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits editable content.
  final VoidCallback? onEditingComplete;

  /// Called when the user indicates that they are done editing the text in the field.
  final ValueChanged<String>? onSubmitted;

  /// This is used to receive a private command from the input method.
  final AppPrivateCommandCallback? onAppPrivateCommand;

  /// Optional input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the text field is enabled.
  final bool enabled;

  /// Defines how to handle drag start behavior.
  final DragStartBehavior dragStartBehavior;

  /// Whether to enable user interface affordances for changing the text selection.
  final bool enableInteractiveSelection;

  /// Replaces Remix's text selection handles when provided.
  /// The context menu is configured separately through [contextMenuBuilder].
  final TextSelectionControls? selectionControls;

  /// Called when the text field is tapped.
  final GestureTapCallback? onTap;

  /// Called when the user taps outside of this text field.
  final TapRegionCallback? onTapOutside;

  /// Called when tap up is detected outside of this text field.
  final TapRegionUpCallback? onPressUpOutside;

  /// Whether onTap should be called for every tap.
  final bool onTapAlwaysCalled;

  /// The ScrollController to use when vertically scrolling the input.
  final ScrollController? scrollController;

  /// The ScrollPhysics to use when vertically scrolling the input.
  final ScrollPhysics? scrollPhysics;

  /// A list of strings that helps the autofill service identify the type of this text input.
  final Iterable<String>? autofillHints;

  /// Configuration for content insertion.
  final ContentInsertionConfiguration? contentInsertionConfiguration;

  /// The content will be clipped (or not) according to this option.
  final Clip clipBehavior;

  /// Restoration ID to save and restore the state of the text field.
  final String? restorationId;

  /// Whether stylus handwriting is enabled.
  final bool stylusHandwritingEnabled;

  /// Whether to enable that the IME update personalized data.
  final bool enableIMEPersonalizedLearning;

  /// A context menu builder for the text field.
  ///
  /// When null, Remix shows its own Cut, Copy, Paste and Select All menu.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Configuration for spell checking.
  final SpellCheckConfiguration? spellCheckConfiguration;

  /// Configuration for text magnification.
  ///
  /// When null, Remix shows a framed lens on iOS and Android, in the platform's
  /// shape, and no magnifier on desktop.
  final TextMagnifierConfiguration? magnifierConfiguration;

  /// Whether this text field can request focus.
  final bool canRequestFocus;

  /// Whether to ignore pointer events.
  final bool? ignorePointers;

  /// Hint text to display when the text field is empty.
  final String? hintText;

  /// Helper text to display below the text field.
  final String? helperText;

  /// Label text to display above the text field.
  final String? label;

  /// Error text to display below the helper text.
  ///
  /// Puts the field in its error state, as [error] does, and is announced as
  /// the field's error. [helperText] stays a description beside it. Without
  /// it, a field in its error state announces [helperText] as the error.
  final String? errorText;

  /// Whether the text field is in error state.
  ///
  /// [errorText] also sets the error state.
  final bool error;

  bool get _hasError => error || errorText != null;

  /// A widget to display at the leading edge of the text field.
  final Widget? leading;

  /// A widget to display at the trailing edge of the text field.
  final Widget? trailing;

  /// The semantic label for the text field.
  final String? semanticLabel;

  /// The semantic hint for the text field.
  final String? semanticHint;

  /// Whether to exclude child semantics.
  final bool excludeSemantics;

  /// The style configuration for the text field.
  final TextFieldStyler style;

  /// The style spec for the text field.
  final TextFieldSpec? styleSpec;

  static final styleFrom = TextFieldStyler.new;

  @override
  Widget build(BuildContext context) => _RemixTextFieldBody(config: this);
}

class _RemixTextFieldBody extends StatefulWidget {
  const _RemixTextFieldBody({required this.config});

  final RemixTextField config;

  @override
  State<_RemixTextFieldBody> createState() => _RemixTextFieldBodyState();
}

class _RemixTextFieldBodyState extends State<_RemixTextFieldBody> {
  // Naked constructor props (cursor, textAlign) cannot be restyled from the
  // builder, and Naked hover/press cover only its subtree. This controller
  // is Mix resolution for chrome outside that subtree, not a second
  // interaction owner.
  late final WidgetStatesController _styleController;
  // Deliberate: changing ancestor wrappers would otherwise remount the field
  // and discard its uncontrolled draft.
  final _nakedTextFieldKey = GlobalKey();
  _RemixTextSelectionControls? _defaultSelectionControls;
  final _activePressSources = <_RemixTextFieldPressSource>{};
  // Naked owns an internal FocusNode when none is provided, but Remix still
  // needs the same node for chrome tap-to-focus. Sharing one node here is
  // the gap Naked does not close for label/padding taps.
  FocusNode? _internalFocusNode;
  // The last text of a message the caller cleared, kept while its row plays
  // its exit.
  final _leavingMessages = <_RemixFieldMessageKind, String>{};
  // The transition the last build resolved. A message cleared without one
  // leaves at once and must not replay an exit if a transition arrives later.
  RemixFieldMessageTransition? _messageTransition;
  bool _hasBuiltFirstFrame = false;
  Set<WidgetState> _addedStates = const {};

  FocusNode get _effectiveFocusNode =>
      widget.config.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hasBuiltFirstFrame = true;
    });
    _styleController = WidgetStatesController({
      if (!widget.config.enabled) .disabled,
      if (widget.config._hasError) .error,
    });
    if (widget.config.focusNode == null) {
      _internalFocusNode = FocusNode(
        debugLabel: '${widget.config.runtimeType} (internal)',
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final added = RemixAddedWidgetStates.of(context);
    for (final state in _addedStates.difference(added)) {
      _styleController.update(state, false);
    }
    for (final state in added) {
      _styleController.update(state, true);
    }
    _addedStates = added;
  }

  @override
  void didUpdateWidget(_RemixTextFieldBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldExternalFocusNode = oldWidget.config.focusNode;
    final newExternalFocusNode = widget.config.focusNode;

    if (!identical(oldExternalFocusNode, newExternalFocusNode)) {
      if (oldExternalFocusNode == null && newExternalFocusNode != null) {
        // Deliberate: the dispose must be deferred, not synchronous. This
        // state's didUpdateWidget runs before NakedTextField's, and Naked
        // reads the outgoing node's `hasFocus` to decide whether to move
        // focus onto the incoming one. Disposing here detaches the node and
        // unfocuses it first, so focus would be silently dropped across a
        // null -> external swap.
        final obsoleteInternalNode = _internalFocusNode!;
        _internalFocusNode = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          obsoleteInternalNode.dispose();
        });
      } else if (oldExternalFocusNode != null && newExternalFocusNode == null) {
        _internalFocusNode = FocusNode(
          debugLabel: '${widget.config.runtimeType} (internal)',
        );
      }
    }

    _trackLeavingMessage(
      .helper,
      oldWidget.config.helperText,
      widget.config.helperText,
    );
    _trackLeavingMessage(
      .error,
      oldWidget.config.errorText,
      widget.config.errorText,
    );

    _styleController
      ..update(.disabled, !widget.config.enabled)
      ..update(.error, widget.config._hasError);

    if (!widget.config.enabled || widget.config.ignorePointers == true) {
      _activePressSources.clear();
      _styleController.update(.pressed, false);
    }
    // Deliberate: the hover MouseRegion is unmounted while disabled and an
    // unmounted MouseRegion never fires onExit, so the hovered flag must be
    // cleared here. A pointer still over the field re-acquires it on re-enable
    // because MouseTracker dispatches enter events to newly mounted regions.
    if (!widget.config.enabled) {
      _styleController.update(.hovered, false);
    }
  }

  void _trackLeavingMessage(
    _RemixFieldMessageKind kind,
    String? oldText,
    String? newText,
  ) {
    if (newText != null || _messageTransition == null) {
      _leavingMessages.remove(kind);
    } else if (oldText != null) {
      _leavingMessages[kind] = oldText;
    }
  }

  void _updatePressSource(_RemixTextFieldPressSource source, bool pressed) {
    if (!mounted) return;

    if (pressed) {
      _activePressSources.add(source);
    } else {
      _activePressSources.remove(source);
    }
    _styleController.update(.pressed, _activePressSources.isNotEmpty);
  }

  TextSelectionControls _selectionControlsFor(Color color) {
    final controls = _defaultSelectionControls;
    if (controls != null && controls.color == color) return controls;
    return _defaultSelectionControls = _RemixTextSelectionControls(color);
  }

  @override
  void dispose() {
    _styleController.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  /// The row for one message, or `null` when it has nothing to show. A
  /// message that was just cleared keeps its row while the exit plays.
  Widget? _messageRow(
    _RemixFieldMessageKind kind,
    String? text,
    StyleSpec<TextSpec> styleSpec,
    RemixFieldMessageTransition? transition,
  ) {
    final leaving = transition == null ? null : _leavingMessages[kind];
    final shown = text ?? leaving;
    if (shown == null) return null;

    return _RemixFieldMessageRow(
      key: ValueKey(kind),
      text: shown,
      visible: text != null,
      styleSpec: styleSpec,
      transition: transition,
      animateEntrance: _hasBuiltFirstFrame,
      onExited: () {
        if (_leavingMessages.remove(kind) != null) setState(() {});
      },
    );
  }

  Widget _buildResolved(TextFieldSpec spec) {
    _messageTransition = spec.messageTransition;
    final config = widget.config;
    final isMultiline =
        config.expands || config.maxLines != 1 || (config.minLines ?? 1) > 1;
    final hintAlignment = isMultiline
        ? AlignmentDirectional.topStart
        : AlignmentDirectional.centerStart;
    final acceptsPointerEvents =
        config.enabled && config.ignorePointers != true;
    final helperIsError = config.error && config.errorText == null;
    final effectiveSemanticErrorText = config.errorText != null
        ? _joinSemanticText([config.errorText])
        : helperIsError
        ? _joinSemanticText([config.helperText])
        : null;
    final joinedSemanticHint = _joinSemanticText([
      config.semanticHint ?? config.hintText,
      if (!helperIsError) config.helperText,
    ]);
    // Deliberate: NakedTextField concatenates semanticHint and
    // semanticErrorText unconditionally without deduplicating, so a hint that
    // already equals the error text would be announced twice. Dropping the
    // hint here is what keeps the announcement single.
    final effectiveSemanticHint =
        joinedSemanticHint == effectiveSemanticErrorText
        ? null
        : joinedSemanticHint;

    // Handles, the iOS magnifier frame and the caret share this color.
    final selectionAccent =
        spec.cursorColor ??
        DefaultSelectionStyle.of(context).cursorColor ??
        switch (defaultTargetPlatform) {
          TargetPlatform.iOS || TargetPlatform.macOS => const Color(0xFF007AFF),
          _ => const Color(0xFF2196F3),
        };

    final nakedTextField = NakedTextField(
      key: _nakedTextFieldKey,
      groupId: config.groupId,
      controller: config.controller,
      focusNode: _effectiveFocusNode,
      undoController: config.undoController,
      keyboardType: config.keyboardType,
      textInputAction: config.textInputAction,
      textCapitalization: config.textCapitalization,
      textAlign: spec.textAlign ?? .start,
      textDirection: config.textDirection,
      readOnly: config.readOnly,
      showCursor: config.showCursor,
      autofocus: config.autofocus,
      obscuringCharacter: config.obscuringCharacter,
      obscureText: config.obscureText,
      autocorrect: config.autocorrect,
      smartDashesType: config.smartDashesType,
      smartQuotesType: config.smartQuotesType,
      enableSuggestions: config.enableSuggestions,
      maxLines: config.maxLines,
      minLines: config.minLines,
      expands: config.expands,
      maxLength: config.maxLength,
      maxLengthEnforcement: config.maxLengthEnforcement,
      onChanged: config.onChanged,
      onEditingComplete: config.onEditingComplete,
      onSubmitted: config.onSubmitted,
      onAppPrivateCommand: config.onAppPrivateCommand,
      inputFormatters: config.inputFormatters,
      enabled: config.enabled,
      error: config._hasError,
      cursorWidth: spec.cursorWidth ?? 2.0,
      cursorHeight: spec.cursorHeight,
      cursorRadius: spec.cursorRadius,
      cursorOpacityAnimates: spec.cursorOpacityAnimates,
      cursorColor: spec.cursorColor,
      selectionHeightStyle: spec.selectionHeightStyle ?? .tight,
      selectionWidthStyle: spec.selectionWidthStyle ?? .tight,
      keyboardAppearance: spec.keyboardAppearance,
      scrollPadding: spec.scrollPadding ?? const .all(20.0),
      dragStartBehavior: config.dragStartBehavior,
      enableInteractiveSelection: config.enableInteractiveSelection,
      selectionControls:
          config.selectionControls ?? _selectionControlsFor(selectionAccent),
      onTap: config.onTap,
      onTapAlwaysCalled: config.onTapAlwaysCalled,
      onTapOutside: config.onTapOutside,
      scrollController: config.scrollController,
      scrollPhysics: config.scrollPhysics,
      autofillHints: config.autofillHints,
      contentInsertionConfiguration: config.contentInsertionConfiguration,
      clipBehavior: config.clipBehavior,
      restorationId: config.restorationId,
      onTapUpOutside: config.onPressUpOutside,
      stylusHandwritingEnabled: config.stylusHandwritingEnabled,
      enableIMEPersonalizedLearning: config.enableIMEPersonalizedLearning,
      contextMenuBuilder:
          config.contextMenuBuilder ?? _remixTextFieldContextMenu,
      canRequestFocus: config.canRequestFocus,
      spellCheckConfiguration: config.spellCheckConfiguration,
      magnifierConfiguration:
          config.magnifierConfiguration ??
          _remixMagnifierConfiguration(selectionAccent),
      onFocusChange: (value) => _styleController.update(.focused, value),
      onPressChange: acceptsPointerEvents
          ? (bool pressed) => _updatePressSource(.editable, pressed)
          : null,
      ignorePointers: config.ignorePointers,
      // excludeSemantics is deliberately not forwarded: Remix excludes the
      // whole composite below, which also covers the label, helper, and
      // accessories that live outside this subtree. Forwarding as well would
      // be a second, redundant boundary inside the first.
      semanticLabel: config.semanticLabel ?? config.label,
      semanticHint: effectiveSemanticHint,
      semanticErrorText: effectiveSemanticErrorText,
      builder: (BuildContext context, _, Widget editableText) {
        final textFieldState = NakedTextFieldState.of(context);
        final styledEditableText = StyleSpecBuilder(
          styleSpec: spec.text,
          builder: (context, textSpec) => DefaultTextStyle.merge(
            style: textSpec.style,
            child: editableText,
          ),
        );

        final editableWithHint = config.hintText != null
            ? Stack(
                alignment: hintAlignment,
                children: [
                  if (textFieldState.text.isEmpty)
                    Positioned.fill(
                      child: Align(
                        alignment: hintAlignment,
                        child: ExcludeSemantics(
                          child: StyledText(
                            config.hintText!,
                            styleSpec: spec.hintText,
                          ),
                        ),
                      ),
                    ),
                  styledEditableText,
                ],
              )
            : styledEditableText;

        return config._hasError
            ? Semantics(
                validationResult: SemanticsValidationResult.invalid,
                child: editableWithHint,
              )
            : editableWithHint;
      },
    );

    final textFieldWithSelection = DefaultSelectionStyle.merge(
      selectionColor: spec.text.spec.selectionColor,
      child: nakedTextField,
    );

    final withAccessories = RemixBoxAdapter(
      styleSpec: spec.container,
      containerEffects: spec.containerEffects,
      child: Row(
        spacing: spec.spacing ?? 0,
        crossAxisAlignment:
            spec.crossAxisAlignment ?? CrossAxisAlignment.center,
        textBaseline: TextBaseline.alphabetic,
        children: [
          ?config.leading,
          Expanded(child: textFieldWithSelection),
          ?config.trailing,
        ],
      ),
    );

    final helperRow = _messageRow(
      _RemixFieldMessageKind.helper,
      config.helperText,
      spec.helperText,
      spec.messageTransition,
    );
    final errorRow = _messageRow(
      _RemixFieldMessageKind.error,
      config.errorText,
      spec.errorText,
      spec.messageTransition,
    );
    final needsWrapper =
        config.label != null || helperRow != null || errorRow != null;
    Widget composite = needsWrapper
        ? FlexBox(
            styleSpec: spec.layout,
            children: [
              if (config.label != null)
                ExcludeSemantics(
                  child: StyledText(config.label!, styleSpec: spec.label),
                ),
              withAccessories,
              ?helperRow,
              ?errorRow,
            ],
          )
        : withAccessories;

    // Naked selection gestures do not cover Remix chrome (label, helper,
    // decorated padding). This detector only forwards those hits.
    composite = _RemixTextFieldFallbackGestureDetector(
      enabled: acceptsPointerEvents,
      onTapAlwaysCalled: config.onTapAlwaysCalled,
      onPressChange: (bool pressed) => _updatePressSource(.fallback, pressed),
      onTap: () {
        if (config.canRequestFocus && _effectiveFocusNode.canRequestFocus) {
          _effectiveFocusNode.requestFocus();
        }
        config.onTap?.call();
      },
      child: composite,
    );

    if (config.enabled) {
      composite = MouseRegion(
        onEnter: (_) => _styleController.update(.hovered, true),
        onExit: (_) => _styleController.update(.hovered, false),
        cursor: SystemMouseCursors.text,
        child: composite,
      );
    }

    return config.excludeSemantics
        ? ExcludeSemantics(child: composite)
        : composite;
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;

    return RemixStyleSpecBuilder<TextFieldSpec>(
      style: _baseStyle.merge(config.style),
      styleSpec: config.styleSpec,
      controller: _styleController,
      builder: (context, spec) => _buildResolved(spec),
    );
  }
}

enum _RemixTextFieldPressSource { editable, fallback }

enum _RemixFieldMessageKind { helper, error }

class _RemixTextFieldFallbackGestureDetector extends StatelessWidget {
  const _RemixTextFieldFallbackGestureDetector({
    required this.enabled,
    required this.onTapAlwaysCalled,
    required this.onPressChange,
    required this.onTap,
    required this.child,
  });

  final bool enabled;
  final bool onTapAlwaysCalled;
  final ValueChanged<bool> onPressChange;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return TextSelectionGestureDetector(
      onTapTrackReset: () => onPressChange(false),
      onTapDown: (_) => onPressChange(true),
      onSingleTapUp: (_) => onPressChange(false),
      onSingleTapCancel: () => onPressChange(false),
      onUserTap: onTap,
      onDoubleTapDown: (_) => onPressChange(false),
      onTripleTapDown: (_) => onPressChange(false),
      onDragSelectionStart: (_) => onPressChange(false),
      onUserTapAlwaysCalled: onTapAlwaysCalled,
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}

String? _joinSemanticText(Iterable<String?> values) {
  final pieces = <String>[];
  for (final value in values) {
    final normalized = value?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        pieces.contains(normalized)) {
      continue;
    }
    pieces.add(normalized);
  }

  return pieces.isEmpty ? null : pieces.join('\n');
}

/// Selection handles for the styled field, in the Remix cursor color.
///
/// Handles follow the platform: a stem along the selected line with a dot on
/// iOS, a teardrop under the line on Android and Fuchsia, and none on desktop,
/// as in Flutter's own text fields. As on iOS, a collapsed selection keeps an
/// invisible handle that still takes gestures.
/// Menu ownership stays with [EditableText.contextMenuBuilder], and the raw
/// Naked field stays handle-free.
class _RemixTextSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  _RemixTextSelectionControls(this.color);

  // Teardrop handle diameter, as in Material.
  static const double _teardropSize = 22;
  // Dot radius and stem overlap of the stem handle, as in Cupertino.
  static const double _dotRadius = 6;
  static const double _dotOverlap = 1.5;

  final Color color;

  static _HandleShape get _shape => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => .stem,
    TargetPlatform.android || TargetPlatform.fuchsia => .teardrop,
    // Desktop fields have no touch handles. An invisible handle would sit
    // over the caret and take the second click of a double-click.
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => .none,
  };

  @override
  Size getHandleSize(double textLineHeight) => switch (_shape) {
    .stem => Size(
      _dotRadius * 2,
      textLineHeight + _dotRadius * 2 - _dotOverlap,
    ),
    .teardrop => const Size.square(_teardropSize),
    .none => Size.zero,
  };

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) {
    if (_shape == .none) return Offset.zero;
    if (_shape == .stem) {
      final size = getHandleSize(textLineHeight);

      return switch (type) {
        // Dot above the line; the stem ends at the bottom of the line.
        TextSelectionHandleType.left => Offset(size.width / 2, size.height),
        // Dot below the line; the stem starts at the top of the line.
        TextSelectionHandleType.right => Offset(
          size.width / 2,
          size.height - 2 * _dotRadius + _dotOverlap,
        ),
        TextSelectionHandleType.collapsed => Offset(
          size.width / 2,
          textLineHeight + (size.height - textLineHeight) / 2,
        ),
      };
    }

    return switch (type) {
      TextSelectionHandleType.left => const Offset(_teardropSize, 0),
      TextSelectionHandleType.right => Offset.zero,
      TextSelectionHandleType.collapsed => const Offset(_teardropSize / 2, -4),
    };
  }

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final shape = _shape;
    if (shape == .none) return const SizedBox.shrink();
    final size = getHandleSize(textLineHeight);
    final stem = shape == .stem;
    final Widget paint = type == TextSelectionHandleType.collapsed && stem
        ? const SizedBox.expand()
        : CustomPaint(
            painter: stem
                ? _StemHandlePainter(color)
                : _TeardropHandlePainter(color),
            size: size,
          );

    Widget handle = SizedBox.fromSize(
      key: const ValueKey('remix-text-selection-handle'),
      size: size,
      // As in Cupertino, iOS handles ignore taps so a tap reaches the field.
      child: stem
          ? paint
          : GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onTap,
              child: paint,
            ),
    );

    if (stem) {
      // The right handle is the left handle turned upside down.
      if (type == TextSelectionHandleType.right) {
        handle = Transform.rotate(angle: math.pi, child: handle);
      }

      return handle;
    }

    // The teardrop points up-left; turn it to point at the selection.
    return switch (type) {
      TextSelectionHandleType.left => Transform.rotate(
        angle: math.pi / 2,
        child: handle,
      ),
      TextSelectionHandleType.right => handle,
      TextSelectionHandleType.collapsed => Transform.rotate(
        angle: math.pi / 4,
        child: handle,
      ),
    };
  }
}

enum _HandleShape { stem, teardrop, none }

/// A dot at the top with a 2 px stem down to the bottom edge.
class _StemHandlePainter extends CustomPainter {
  const _StemHandlePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const r = _RemixTextSelectionControls._dotRadius;
    final path = Path()
      ..addOval(Rect.fromCircle(center: const Offset(r, r), radius: r))
      ..addRect(
        Rect.fromLTRB(
          r - 1,
          2 * r - _RemixTextSelectionControls._dotOverlap,
          r + 1,
          size.height,
        ),
      );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StemHandlePainter oldDelegate) =>
      color != oldDelegate.color;
}

/// A circle with a square top-left quadrant, pointing up-left.
class _TeardropHandlePainter extends CustomPainter {
  const _TeardropHandlePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(radius, radius), radius: radius))
      ..addRect(Rect.fromLTWH(0, 0, radius, radius));
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TeardropHandlePainter oldDelegate) =>
      color != oldDelegate.color;
}

/// Baseline style merged beneath the user-supplied style.
///
/// It seeds the [FlexBox] wrapper (the [TextFieldSpec.layout]) with a vertical,
/// min-size, start-aligned layout and 8px spacing. Merging it underneath the
/// caller's style means customizing a single layout property (for example,
/// `.layout(.spacing(12))`) keeps the remaining defaults instead of falling
/// back to `FlexBox`'s horizontal / max / center defaults.
final TextFieldStyler _baseStyle = TextFieldStyler(
  layout: FlexBoxStyler()
      .direction(.vertical)
      .mainAxisSize(.min)
      .crossAxisAlignment(.start)
      .spacing(8),
);
