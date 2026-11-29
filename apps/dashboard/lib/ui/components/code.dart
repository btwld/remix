import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';
import 'typography.dart';

/// The looks inline code comes in, from most to least emphasis.
enum UiCodeVariant {
  /// The accent's solid fill under its contrast text.
  solid,

  /// A gray 3 fill under ink text, or the accent tint when `accent` is set.
  soft,

  /// No fill inside a 1px gray 7 frame, or the accent frame when `accent` is
  /// set.
  outline,

  /// No fill or frame: monospace text in the surrounding color, or in the
  /// accent when `accent` is set.
  ghost,
}

/// The style of inline code: monospace text, padded and filled per [variant].
///
/// The text is 95% of the size's text size for ghost and about 90% for the
/// solid, soft and outline variants.
///
/// Takes a [context] because its padding and corners are em-relative to the
/// resolved font size.
BadgeStyler uiCodeStyle(
  BuildContext context, {
  UiTextSize? size,
  UiCodeVariant variant = .soft,
  UiTextWeight? weight,
  bool softWrap = true,
  bool truncate = false,
  bool accent = false,
  bool highContrast = false,
  BadgeStyler style = const BadgeStyler.create(),
}) {
  final base = uiResolveTextToken(context, size ?? UiTextSize.size3);
  final baseFontSize = base.fontSize!;
  highContrast = highContrast || UiTheme.of(context).highContrast;

  final decorated = variant != .ghost;
  final fontSize = baseFontSize * (decorated ? 0.95 * 0.95 : 0.95);
  // An explicit size keeps its token's absolute line box; the unsized path
  // uses the pinned unitless 1.25.
  final lineHeight = size == null
      ? 1.25
      : (baseFontSize * (base.height ?? 1)) / fontSize;
  final letterSpacing = (base.letterSpacing ?? 0) - (0.007 * fontSize);

  var textStyle = uiOwnTextStyle(
    TextStyler()
        .fontFamily(UiTheme.of(context).monoFontFamily ?? 'Menlo')
        .fontFamilyFallback(const [
          'Menlo',
          'Consolas',
          'Bitstream Vera Sans Mono',
          'monospace',
          'Apple Color Emoji',
          'Segoe UI Emoji',
        ])
        .fontSize(fontSize)
        .height(lineHeight)
        .letterSpacing(letterSpacing),
  );
  if (weight != null) {
    textStyle = textStyle.fontWeight(uiTextWeightToken(weight)());
  }
  textStyle = uiApplyTextFlow(
    textStyle,
    softWrap: softWrap,
    truncate: truncate,
  );

  Color? fill;
  Color? foreground;
  final accent1 = uiResolveColor(context, UiTokens.accent1);
  final accent12 = uiResolveColor(context, UiTokens.accent12);
  final accentA3 = uiResolveColor(context, UiTokens.accentA3);
  final accentSolid = uiResolveColor(context, UiTokens.accentSolid);
  final accentContent = uiResolveColor(context, UiTokens.accentContentAlpha);
  final accentContrast = uiResolveColor(context, UiTokens.accentContrast);
  switch (variant) {
    case .solid:
      fill = highContrast ? accent12 : accentSolid;
      foreground = highContrast ? accent1 : accentContrast;
    // Soft and outline code are neutral, like a neutral badge, unless the
    // caller opts into the accent.
    case .soft when accent:
      fill = accentA3;
      foreground = highContrast ? accent12 : accentContent;
    case .soft:
      fill = uiResolveColor(context, UiTokens.gray3);
      foreground = uiResolveColor(context, UiTokens.gray12);
    case .outline:
      foreground = accent
          ? (highContrast ? accent12 : accentContent)
          : uiResolveColor(context, UiTokens.gray12);
    case .ghost:
      // Ghost is transparent and inherits the ambient colour unless the caller
      // opts into the local accent. Apply only that intended ambient field
      // after Mix composition so an explicit recipe colour or foreground can
      // override it without creating an invalid Flutter TextStyle.
      if (accent) {
        foreground = highContrast ? accent12 : accentContent;
      } else {
        textStyle = textStyle.merge(
          TextStyler.create(
            style: Prop<TextStyle>.directives([
              _AmbientCodeForegroundDirective(
                DefaultTextStyle.of(context).style,
              ),
            ]),
          ),
        );
      }
  }
  if (foreground != null) textStyle = textStyle.color(foreground);

  var recipe = BadgeStyler()
      .label(textStyle)
      .borderRadius(
        BorderRadiusGeometryMix.circular(
          (0.5 + 0.2 * fontSize) * uiRadiusFactor(context),
        ),
      );
  if (decorated) {
    recipe = recipe.padding(
      EdgeInsetsGeometryMix.symmetric(
        horizontal: 0.25 * fontSize,
        vertical: 0.10 * fontSize,
      ),
    );
  }
  if (fill != null) recipe = recipe.color(fill);

  if (variant == .outline) {
    final ringWidth = math.max(1.0, 0.033 * fontSize);
    recipe = recipe.containerEffects(
      RemixBoxEffectsMix.behindContent(
        RemixBoxEffectLayerMix(
          shadows: [
            RemixBoxShadowMix(
              kind: .inset,
              color: uiResolveColor(context, switch ((accent, highContrast)) {
                (true, true) => UiTokens.accentA7,
                (true, false) => UiTokens.accentA8,
                (false, true) => UiTokens.gray10,
                (false, false) => UiTokens.gray7,
              }),
              spreadRadius: ringWidth,
            ),
            if (highContrast && accent)
              RemixBoxShadowMix(
                kind: .inset,
                color: uiResolveColor(context, UiTokens.grayA11),
                spreadRadius: ringWidth,
              ),
          ],
        ),
      ),
    );
  }

  return recipe.merge(style);
}

final class _AmbientCodeForegroundDirective extends Directive<TextStyle> {
  _AmbientCodeForegroundDirective(TextStyle ambient)
    : color = ambient.color,
      foreground = ambient.foreground;

  final Color? color;
  final Paint? foreground;

  @override
  String get key => 'ui_code_ambient_foreground';

  @override
  TextStyle apply(TextStyle style) {
    final hasAmbientFallback = _ambientCodeForegroundFallbacks[style] ?? false;
    if (!hasAmbientFallback &&
        (style.color != null || style.foreground != null)) {
      return style;
    }
    if (color == null && foreground == null) return style;

    late final TextStyle result;
    if (foreground case final paint?) {
      result = style.copyWith(foreground: paint);
    } else if (style.foreground != null) {
      // Mix concatenates directives when recipes merge. If an earlier fallback
      // supplied a Paint, copyWith cannot clear it in favour of a Color. Keep
      // the equivalent Paint representation so the later recipe still wins
      // without producing an invalid TextStyle(color:, foreground:).
      result = style.copyWith(foreground: Paint()..color = color!);
    } else {
      result = style.copyWith(color: color);
    }

    // Expando keeps provenance out of TextStyle's visual and diagnostic
    // fields, works with assertions disabled, and does not retain resolved
    // styles after Mix finishes applying the directive list.
    _ambientCodeForegroundFallbacks[result] = true;
    return result;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _AmbientCodeForegroundDirective &&
          other.color == color &&
          other.foreground == foreground;

  @override
  int get hashCode => Object.hash(color, foreground);
}

final _ambientCodeForegroundFallbacks = Expando<bool>(
  'ui_code_ambient_foreground',
);

/// Inline monospace code, styled by [uiCodeStyle].
///
/// Code carries no accessibility role: Flutter has no code semantics, and
/// inventing one would misreport the content.
class UiCode extends StatelessWidget {
  const UiCode(
    this.text, {
    super.key,
    this.size,
    this.variant = UiCodeVariant.soft,
    this.weight,
    this.softWrap = true,
    this.truncate = false,
    this.accent = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
  }) : assert(text != '');

  const UiCode.solid(
    this.text, {
    super.key,
    this.size,
    this.weight,
    this.softWrap = true,
    this.truncate = false,
    this.accent = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
  }) : variant = UiCodeVariant.solid,
       assert(text != '');

  const UiCode.soft(
    this.text, {
    super.key,
    this.size,
    this.weight,
    this.softWrap = true,
    this.truncate = false,
    this.accent = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
  }) : variant = UiCodeVariant.soft,
       assert(text != '');

  const UiCode.outline(
    this.text, {
    super.key,
    this.size,
    this.weight,
    this.softWrap = true,
    this.truncate = false,
    this.accent = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
  }) : variant = UiCodeVariant.outline,
       assert(text != '');

  const UiCode.ghost(
    this.text, {
    super.key,
    this.size,
    this.weight,
    this.softWrap = true,
    this.truncate = false,
    this.accent = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
  }) : variant = UiCodeVariant.ghost,
       assert(text != '');

  final String text;
  final UiTextSize? size;
  final UiCodeVariant variant;
  final UiTextWeight? weight;
  final bool softWrap;
  final bool truncate;
  final bool accent;
  final bool highContrast;
  final BadgeStyler style;

  @override
  Widget build(BuildContext context) => uiCodeStyle(
    context,
    size: size,
    variant: variant,
    weight: weight,
    softWrap: softWrap,
    truncate: truncate,
    accent: accent,
    highContrast: highContrast,
    style: style,
  )(label: text);
}
