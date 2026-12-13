// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal Progress recipe: a pill track in a 1px border, with a fill that
/// slides in from the start at full width, so its rounded end keeps its shape
/// at every value.
///
/// [highContrast], or the theme's high contrast, darkens the fill to accent
/// step 12 and the border to gray 10, so both hold 3:1.
///
/// A [UiProgress] at a value of 1 fills in the success color instead.
class UiProgress extends StatelessWidget {
  const UiProgress({
    super.key,
    this.variant = .surface,
    this.size = .size2,
    this.highContrast = false,
    this.style = const ProgressStyler.create(),
    required this.value,
    this.semanticsLabel,
    this.semanticsValue,
  });

  /// The accent's solid fill. The default.
  const UiProgress.surface({
    super.key,
    this.size = .size2,
    this.highContrast = false,
    this.style = const ProgressStyler.create(),
    required this.value,
    this.semanticsLabel,
    this.semanticsValue,
  }) : variant = UiProgressVariant.surface;

  /// A lighter accent fill.
  const UiProgress.soft({
    super.key,
    this.size = .size2,
    this.highContrast = false,
    this.style = const ProgressStyler.create(),
    required this.value,
    this.semanticsLabel,
    this.semanticsValue,
  }) : variant = UiProgressVariant.soft;

  final UiProgressVariant variant;

  final UiProgressSize size;

  final bool highContrast;

  final ProgressStyler style;

  final double value;

  final String? semanticsLabel;

  final String? semanticsValue;

  @override
  Widget build(BuildContext _) {
    return _CompletionAwareProgress(
      style: uiProgressStyle(
        variant: variant,
        size: size,
        highContrast: highContrast,
        style: style,
      ),
      value: value,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
    );
  }
}
