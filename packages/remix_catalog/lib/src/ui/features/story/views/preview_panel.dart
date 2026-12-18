import 'package:flutter/widgets.dart';

import '../../../../domain/models/preview_settings.dart';
import '../../../core/shell_controls.dart';

/// The Preview section of the properties panel: text scale, viewport
/// width, theme and direction.
class PreviewSection extends StatelessWidget {
  const PreviewSection({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  /// The current settings, from the URL.
  final PreviewSettings settings;

  /// Called with the new settings when a control changes.
  final ValueChanged<PreviewSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    return ShellSection(
      label: 'Preview',
      children: [
        ShellField(
          title: 'Text scale',
          child: ShellDial(
            value: settings.textScale,
            min: PreviewSettings.minTextScale,
            max: PreviewSettings.maxTextScale,
            step: 0.1,
            semanticLabel: 'Text scale',
            format: (v) => '${v.toStringAsFixed(1)}×',
            onChanged: (v) => onChanged(
              settings.copyWith(textScale: double.parse(v.toStringAsFixed(1))),
            ),
          ),
        ),
        ShellField(
          title: 'Viewport width',
          child: ShellDial(
            value: settings.viewportWidth,
            min: PreviewSettings.minViewportWidth,
            max: PreviewSettings.maxViewportWidth,
            step: 10,
            semanticLabel: 'Viewport width',
            format: (v) => '${v.round()}px',
            onChanged: (v) =>
                onChanged(settings.copyWith(viewportWidth: v.roundToDouble())),
          ),
        ),
        ShellField(
          title: 'Theme',
          child: ShellChoice<Brightness>(
            values: const [.light, .dark],
            selected: settings.brightness,
            labelOf: (b) => b == .light ? 'Light' : 'Dark',
            semanticLabel: 'Theme',
            onSelected: (b) => onChanged(settings.copyWith(brightness: b)),
          ),
        ),
        ShellField(
          title: 'Direction',
          child: ShellChoice<TextDirection>(
            values: const [.ltr, .rtl],
            selected: settings.direction,
            labelOf: (d) => d.name.toUpperCase(),
            semanticLabel: 'Direction',
            onSelected: (d) => onChanged(settings.copyWith(direction: d)),
          ),
        ),
      ],
    );
  }
}
