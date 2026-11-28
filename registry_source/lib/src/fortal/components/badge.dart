import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/computed.dart' show mixOklabPremultiplied;
import '../theme/theme.dart';

part 'badge.g.dart';

/// The sizes a badge comes in. Pixel values are at 100% theme scaling.
enum FortalBadgeSize {
  /// 11px text in a 20px badge with 8px sides and a 5px corner.
  size1,

  /// 12px text in a 24px badge with 10px sides and a 6px corner. The default.
  size2,

  /// 13px text in a 28px badge with 12px sides and a 7px corner.
  size3,
}

/// The visual weights a badge comes in, from most to least emphasis.
enum FortalBadgeVariant {
  /// The tone's solid fill under a page-colored label; ink for neutral.
  solid,

  /// A faint tint of the tone under the tone's text. The default.
  soft,

  /// The soft tint inside a 1px tone hairline.
  surface,

  /// No fill inside a 1px tone hairline.
  outline,
}

/// The color a badge takes. Every tone but [accent] ignores the theme accent.
enum FortalBadgeTone {
  /// Gray, the secondary text color. The default.
  neutral,

  /// The theme accent.
  accent,

  /// Green, for a completed or healthy state.
  success,

  /// Blue, for a neutral notice.
  info,

  /// Amber, for something that needs attention.
  warning,

  /// Red, for a failure or a destructive state.
  danger,

  /// Categorical teal.
  teal,

  /// Categorical sky blue.
  sky,

  /// Categorical orchid.
  orchid,

  /// Categorical violet.
  violet,

  /// Categorical rose.
  rose,

  /// Categorical amber.
  amber,
}

/// The Fortal Badge recipe.
///
/// It reads top to bottom: the size, then the variant's colors in the
/// [tone]. Colors and the hairline ease over 200ms when the tone or variant
/// changes. [pill] rounds the ends fully.
///
/// [highContrast], or the theme's high contrast, moves the label most of the
/// way to the foreground and draws the hairline in the full tone.
@MixWidget(target: RemixBadge.new)
BadgeStyler fortalBadgeStyle({
  FortalBadgeVariant variant = .soft,
  FortalBadgeSize size = .size2,
  FortalBadgeTone tone = .neutral,
  bool pill = false,
  bool highContrast = false,
  BadgeStyler style = const BadgeStyler.create(),
}) {
  final colors = _colors[tone]!;
  final ink = highContrast ? colors.strongInk() : colors.ink();

  return _scale(size, pill: pill)
      .merge(switch (variant) {
        .solid => _solid(tone, colors, highContrast),
        .soft => BadgeStyler().color(colors.tint()).labelColor(ink),
        .surface =>
          BadgeStyler()
              .color(colors.tint())
              .border(_hairline(colors, highContrast))
              .labelColor(ink),
        .outline =>
          BadgeStyler()
              .color(const Color(0x00000000))
              .border(_hairline(colors, highContrast))
              .labelColor(ink),
      })
      .animate(
        const CurveAnimationConfig(
          duration: FortalMotion.standard,
          curve: FortalMotion.easeStandard,
        ),
      )
      .merge(style);
}

/// The height, sides, corner and text of each step. The 1px border is always
/// drawn, transparent unless the variant strokes it, so every variant keeps
/// the same box.
BadgeStyler _scale(FortalBadgeSize size, {required bool pill}) {
  final (:height, :sides, :corner, :text, :fontSize) = switch (size) {
    .size1 => (
      height: 20.0,
      sides: 8.0,
      corner: 5.0,
      text: FortalTokens.text1,
      fontSize: 11.0,
    ),
    .size2 => (
      height: 24.0,
      sides: 10.0,
      corner: 6.0,
      text: FortalTokens.text1,
      fontSize: 12.0,
    ),
    .size3 => (
      height: 28.0,
      sides: 12.0,
      corner: 7.0,
      text: FortalTokens.text2,
      fontSize: 13.0,
    ),
  };

  return BadgeStyler(
        // The label's line box is its font size, so the vertical padding
        // centres it in the step's height inside the 1px border.
        container: BoxStyler()
            .constraints(.minHeight(_metric(height)()))
            .padding(
              .symmetric(
                horizontal: _metric(sides)(),
                vertical: _metric((height - 2 - fontSize) / 2)(),
              ),
            ),
        label: TextStyler()
            .style(text.mix())
            .fontSize(_metric(fontSize)())
            .letterSpacing(_metric(fontSize * -0.005)())
            .height(1)
            .fontFeatures(const [FontFeature.tabularFigures()])
            .fontWeight(FortalTokens.fontWeightMedium())
            .maxLines(1),
      )
      .border(
        .all(
          BorderSideMix(
            color: const Color(0x00000000),
            width: FortalTokens.borderWidth1(),
          ),
        ),
      )
      .borderRadius(
        .all(pill ? FortalTokens.radiusCircle() : _corner(corner)()),
      );
}

BadgeStyler _solid(
  FortalBadgeTone tone,
  _ToneColors colors,
  bool highContrast,
) => switch (tone) {
  .neutral =>
    BadgeStyler()
        .color(FortalTokens.gray12())
        .labelColor(FortalTokens.colorBackground()),
  .accent =>
    BadgeStyler()
        .color(
          highContrast ? FortalTokens.accent12() : FortalTokens.accentSolid(),
        )
        .labelColor(
          highContrast ? FortalTokens.accent1() : FortalTokens.accentContrast(),
        ),
  _ =>
    BadgeStyler()
        .color(colors.tone())
        .labelColor(FortalTokens.colorBackground()),
};

BoxBorderMix _hairline(_ToneColors colors, bool highContrast) => .all(
  BorderSideMix(
    color: highContrast ? colors.tone() : colors.hairline(),
    width: FortalTokens.borderWidth1(),
  ),
);

/// Every color a tone resolves to, mixed in OKLab against the theme's
/// surface, foreground and border.
typedef _ToneColors = ({
  ContextToken<Color> tone,
  ContextToken<Color> tint,
  ContextToken<Color> ink,
  ContextToken<Color> strongInk,
  ContextToken<Color> hairline,
});

final Map<FortalBadgeTone, _ToneColors> _colors = {
  for (final tone in FortalBadgeTone.values) tone: _toneColors(tone),
};

_ToneColors _toneColors(FortalBadgeTone tone) {
  final source = _toneColor(tone);
  Color mix(BuildContext context, MixToken<Color> base, double amount) =>
      mixOklabPremultiplied(
        base.resolve(context),
        source.resolve(context),
        amount,
      );
  bool dark(BuildContext context) => FortalTheme.of(context).isDark;
  bool strong(BuildContext context) => FortalTheme.of(context).highContrast;

  // Warm tones read lighter at the same ink, so they take more foreground in
  // light mode.
  final lightInk = tone == .warning || tone == .amber ? 0.76 : 0.84;
  Color strongInk(BuildContext context) =>
      mix(context, FortalTokens.gray12, 0.45);

  return (
    tone: ContextToken<Color>(source.resolve),
    tint: ContextToken<Color>(
      (context) =>
          mix(context, FortalTokens.colorSurface, dark(context) ? 0.12 : 0.10),
    ),
    ink: ContextToken<Color>(
      (context) => strong(context)
          ? strongInk(context)
          : mix(context, FortalTokens.gray12, dark(context) ? 0.94 : lightInk),
    ),
    strongInk: ContextToken<Color>(strongInk),
    hairline: ContextToken<Color>(
      (context) => strong(context)
          ? source.resolve(context)
          : mix(context, FortalTokens.gray7, dark(context) ? 0.22 : 0.14),
    ),
  );
}

MixToken<Color> _toneColor(FortalBadgeTone tone) => switch (tone) {
  .neutral => FortalTokens.gray11,
  .accent => FortalTokens.accent11,
  .success => FortalTokens.success,
  .info => FortalTokens.info,
  .warning => FortalTokens.warning,
  .danger => FortalTokens.error9,
  .teal => FortalTokens.toneTeal,
  .sky => FortalTokens.toneSky,
  .orchid => FortalTokens.toneOrchid,
  .violet => FortalTokens.toneViolet,
  .rose => FortalTokens.toneRose,
  .amber => FortalTokens.toneAmber,
};

/// [pixels] at the theme's scaling. One token per value, so equal recipes
/// stay equal.
ContextToken<double> _metric(double pixels) => _metrics.putIfAbsent(
  pixels,
  () => ContextToken<double>(
    (context) => pixels * FortalTheme.of(context).scaling.factor,
  ),
);

final _metrics = <double, ContextToken<double>>{};

/// The small-mark corner, [pixels] at the default theme radius, following
/// radius step 1 through the theme's radius and its full setting.
ContextToken<Radius> _corner(double pixels) => _corners.putIfAbsent(
  pixels,
  () => ContextToken<Radius>((context) {
    final step = FortalTokens.radius1OrFull.resolve(context);
    final base = FortalTokens.radius1.resolve(context);
    return step.x > base.x ? step : step * (pixels / 6);
  }),
);

final _corners = <double, ContextToken<Radius>>{};
