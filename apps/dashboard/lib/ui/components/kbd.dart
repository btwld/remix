import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';
import 'typography.dart';

/// The style of a keyboard key, sized from the surrounding text.
///
/// Without [size] it follows the 16px body text at 75%; with one it takes 80%
/// of that text size. It pins its own weight and line box, so a key stays a
/// key cap whatever copy surrounds it.
BadgeStyler uiKbdStyle(
  BuildContext context, {
  UiTextSize? size,
  BadgeStyler style = const BadgeStyler.create(),
}) {
  final base = uiResolveTextToken(context, size ?? UiTextSize.size3);
  final fontSize = base.fontSize! * (size == null ? 0.75 : 0.8);
  final high = UiTheme.of(context).highContrast;
  final letterSpacing = (base.letterSpacing ?? 0) * (size == null ? 1 : 0.8);

  // Kbd pins its own weight and line box regardless of the surrounding style,
  // so it stays a key cap rather than following surrounding copy.
  final textStyle = TextStyler()
      .style(
        TextStyleMix(
          fontFamily: base.fontFamily,
          fontFamilyFallback: base.fontFamilyFallback,
        ),
      )
      .fontSize(fontSize)
      .fontWeight(UiTokens.fontWeightRegular())
      .height(1.7)
      .letterSpacing(letterSpacing)
      .wordSpacing(-0.1 * fontSize)
      .textAlign(TextAlign.center)
      .softWrap(false)
      .maxLines(1)
      .color(uiResolveColor(context, high ? UiTokens.gray12 : UiTokens.gray11))
      .inherit(false);

  final recipe = BadgeStyler()
      .label(textStyle)
      .minWidth(1.75 * fontSize)
      .padding(.horizontal(0.5 * fontSize).bottom(0.05 * fontSize))
      .borderRadius(
        BorderRadiusGeometryMix.circular(
          0.35 * fontSize * uiRadiusFactor(context),
        ),
      )
      .color(uiResolveColor(context, UiTokens.gray3))
      .border(
        BoxBorderMix.all(
          BorderSideMix(
            color: uiResolveColor(
              context,
              high ? UiTokens.gray10 : UiTokens.gray7,
            ),
            width: UiTokens.borderWidth1(),
          ),
        ),
      );

  return recipe.merge(style);
}

/// One keyboard key or shortcut, drawn as a key cap.
class UiKbd extends StatelessWidget {
  const UiKbd(
    this.text, {
    super.key,
    this.size,
    this.semanticLabel,
    this.excludeSemantics = false,
    this.style = const BadgeStyler.create(),
  }) : assert(text != ''),
       assert(semanticLabel == null || semanticLabel != '');

  final String text;
  final UiTextSize? size;
  final String? semanticLabel;
  final bool excludeSemantics;
  final BadgeStyler style;

  @override
  Widget build(BuildContext context) {
    final content = uiKbdStyle(context, size: size, style: style)(label: text);

    if (excludeSemantics) return ExcludeSemantics(child: content);

    return Semantics(
      keyboardKey: true,
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: content,
    );
  }
}
