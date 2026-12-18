import 'package:flutter/widgets.dart';

/// The tabs of the trailing panel.
enum CatalogPanel {
  /// Knobs and preview settings.
  preview,

  /// The resolved style of the component on the canvas.
  inspector,

  /// The component's durations and other motion values.
  motion,
}

/// How the catalog shows every story: text scale, viewport width, theme,
/// direction, and the open tab of the trailing panel.
///
/// Shared by all stories and kept in the URL next to the knobs, under the
/// names in [reservedKeys]: `/button?variant=outline&theme=light&dir=rtl`.
@immutable
class PreviewSettings {
  const PreviewSettings({
    this.textScale = 1,
    this.viewportWidth = defaultViewportWidth,
    this.brightness = .dark,
    this.direction = .ltr,
    this.panel = .preview,
  });

  /// Reads the settings from a URL query. Missing or bad values read as the
  /// default.
  factory PreviewSettings.fromQuery(Map<String, String> query) {
    const defaults = PreviewSettings();
    final scale = double.tryParse(query['scale'] ?? '');
    final width = double.tryParse(query['viewport'] ?? '');

    return PreviewSettings(
      textScale: scale == null
          ? defaults.textScale
          : scale.clamp(minTextScale, maxTextScale).toDouble(),
      viewportWidth: width == null
          ? defaults.viewportWidth
          : width.clamp(minViewportWidth, maxViewportWidth).toDouble(),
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
      panel: CatalogPanel.values.asNameMap()[query['panel']] ?? defaults.panel,
    );
  }

  /// Query names the settings use; knobs can't use them.
  static const reservedKeys = {'scale', 'viewport', 'theme', 'dir', 'panel'};

  static const minTextScale = 0.8;
  static const maxTextScale = 2.0;

  static const minViewportWidth = 320.0;
  static const maxViewportWidth = 1920.0;
  static const defaultViewportWidth = 1280.0;

  final double textScale;

  /// The screen width the story sees in its [MediaQuery]. The story is
  /// laid out no wider than this, or than the canvas when that is narrower.
  final double viewportWidth;

  final Brightness brightness;
  final TextDirection direction;

  /// The open tab of the trailing panel.
  final CatalogPanel panel;

  /// The settings as a URL query; defaults are left out.
  Map<String, String> toQuery() {
    const defaults = PreviewSettings();

    return {
      if (textScale != defaults.textScale) 'scale': _number(textScale),
      if (viewportWidth != defaults.viewportWidth)
        'viewport': _number(viewportWidth),
      if (brightness != defaults.brightness) 'theme': brightness.name,
      if (direction != defaults.direction) 'dir': direction.name,
      if (panel != defaults.panel) 'panel': panel.name,
    };
  }

  PreviewSettings copyWith({
    double? textScale,
    double? viewportWidth,
    Brightness? brightness,
    TextDirection? direction,
    CatalogPanel? panel,
  }) => PreviewSettings(
    textScale: textScale ?? this.textScale,
    viewportWidth: viewportWidth ?? this.viewportWidth,
    brightness: brightness ?? this.brightness,
    direction: direction ?? this.direction,
    panel: panel ?? this.panel,
  );

  @override
  bool operator ==(Object other) =>
      other is PreviewSettings &&
      other.textScale == textScale &&
      other.viewportWidth == viewportWidth &&
      other.brightness == brightness &&
      other.direction == direction &&
      other.panel == panel;

  @override
  int get hashCode =>
      Object.hash(textScale, viewportWidth, brightness, direction, panel);
}

String _number(double value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value';
