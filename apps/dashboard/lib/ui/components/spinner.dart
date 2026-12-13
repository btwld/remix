import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

part 'spinner.g.dart';

/// The sizes a spinner comes in. Pixel values are at 100% theme scaling.
enum UiSpinnerSize {
  /// 12px.
  size1,

  /// 16px. The default.
  size2,

  /// 20px.
  size3,
}

/// The Fortal Spinner recipe: three quarters of a thin ring in the
/// foreground color, one turn every 700ms, the same ring a loading button
/// draws.
@MixWidget(target: RemixSpinner.new)
SpinnerStyler uiSpinnerStyle({
  UiSpinnerSize size = .size2,
  SpinnerStyler style = const SpinnerStyler.create(),
}) {
  return SpinnerStyler()
      .strokeWidth(_stroke)
      .sweepAngle(3 * math.pi / 2)
      .indicatorColor(UiTokens.gray12())
      .duration(const Duration(milliseconds: 700))
      .merge(_scale(size))
      .merge(style);
}

/// The ring's stroke: 1.5px wide on screen.
const _stroke = 0.75;

SpinnerStyler _scale(UiSpinnerSize size) {
  return switch (size) {
    .size1 => SpinnerStyler(size: UiTokens.space3()),
    .size2 => SpinnerStyler(size: UiTokens.space4()),
    .size3 => SpinnerStyler(size: UiTokens.spinnerSize3()),
  };
}
