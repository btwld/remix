part of 'color_picker.dart';

/// The words a [RemixColorPicker] gives assistive technology.
///
/// The defaults are English. Pass localized strings and formatters for other
/// languages.
@immutable
class RemixColorPickerLabels {
  /// Creates the labels for a color picker.
  const RemixColorPickerLabels({
    this.area = 'Saturation and brightness',
    this.areaValue = RemixColorPickerLabels.defaultAreaValue,
    this.increaseBrightness = 'Increase brightness',
    this.decreaseBrightness = 'Decrease brightness',
    this.hue = 'Hue',
    this.hueValue = RemixColorPickerLabels.defaultHueValue,
    this.alpha = 'Opacity',
    this.alphaValue = RemixColorPickerLabels.defaultAlphaValue,
    this.input = 'Hex color',
    this.invalidInput = 'Enter a hex color',
    this.swatches = 'Swatches',
    this.swatch = RemixColorPicker.formatHex,
  });

  /// Names the saturation and brightness area.
  final String area;

  /// Speaks the area's value from two fractions between 0 and 1.
  final String Function(double saturation, double brightness) areaValue;

  /// Names the assistive action that raises brightness by one step.
  final String increaseBrightness;

  /// Names the assistive action that lowers brightness by one step.
  final String decreaseBrightness;

  /// Names the hue bar.
  final String hue;

  /// Speaks the hue from degrees between 0 and 360.
  final String Function(double degrees) hueValue;

  /// Names the opacity bar.
  final String alpha;

  /// Speaks the opacity from a fraction between 0 and 1.
  final String Function(double alpha) alphaValue;

  /// Names the hex input.
  final String input;

  /// The error announced when Enter is pressed on text that is not a color.
  final String invalidInput;

  /// Names the group of swatches.
  final String swatches;

  /// Names one swatch. Defaults to its hex text.
  final String Function(Color color) swatch;

  /// "Saturation 40%, brightness 80%".
  static String defaultAreaValue(double saturation, double brightness) =>
      'Saturation ${(saturation * 100).round()}%, '
      'brightness ${(brightness * 100).round()}%';

  /// "210 degrees".
  static String defaultHueValue(double degrees) => '${degrees.round()} degrees';

  /// "80%".
  static String defaultAlphaValue(double alpha) => '${(alpha * 100).round()}%';
}

/// Builds a caller's part of a [RemixColorPicker] from the current color.
typedef RemixColorPickerPartBuilder =
    Widget Function(BuildContext context, HSVColor value);

/// A color picker: a saturation and brightness area, a hue bar, an optional
/// opacity bar, an optional hex input, and optional swatches.
///
/// The value is an [HSVColor], which keeps the hue of a gray and the
/// saturation of black, so dragging through either does not reset the other
/// controls. Pass [value] and apply [onChanged] to own the color. Leave
/// [value] null to let the picker keep its own, starting from
/// [initialValue]; [onChanged] still reports every change.
///
/// Every control is keyboard operable. The area and the bars take arrow keys,
/// Shift for larger steps, Page Up and Page Down, Home and End. The hex input
/// commits on Enter, focus loss or a pointer down outside the field. Escape
/// restores the current color's text. Hiding or disabling the field discards
/// a pending edit. The swatches are one focus stop with arrow keys between them.
///
/// [header], [details] and [swatchesLeading] place a caller's widgets inside
/// the picker's container: above the area, between the input and the
/// swatches, and at the start of the swatch row. Each builds from the current
/// color, and each owns its own behavior and semantics.
///
/// ```dart
/// RemixColorPicker(
///   value: color,
///   onChanged: (next) => setState(() => color = next),
///   swatches: const [Color(0xFF2F6BFF), Color(0xFF16A34A)],
/// )
/// ```
class RemixColorPicker extends StatefulWidget {
  /// Creates a color picker.
  const RemixColorPicker({
    super.key,
    this.value,
    this.initialValue = const HSVColor.fromAHSV(1, 223, 0.82, 1),
    this.onChanged,
    this.enabled = true,
    this.showAlpha = true,
    this.showInput = true,
    this.swatches = const [],
    this.header,
    this.details,
    this.swatchesLeading,
    this.labels = const RemixColorPickerLabels(),
    this.semanticLabel,
    this.style = const ColorPickerStyler.create(),
    this.styleSpec,
  });

  /// The color the caller owns. Null lets the picker own it.
  final HSVColor? value;

  /// The starting color when [value] is null.
  final HSVColor initialValue;

  /// Called with each requested color.
  ///
  /// Edits before the next build use the latest request. The picker still
  /// displays and announces [value] in controlled mode. Rebuilding with a
  /// new or unchanged [value] settles the request. If the owner does not
  /// rebuild, the request expires at the end of the frame.
  ///
  /// With a [value] and no [onChanged] the picker is read-only.
  final ValueChanged<HSVColor>? onChanged;

  /// Whether the picker responds to input.
  final bool enabled;

  /// Whether to show the opacity bar and apply alpha digits from the input.
  ///
  /// When false, every color the picker requests keeps the current alpha.
  final bool showAlpha;

  /// Whether to show the hex input.
  final bool showInput;

  /// Colors offered as one-press choices.
  ///
  /// The swatch row is hidden when this is empty and [swatchesLeading] is
  /// null.
  final List<Color> swatches;

  /// Builds a part above the area, such as a title row.
  final RemixColorPickerPartBuilder? header;

  /// Builds a part between the input and the swatches, such as a readout.
  final RemixColorPickerPartBuilder? details;

  /// Builds a part at the start of the swatch row, such as an add button.
  ///
  /// It sits outside the swatch group. The row shows when there is a leading
  /// part or at least one swatch.
  final RemixColorPickerPartBuilder? swatchesLeading;

  /// The words given to assistive technology.
  final RemixColorPickerLabels labels;

  /// Names the whole picker, such as "Accent color".
  final String? semanticLabel;

  /// The style to resolve.
  final ColorPickerStyler style;

  /// A resolved spec that replaces [style].
  final ColorPickerSpec? styleSpec;

  /// Creates a [ColorPickerStyler].
  static final styleFrom = ColorPickerStyler.new;

  /// Writes [color] as `#RRGGBB`, or `#RRGGBBAA` when it is not opaque.
  static String formatHex(Color color) => _formatHex(color);

  /// Reads 3, 4, 6 or 8 hex digits, with or without `#`. Alpha comes last.
  ///
  /// Returns null when [text] is not a hex color.
  static Color? tryParseHex(String text) => _tryParseHex(text);

  /// Commits a pending hex edit in the nearest picker above [context].
  ///
  /// A valid change reaches [onChanged] synchronously. When a request is
  /// pending, [onCommitted] runs after the frame, if [context] is still
  /// mounted. Read the updated widget there to use the color the owner
  /// accepted, including the previous color if the owner declined.
  ///
  /// With no pending request, or outside a picker, [onCommitted] runs
  /// immediately.
  static void commitInput(BuildContext context, {VoidCallback? onCommitted}) {
    if (!context.mounted) return;
    final picker = context.findAncestorStateOfType<_RemixColorPickerState>();
    picker?._commitText();
    if (onCommitted == null) return;
    // A pointer down or a focus change may already have consumed the edit.
    if (picker?._requested == null) {
      onCommitted();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onCommitted();
      });
    }
  }

  @override
  State<RemixColorPicker> createState() => _RemixColorPickerState();
}

class _RemixColorPickerState extends State<RemixColorPicker> {
  late final _states = WidgetStatesController();
  late final _text = TextEditingController();
  late final _inputFocus = FocusNode(debugLabel: 'RemixColorPicker input');
  late final _inputStates = WidgetStatesController();
  late HSVColor _own = widget.initialValue;
  bool _invalid = false;

  /// Whether the input holds text the user typed and has not committed.
  bool _edited = false;

  /// The color requested since the last frame. A second change before the
  /// owner rebuilds builds on it instead of undoing it.
  HSVColor? _requested;

  HSVColor get _hsv => widget.value ?? _own;

  HSVColor get _base => _requested ?? _hsv;

  bool get _interactive =>
      widget.enabled && (widget.value == null || widget.onChanged != null);

  Color get _color => _shown(_hsv.toColor());

  Color _shown(Color color) =>
      widget.showAlpha ? color : color.withValues(alpha: 1);

  @override
  void initState() {
    super.initState();
    _states.update(WidgetState.disabled, !_interactive);
    _text.text = _formatHex(_color);
  }

  @override
  void didUpdateWidget(RemixColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new owner value supersedes any proposal, even when unchanged.
    _requested = null;
    _states.update(WidgetState.disabled, !_interactive);
    // Dropping `value` hands the color over at the last one the caller showed.
    if (widget.value == null && oldWidget.value != null) {
      _own = oldWidget.value!;
    }
    // A removed input has no listener left to report losing focus or hover.
    if (oldWidget.showInput && !widget.showInput) _inputStates.value = {};
    _syncText(force: !_interactive || !widget.showInput);
  }

  @override
  void dispose() {
    _states.dispose();
    _inputStates.dispose();
    _text.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  /// Shows the current color in the input, unless the user has an edit
  /// pending there.
  void _syncText({bool force = false}) {
    if (_edited && !force) return;
    _edited = false;
    _invalid = false;
    final hex = _formatHex(_color);
    if (_text.text == hex) return;
    _text.value = TextEditingValue(
      text: hex,
      selection: TextSelection.collapsed(offset: hex.length),
    );
  }

  void _request(HSVColor next) {
    if (next == _base) return;
    if (_requested == null) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _requested = null)
        ..ensureVisualUpdate();
    }
    _requested = next;
    if (widget.value == null) {
      setState(() => _own = next);
      _syncText();
    }
    widget.onChanged?.call(next);
  }

  HSVColor _withColor(HSVColor current, Color color) {
    final next = _hsvFromColor(color, current);

    return widget.showAlpha ? next : next.withAlpha(current.alpha);
  }

  /// Commit before the slider calculates a step or drops a duplicate.
  /// The painted color and semantic previews still come from [_hsv].
  HSVColor _inputColor() {
    _commitText();

    return _base;
  }

  /// Applies the input's pending edit. Returns false when it is not a color.
  bool _commitText() {
    if (!_edited || !_interactive) return true;
    final parsed = _tryParseHex(_text.text);
    if (parsed == null) return false;
    // Consumed before onChanged, which may move focus and blur the input.
    _edited = false;
    final current = _base;
    if (!_sameColor(_shown(parsed), _shown(current.toColor()))) {
      _request(_withColor(current, parsed));
    }
    // An owner that declines leaves the old color; one that accepts shows
    // the new color when it rebuilds the picker.
    setState(() => _syncText(force: true));

    return true;
  }

  void _handleSubmitted(String _) {
    final valid = _commitText();
    if (_invalid == valid) setState(() => _invalid = !valid);
  }

  void _handleInputFocus(bool focused) {
    if (!focused && !_commitText()) setState(() => _syncText(force: true));
  }

  // A pointer down outside commits before anything acts on the pointer up,
  // such as a button that closes the picker. Focus then follows the
  // platform's default.
  void _handleTapOutside(PointerDownEvent event) {
    _commitText();
    final context = _inputFocus.context;
    if (context == null) return;
    Actions.invoke(
      context,
      EditableTextTapOutsideIntent(
        focusNode: _inputFocus,
        pointerDownEvent: event,
      ),
    );
  }

  KeyEventResult _handleInputKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_edited) {
      return KeyEventResult.ignored;
    }
    setState(() => _syncText(force: true));

    return KeyEventResult.handled;
  }

  static void _reveal(BuildContext context) {
    if (!context.mounted) return;
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(context, alignmentPolicy: policy);
    }
  }

  Widget _fill(
    BuildContext context,
    ColorPickerSpec spec,
    BoxSpec box,
    Color color,
  ) {
    return CustomPaint(
      painter: _FillPainter(
        box,
        Directionality.of(context),
        color,
        _Checker.of(spec),
      ),
      size: Size.infinite,
    );
  }

  Widget _thumb(BuildContext context, ColorPickerSpec spec, Color color) {
    return IgnorePointer(
      child: Box(
        styleSpec: spec.thumb,
        child: _fill(context, spec, spec.thumb.spec, color),
      ),
    );
  }

  Widget _part(
    Set<WidgetState> states,
    Widget Function(BuildContext context, ColorPickerSpec spec) builder,
  ) {
    return _ColorPickerPart(
      states: states,
      style: widget.style,
      styleSpec: widget.styleSpec,
      builder: builder,
    );
  }

  Widget _buildArea(HSVColor hsv) {
    final labels = widget.labels;
    Offset position(HSVColor color) => Offset(color.saturation, color.value);

    return NakedAreaSlider(
      value: position(hsv),
      readInputValue: () => position(_inputColor()),
      onChanged: _interactive
          ? (next) => _request(_base.withSaturation(next.dx).withValue(next.dy))
          : null,
      enabled: widget.enabled,
      mouseCursor: SystemMouseCursors.precise,
      semanticLabel: labels.area,
      semanticFormatterCallback: (value) =>
          labels.areaValue(value.dx, value.dy),
      verticalSemanticActionLabels: (
        increase: labels.increaseBrightness,
        decrease: labels.decreaseBrightness,
      ),
      builder: (context, state, _) => _part(state.states, (context, spec) {
        // The marker keeps pointer positions on the painted area when the
        // box carries a margin, padding or border.
        return Box(
          styleSpec: spec.area,
          child: NakedAreaSliderTrack(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _AreaPainter(
                      spec.area.spec,
                      Directionality.of(context),
                      hsv.hue,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: _centeredOn(
                    state.thumbAlignment,
                    _thumb(context, spec, hsv.withAlpha(1).toColor()),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildBar({
    required double Function(HSVColor color) valueOf,
    required double max,
    required String label,
    required String Function(double value) formatter,
    required ValueChanged<double> onChanged,
    required List<Color> colors,
    required Color thumbColor,
    bool checkered = false,
  }) {
    List<double> values(HSVColor color) => [valueOf(color).clamp(0, max)];

    return NakedSlider(
      values: values(_hsv),
      readInputValues: () => values(_inputColor()),
      max: max,
      step: max / 100 >= 1 ? 1 : max / 100,
      onChanged: _interactive ? (values) => onChanged(values.single) : null,
      enabled: widget.enabled,
      enableFeedback: false,
      semanticLabels: [label],
      semanticFormatterCallbacks: [formatter],
      builder: (context, state, _) {
        final states = {
          ...state.states.where((s) => s != WidgetState.focused),
          if (state.focusedThumbIndex == 0 && !state.isDisabled)
            WidgetState.focused,
        };

        return _part(states, (context, spec) {
          final thumb = _boxSize(spec.thumb.spec, 20);
          final thickness = _boxSize(spec.track.spec, 12).height;
          final inset = thumb.width / 2;

          return SizedBox(
            height: math.max(_minHitExtent, math.max(thumb.height, thickness)),
            child: Center(
              child: StyleSpecBuilder(
                styleSpec: spec.track,
                // One transformed box measures the rail. Clip and paint its
                // foreground below the thumb, which can overhang both edges.
                builder: (context, track) {
                  final padding = (track.padding ?? EdgeInsets.zero).add(
                    track.decoration?.padding ?? EdgeInsets.zero,
                  );
                  return Container(
                    margin: track.margin,
                    constraints: track.constraints,
                    transform: track.transform,
                    transformAlignment: track.transformAlignment,
                    child: Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        Container(
                          alignment: track.alignment,
                          decoration: track.decoration,
                          foregroundDecoration: track.foregroundDecoration,
                          padding: track.padding,
                          clipBehavior: track.clipBehavior ?? Clip.none,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _TrackPainter(
                              track,
                              Directionality.of(context),
                              colors: colors,
                              inset: inset,
                              checker: checkered ? _Checker.of(spec) : null,
                            ),
                          ),
                        ),
                        Padding(
                          padding: padding.add(
                            EdgeInsets.symmetric(horizontal: inset),
                          ),
                          child: NakedSliderTrack(
                            child: _centeredOn(
                              Alignment(state.visualPercentageAt(0) * 2 - 1, 0),
                              _thumb(context, spec, thumbColor),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        });
      },
    );
  }

  // The field's states resolve its style here, outside NakedTextField,
  // because the cursor color is a constructor argument.
  Widget _buildInput() {
    return ListenableBuilder(
      listenable: _inputStates,
      builder: (context, _) => _part(
        {
          ..._inputStates.value,
          if (!_interactive) WidgetState.disabled,
          if (_invalid) WidgetState.error,
        },
        (context, spec) {
          final textStyle = spec.inputText.spec.style;

          return Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _handleInputKey,
            child: NakedTextField(
              controller: _text,
              focusNode: _inputFocus,
              enabled: _interactive,
              error: _invalid,
              // EditableText removes newlines before custom formatters when
              // maxLines is 1. Let the formatter reject the original edit.
              maxLines: null,
              // On web a DOM input also strips newlines before Flutter sees
              // the paste. A textarea preserves them and Done still submits.
              keyboardType: kIsWeb
                  ? TextInputType.multiline
                  : TextInputType.text,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                // Rejects an edit that cannot become a hex color whole, so
                // no filtering or truncation turns it into another color.
                TextInputFormatter.withFunction(
                  (old, next) => _isHexDraft(next.text) ? next : old,
                ),
              ],
              cursorColor: textStyle?.color,
              onChanged: (_) {
                _edited = true;
                if (_invalid) setState(() => _invalid = false);
              },
              onTapOutside: _handleTapOutside,
              // Keeps focus in the field after Enter.
              onEditingComplete: () {},
              onSubmitted: _handleSubmitted,
              onFocusChange: (focused) {
                _inputStates.update(WidgetState.focused, focused);
                _handleInputFocus(focused);
              },
              onHoverChange: (hovered) =>
                  _inputStates.update(WidgetState.hovered, hovered),
              onPressChange: (pressed) =>
                  _inputStates.update(WidgetState.pressed, pressed),
              semanticLabel: widget.labels.input,
              semanticErrorText: _invalid ? widget.labels.invalidInput : null,
              builder: (context, _, editableText) => Box(
                styleSpec: spec.input,
                child: StyleSpecBuilder(
                  styleSpec: spec.inputText,
                  builder: (context, text) => DefaultTextStyle.merge(
                    style: text.style,
                    // Keep the edit on one line at large text scales while
                    // allowing the caret to scroll horizontally into view.
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: IntrinsicWidth(child: editableText),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSwatches(
    BuildContext context,
    ColorPickerSpec rootSpec,
    HSVColor hsv,
  ) {
    // The draft callback can mutate the caller's list on pointer down,
    // before the radio reports the chosen index on pointer up.
    final swatches = List<Color>.of(widget.swatches, growable: false);
    final leading = widget.swatchesLeading;
    final current = _color;
    final selected = swatches.indexWhere(
      (swatch) => _sameColor(_shown(swatch), current),
    );

    final repeats = <Color, int>{};
    final radios = [
      for (final (index, swatch) in swatches.indexed)
        Builder(
          // Keyed by color and repeat, so focus stays on a swatch that moves.
          key: ValueKey((
            swatch,
            repeats.update(swatch, (n) => n + 1, ifAbsent: () => 0),
          )),
          builder: (radioContext) => NakedRadio<int>(
            value: index,
            semanticLabel: widget.labels.swatch(_shown(swatch)),
            // Arrow keys move focus without scrolling, so a swatch row that
            // scrolls brings the focused swatch into view itself.
            onFocusChange: (focused) {
              if (focused) _reveal(radioContext);
            },
            builder: (context, state, _) => _part(
              state.states,
              (context, spec) => Box(
                styleSpec: spec.swatch,
                child: Box(
                  styleSpec: spec.swatchChip,
                  child: _fill(
                    context,
                    spec,
                    spec.swatchChip.spec,
                    _shown(swatch),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    Widget group(Widget row) => NakedRadioGroup<int>(
      groupValue: selected < 0 ? null : selected,
      onChanged: _interactive
          ? (index) {
              if (index == null) return;
              final swatch = swatches[index];
              _request(_withColor(_inputColor(), swatch));
            }
          : null,
      enabled: _interactive,
      semanticLabel: widget.labels.swatches,
      child: row,
    );
    if (leading == null) {
      return group(FlexBox(styleSpec: rootSpec.swatches, children: radios));
    }

    // The leading part shares the row and its spacing but stays outside the
    // swatch group, whose arrow keys and name cover the swatches alone.
    return FlexBox(
      styleSpec: rootSpec.swatches,
      children: [
        leading(context, hsv),
        if (radios.isNotEmpty)
          group(
            Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: rootSpec.swatches.spec.flex?.spec.textDirection,
              spacing: rootSpec.swatches.spec.flex?.spec.spacing ?? 0,
              children: radios,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hsv = _hsv;
    final labels = widget.labels;
    final opaque = hsv.withAlpha(1).toColor();

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: RemixStyleSpecBuilder<ColorPickerSpec>(
        style: widget.style,
        styleSpec: widget.styleSpec,
        controller: _states,
        trackFocusVisibility: true,
        builder: (context, resolved) {
          final spec = _withLayoutDefaults(resolved);

          return FlexBox(
            styleSpec: spec.container,
            children: [
              if (widget.header case final header?) header(context, hsv),
              _buildArea(hsv),
              _buildBar(
                valueOf: (color) => color.hue,
                max: 360,
                label: labels.hue,
                formatter: labels.hueValue,
                onChanged: (hue) => _request(_base.withHue(hue)),
                colors: _hueStops,
                thumbColor: HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
              ),
              if (widget.showAlpha)
                _buildBar(
                  valueOf: (color) => color.alpha,
                  max: 1,
                  label: labels.alpha,
                  formatter: labels.alphaValue,
                  onChanged: (alpha) => _request(_base.withAlpha(alpha)),
                  colors: [opaque.withValues(alpha: 0), opaque],
                  thumbColor: hsv.toColor(),
                  checkered: true,
                ),
              if (widget.showInput) _buildInput(),
              if (widget.details case final details?) details(context, hsv),
              if (widget.swatches.isNotEmpty || widget.swatchesLeading != null)
                _buildSwatches(context, spec, hsv),
            ],
          );
        },
      ),
    );
  }
}

/// The smallest pointer target a bar offers, whatever its painted thickness.
const double _minHitExtent = 24;

// Trim once. Two optional runs of whitespace around an empty draft can
// otherwise backtrack quadratically on an invalid paste.
final _hexDraft = RegExp(r'^#?[0-9a-fA-F]{0,8}$');
bool _isHexDraft(String text) =>
    !text.contains('\n') &&
    !text.contains('\r') &&
    _hexDraft.hasMatch(text.trim());

/// Centers [child] on the point [alignment] names, so a thumb overhangs the
/// edges at the extremes instead of stopping short of them.
Widget _centeredOn(Alignment alignment, Widget child) {
  return Align(
    alignment: alignment,
    child: SizedBox.shrink(
      child: OverflowBox(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: child,
      ),
    ),
  );
}

/// Fills the layout a picker needs wherever its style leaves it unset: a
/// column of controls, the area, track, thumb and swatch sizes. A bare
/// resolved spec therefore lays out like the default style, and an inherited
/// or local size always wins.
ColorPickerSpec _withLayoutDefaults(ColorPickerSpec spec) {
  StyleSpec<BoxSpec> sized(
    StyleSpec<BoxSpec> box, {
    double? width,
    required double height,
    AlignmentGeometry? alignment,
  }) {
    final c = box.spec.constraints ?? const BoxConstraints();
    (double, double) extent(double min, double max, double fallback) {
      final upper = max.isFinite ? max : math.max(fallback, min);

      return (min > 0 ? min : math.min(fallback, upper), upper);
    }

    final (minHeight, maxHeight) = extent(c.minHeight, c.maxHeight, height);
    final (minWidth, maxWidth) = width == null
        ? (c.minWidth, c.maxWidth)
        : extent(c.minWidth, c.maxWidth, width);

    return box.copyWith(
      spec: box.spec.copyWith(
        alignment: box.spec.alignment ?? alignment,
        constraints: BoxConstraints(
          minWidth: minWidth,
          maxWidth: maxWidth,
          minHeight: minHeight,
          maxHeight: maxHeight,
        ),
      ),
    );
  }

  StyleSpec<FlexBoxSpec> flex(
    StyleSpec<FlexBoxSpec> box,
    Axis direction, {
    CrossAxisAlignment? crossAxisAlignment,
  }) {
    final layout = box.spec.flex ?? const StyleSpec(spec: FlexSpec());
    final f = layout.spec;

    return box.copyWith(
      spec: box.spec.copyWith(
        flex: layout.copyWith(
          spec: f.copyWith(
            direction: f.direction ?? direction,
            mainAxisSize: f.mainAxisSize ?? MainAxisSize.min,
            crossAxisAlignment: f.crossAxisAlignment ?? crossAxisAlignment,
          ),
        ),
      ),
    );
  }

  return spec.copyWith(
    container: flex(
      spec.container,
      Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
    ),
    area: sized(spec.area, height: 160),
    track: sized(spec.track, height: 12),
    thumb: sized(spec.thumb, width: 20, height: 20),
    swatches: flex(spec.swatches, Axis.horizontal),
    swatch: sized(
      spec.swatch,
      width: 28,
      height: 28,
      alignment: Alignment.center,
    ),
    swatchChip: sized(spec.swatchChip, width: 24, height: 24),
  );
}

Size _boxSize(BoxSpec box, double fallback) {
  double side(double? max, double? min) {
    if (max != null && max.isFinite && max > 0) return max;
    if (min != null && min.isFinite && min > 0) return min;

    return fallback;
  }

  final constraints = box.constraints;

  return Size(
    side(constraints?.maxWidth, constraints?.minWidth),
    side(constraints?.maxHeight, constraints?.minHeight),
  );
}

/// Resolves the picker's style under one control's widget states.
///
/// The picker's own builder owns the root modifiers; this only reads a spec.
class _ColorPickerPart extends StatelessWidget {
  const _ColorPickerPart({
    required this.states,
    required this.style,
    required this.styleSpec,
    required this.builder,
  });

  final Set<WidgetState> states;
  final ColorPickerStyler style;
  final ColorPickerSpec? styleSpec;
  final Widget Function(BuildContext context, ColorPickerSpec spec) builder;

  @override
  Widget build(BuildContext context) {
    return WidgetStateProvider(
      states: states,
      child: Builder(
        builder: (context) {
          final spec = styleSpec;
          if (spec != null) return builder(context, _withLayoutDefaults(spec));
          final inherited = Style.maybeOf<ColorPickerSpec>(context);
          final resolved = remixReducedMotionSpec(
            context,
            (inherited == null ? style : inherited.merge(style)).build(context),
          );

          // Filled before the animation, so a size variant animates from the
          // default size rather than from zero.
          return StyleAnimationBuilder<ColorPickerSpec>(
            spec: resolved.copyWith(
              spec: _withLayoutDefaults(resolved.spec),
              animation: remixChildAnimation<ColorPickerSpec>(
                resolved.animation,
              ),
            ),
            builder: (context, spec) => builder(context, spec.spec),
          );
        },
      ),
    );
  }
}
