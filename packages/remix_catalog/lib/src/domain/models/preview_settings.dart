import 'package:flutter/widgets.dart';

/// How the canvas shows every story: text scale, theme, direction.
///
/// Shared by all stories and kept in the URL next to the knobs, under the
/// names in [reservedKeys]: `/button?variant=outline&theme=light&dir=rtl`.
@immutable
class PreviewSettings {
  const PreviewSettings({
    this.textScale = 1,
    this.brightness = .dark,
    this.direction = .ltr,
  });

  /// Reads the settings from a URL query. Missing or bad values read as the
  /// default.
  factory PreviewSettings.fromQuery(Map<String, String> query) {
    const defaults = PreviewSettings();
    final scale = double.tryParse(query['scale'] ?? '');

    return PreviewSettings(
      textScale: scale == null
          ? defaults.textScale
          : scale.clamp(minTextScale, maxTextScale).toDouble(),
      brightness: switch (query['theme']) {
        'light' => .light,
        'dark' => .dark,
        _ => defaults.brightness,
      },
      direction: switch (query['dir']) {
        'rtl' => .rtl,
        'ltr' => .ltr,
        _ => defaults.direction,
      },
    );
  }

  /// Query names the settings use; knobs can't use them.
  static const reservedKeys = {'scale', 'theme', 'dir'};

  static const minTextScale = 0.8;
  static const maxTextScale = 2.0;

  final double textScale;
  final Brightness brightness;
  final TextDirection direction;

  /// The settings as a URL query; defaults are left out.
  Map<String, String> toQuery() {
    const defaults = PreviewSettings();

    return {
      if (textScale != defaults.textScale) 'scale': _number(textScale),
      if (brightness != defaults.brightness) 'theme': brightness.name,
      if (direction != defaults.direction) 'dir': direction.name,
    };
  }

  PreviewSettings copyWith({
    double? textScale,
    Brightness? brightness,
    TextDirection? direction,
  }) => PreviewSettings(
    textScale: textScale ?? this.textScale,
    brightness: brightness ?? this.brightness,
    direction: direction ?? this.direction,
  );

  @override
  bool operator ==(Object other) =>
      other is PreviewSettings &&
      other.textScale == textScale &&
      other.brightness == brightness &&
      other.direction == direction;

  @override
  int get hashCode => Object.hash(textScale, brightness, direction);
}

String _number(double value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value';
