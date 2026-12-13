import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _maxSwatches = 8;

@widgetbook.UseCase(name: 'Color Picker Component', type: RemixColorPicker)
Widget buildColorPickerUseCase(BuildContext context) => Center(
  child: _ColorPickerStory(
    popover: context.knobs.boolean(label: 'Open from a trigger'),
    showAlpha: context.knobs.boolean(label: 'showAlpha', initialValue: true),
    showInput: context.knobs.boolean(label: 'showInput', initialValue: true),
    enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
    highContrast: context.knobs.boolean(label: 'highContrast'),
  ),
);

class _ColorPickerStory extends StatefulWidget {
  const _ColorPickerStory({
    required this.popover,
    required this.showAlpha,
    required this.showInput,
    required this.enabled,
    required this.highContrast,
  });

  final bool popover;
  final bool showAlpha;
  final bool showInput;
  final bool enabled;
  final bool highContrast;

  @override
  State<_ColorPickerStory> createState() => _ColorPickerStoryState();
}

class _ColorPickerStoryState extends State<_ColorPickerStory> {
  var _value = const HSVColor.fromAHSV(1, 223, 0.82, 1);
  var _swatches = const [
    Color(0xFF2F6BFF),
    Color(0xFF12A594),
    Color(0xFFF76B15),
    Color(0xFFE5484D),
  ];

  void _change(HSVColor value) => setState(() => _value = value);

  void _saveSwatch() {
    final color = _value.toColor();
    if (_swatches.contains(color)) return;
    setState(() {
      _swatches = [color, ..._swatches].take(_maxSwatches).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.popover) {
      return FortalColorPickerPopover(
        label: 'Accent',
        value: _value,
        onChanged: widget.enabled ? _change : null,
        swatches: _swatches,
        onAddSwatch: widget.enabled ? _saveSwatch : null,
        showAlpha: widget.showAlpha,
        showInput: widget.showInput,
        highContrast: widget.highContrast,
      );
    }
    final color = _value.toColor();

    return SizedBox(
      width: 304,
      child: FortalColorPicker(
        value: _value,
        onChanged: _change,
        enabled: widget.enabled,
        showAlpha: widget.showAlpha,
        showInput: widget.showInput,
        swatches: _swatches,
        highContrast: widget.highContrast,
        semanticLabel: 'Accent',
        header: (context, value) => FortalColorPickerHeader(
          color: color,
          label: 'Accent',
          highContrast: widget.highContrast,
        ),
        details: (context, value) => FortalColorPickerContrast(
          color: color,
          highContrast: widget.highContrast,
        ),
        swatchesLeading: (context, value) => FortalColorPickerAddSwatch(
          onPressed: widget.enabled ? _saveSwatch : null,
          highContrast: widget.highContrast,
        ),
      ),
    );
  }
}
