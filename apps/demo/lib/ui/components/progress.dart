import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

part 'progress.g.dart';

/// The heights a progress bar comes in, its 1px border included. Pixel values
/// are at 100% theme scaling.
enum FortalProgressSize {
  /// A 5px bar.
  size1,

  /// A 7px bar. The default.
  size2,

  /// A 9px bar.
  size3,
}

/// The fills a progress bar comes in.
enum FortalProgressVariant {
  /// The accent's solid fill. The default.
  surface,

  /// A lighter accent fill.
  soft,
}

/// The Fortal Progress recipe: a pill track in a 1px border, with a fill that
/// slides in from the start at full width, so its rounded end keeps its shape
/// at every value.
///
/// [highContrast], or the theme's high contrast, darkens the fill to accent
/// step 12 and the border to gray 10, so both hold 3:1.
///
/// A [FortalProgress] at a value of 1 fills in the success color instead.
@MixWidget(target: _CompletionAwareProgress.new)
ProgressStyler fortalProgressStyle({
  FortalProgressVariant variant = .surface,
  FortalProgressSize size = .size2,
  bool highContrast = false,
  ProgressStyler style = const ProgressStyler.create(),
}) => _bar(size, highContrast)
    .indicatorColor(
      _whenComplete(
        FortalTokens.success,
        otherwise: fortalContrastLift(
          switch (variant) {
            .surface => FortalTokens.accent9,
            .soft => FortalTokens.accent8,
          },
          FortalTokens.accent12,
          force: highContrast,
        ),
      )(),
    )
    .merge(style);

/// Picks [complete] inside a full [FortalProgress]. Before completion the
/// fill must stand out from the unfilled track as well as the page.
ContextToken<Color> _whenComplete(
  MixToken<Color> complete, {
  required MixToken<Color> otherwise,
}) => ContextToken<Color>((context) {
  if (_ProgressCompletion.of(context)) return complete.resolve(context);
  final fill = otherwise.resolve(context);
  final track = FortalTokens.gray3.resolve(context);
  return computeContrastRatio(fill, track) >= 3
      ? fill
      : FortalTokens.accent10.resolve(context);
});

/// Draws [RemixProgress] and tells the recipe when the bar is full: the
/// recipe is built without the value, so it reads completion from here.
class _CompletionAwareProgress extends StatelessWidget {
  const _CompletionAwareProgress({
    super.key,
    required this.style,
    required this.value,
    this.semanticsLabel,
    this.semanticsValue,
  });

  final ProgressStyler style;
  final double value;
  final String? semanticsLabel;
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) => _ProgressCompletion(
    complete: value >= 1,
    child: RemixProgress(
      style: style,
      value: value,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
    ),
  );
}

class _ProgressCompletion extends InheritedWidget {
  const _ProgressCompletion({required this.complete, required super.child});

  final bool complete;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_ProgressCompletion>()
          ?.complete ??
      false;

  @override
  bool updateShouldNotify(_ProgressCompletion old) => complete != old.complete;
}

ProgressStyler _bar(FortalProgressSize size, bool highContrast) {
  final (:height, :radius) = switch (size) {
    .size1 => (height: 5.0, radius: FortalTokens.progressRadius1()),
    .size2 => (height: 7.0, radius: FortalTokens.progressRadius2()),
    .size3 => (height: 9.0, radius: FortalTokens.progressRadius3()),
  };
  // A literal: arithmetic on a token reference would not see its value.
  const border = 1.0;
  final inner = height - 2 * border;
  // A pill at the default theme radius; square when the theme asks for none.
  final pill = BorderRadiusMix.all(radius);

  return ProgressStyler(
    container: .width(.infinity)
        .height(height)
        .borderRadius(pill)
        .border(
          .all(
            .color(
              fortalContrastLift(
                FortalTokens.controlBorder,
                FortalTokens.gray10,
                force: highContrast,
              )(),
            ).width(border),
          ),
        )
        .clipBehavior(.antiAlias),
    track: .width(.infinity).height(inner).color(FortalTokens.gray3()),
    indicator: .height(inner).borderRadius(pill),
    indicatorFill: .slide,
  );
}
