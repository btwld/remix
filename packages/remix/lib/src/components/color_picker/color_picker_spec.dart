part of 'color_picker.dart';

/// The resolved look of a [RemixColorPicker].
///
/// The picker paints the gradients, the transparency checker and every fill
/// that shows a color from its value. The spec supplies the boxes around
/// them: sizes, radii, borders, shadows and spacing.
///
/// Each control resolves the style under its own widget states. A focused,
/// hovered or pressed variant therefore reaches only the parts of the control
/// the user is on: the area, one of the bars, the input, or one swatch.
@MixableSpec(
  target: RemixColorPicker.new,
  extraStylerMixins: [RemixBoxStylerMixin],
)
class ColorPickerSpec with _$ColorPickerSpec {
  /// The column that holds the controls.
  @override
  @MixableField(forwardStyler: true)
  final StyleSpec<FlexBoxSpec> container;

  /// The saturation and brightness area. Its height comes from here.
  @override
  final StyleSpec<BoxSpec> area;

  /// The hue and opacity bars. Its height is the painted bar's thickness.
  @override
  final StyleSpec<BoxSpec> track;

  /// The thumb on the area and on both bars. The picker paints its fill.
  @override
  final StyleSpec<BoxSpec> thumb;

  /// The box around the hex input.
  @override
  final StyleSpec<BoxSpec> input;

  /// The hex input's text.
  @override
  final StyleSpec<TextSpec> inputText;

  /// The row of swatches.
  @override
  final StyleSpec<FlexBoxSpec> swatches;

  /// One swatch's hit target.
  @override
  final StyleSpec<BoxSpec> swatch;

  /// The colored chip inside a swatch. The picker paints its fill.
  @override
  final StyleSpec<BoxSpec> swatchChip;

  /// The darker square of the transparency checker.
  @override
  final Color? checkerColor;

  /// The lighter square of the transparency checker.
  @override
  final Color? checkerBackground;

  /// The edge of one checker square, in logical pixels.
  @override
  final double? checkerSize;

  /// Creates a color picker spec.
  const ColorPickerSpec({
    StyleSpec<FlexBoxSpec>? container,
    StyleSpec<BoxSpec>? area,
    StyleSpec<BoxSpec>? track,
    StyleSpec<BoxSpec>? thumb,
    StyleSpec<BoxSpec>? input,
    StyleSpec<TextSpec>? inputText,
    StyleSpec<FlexBoxSpec>? swatches,
    StyleSpec<BoxSpec>? swatch,
    StyleSpec<BoxSpec>? swatchChip,
    this.checkerColor,
    this.checkerBackground,
    this.checkerSize,
  }) : container = container ?? const StyleSpec(spec: FlexBoxSpec()),
       area = area ?? const StyleSpec(spec: BoxSpec()),
       track = track ?? const StyleSpec(spec: BoxSpec()),
       thumb = thumb ?? const StyleSpec(spec: BoxSpec()),
       input = input ?? const StyleSpec(spec: BoxSpec()),
       inputText = inputText ?? const StyleSpec(spec: TextSpec()),
       swatches = swatches ?? const StyleSpec(spec: FlexBoxSpec()),
       swatch = swatch ?? const StyleSpec(spec: BoxSpec()),
       swatchChip = swatchChip ?? const StyleSpec(spec: BoxSpec());
}

/// Alias of [ColorPickerSpec] under the Remix prefix.
typedef RemixColorPickerSpec = ColorPickerSpec;
