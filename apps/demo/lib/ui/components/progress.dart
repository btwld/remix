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

bool _themeHighContrast(BuildContext context) =>
    FortalTheme.maybeOf(context)?.highContrast ?? false;

/// Picks [contrast] when the recipe flag or the theme asks for high contrast.
ContextToken<Color> _lift(
  bool highContrast,
  MixToken<Color> rest,
  MixToken<Color> contrast,
) => ContextToken<Color>(
  (context) => highContrast || _themeHighContrast(context)
      ? contrast.resolve(context)
      : rest.resolve(context),
);

/// The Fortal Progress recipe: a pill track in a 1px border, with a fill that
/// slides in from the start at full width, so its rounded end keeps its shape
/// at every value.
///
/// [highContrast], or the theme's high contrast, darkens the fill to accent
/// step 12 and the border to gray 10, so both hold 3:1.
@MixWidget(target: RemixProgress.new)
ProgressStyler fortalProgressStyle({
  FortalProgressVariant variant = .surface,
  FortalProgressSize size = .size2,
  bool highContrast = false,
  ProgressStyler style = const ProgressStyler.create(),
}) => _bar(size, highContrast)
    .indicatorColor(
      _lift(highContrast, switch (variant) {
        .surface => FortalTokens.accent9,
        .soft => FortalTokens.accent8,
      }, FortalTokens.accent12)(),
    )
    .merge(style);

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
              _lift(highContrast, FortalTokens.gray7, FortalTokens.gray10)(),
            ).width(border),
          ),
        )
        .clipBehavior(.antiAlias),
    track: .width(.infinity).height(inner).color(FortalTokens.gray3()),
    indicator: .height(inner).borderRadius(pill),
    indicatorFill: .slide,
  );
}
