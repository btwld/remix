// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'color_picker.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal color picker recipe: a 304px panel on the raised surface with
/// a 1px `gray7` edge and a 26px radius.
///
/// The saturation and brightness area is 164px tall with a 16px radius. The
/// hue and opacity bars are 14px pills. Every thumb is a 22px circle of the
/// color it reports inside a 3px white ring with a soft shadow, and grows to
/// 1.2 times its size while held. The hex input is 40px tall on `gray3` with
/// a `gray7` edge and a 14px radius, 12px tabular text in `gray12`; its edge
/// turns `gray12` under the pointer or focus and `error8` when the text is
/// not a color. Swatches are 26px chips in 30px targets, 6px apart in a 32px
/// row; the
/// current one shrinks inside a 2px `gray12` ring. Transparent colors show a
/// 5px checker.
///
/// The panel floats on a soft shadow. Keyboard focus draws Fortal's 2px
/// `focus8` ring 2px clear of the thumb's circle or of the swatch; the input
/// shows focus with its `gray12` edge, as Fortal's text fields do.
///
/// [highContrast], or the theme's switch, moves the panel, area, bar, input
/// and chip edges to `gray10` and adds a dark ring outside each thumb's white
/// one, so a thumb stays visible on any color. The focus ring then sits 2px
/// clear of the dark ring.
///
/// The panel pads 6px and each control sits 8px further in, 14px from the
/// edge. The `header`, `details` and `swatchesLeading` builders take
/// [FortalColorPickerHeader], [FortalColorPickerContrast] and
/// [FortalColorPickerAddSwatch]; [FortalColorPickerPopover] opens the whole
/// panel from a swatch trigger.
class FortalColorPicker extends StatelessWidget {
  const FortalColorPicker({
    super.key,
    this.highContrast = false,
    this.style = const ColorPickerStyler.create(),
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
  });

  final bool highContrast;

  final ColorPickerStyler style;

  final HSVColor? value;

  final HSVColor initialValue;

  final ValueChanged<HSVColor>? onChanged;

  final bool enabled;

  final bool showAlpha;

  final bool showInput;

  final List<Color> swatches;

  final RemixColorPickerPartBuilder? header;

  final RemixColorPickerPartBuilder? details;

  final RemixColorPickerPartBuilder? swatchesLeading;

  final RemixColorPickerLabels labels;

  final String? semanticLabel;

  @override
  Widget build(BuildContext _) {
    return RemixColorPicker(
      style: fortalColorPickerStyle(highContrast: highContrast, style: style),
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      enabled: enabled,
      showAlpha: showAlpha,
      showInput: showInput,
      swatches: swatches,
      header: header,
      details: details,
      swatchesLeading: swatchesLeading,
      labels: labels,
      semanticLabel: semanticLabel,
    );
  }
}
