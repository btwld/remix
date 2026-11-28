import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';
import 'typography.dart';

/// When a [FortalLink] is underlined.
enum FortalLinkUnderline {
  /// On hover, and always under [FortalLink.highContrast].
  auto,

  /// Always.
  always,

  /// Only on hover.
  hover,

  /// Never.
  none,
}

/// The style of a link: accent text that underlines per [underline] in its
/// own colour at 45% (whole under [highContrast]), and rings on keyboard
/// focus.
///
/// Takes a [context] because the focus outline's radius is em-relative to the
/// resolved font size.
LinkStyler fortalLinkStyle(
  BuildContext context, {
  FortalTextSize? size,
  FortalTextWeight? weight,
  FortalLinkUnderline underline = .auto,
  bool softWrap = true,
  bool truncate = false,
  bool highContrast = false,
  required bool actionable,
  LinkStyler style = const LinkStyler.create(),
}) {
  LinkStyler styleFor({bool hovered = false, bool focused = false}) =>
      _stateStyle(
        context,
        size: size,
        weight: weight,
        underline: underline,
        softWrap: softWrap,
        truncate: truncate,
        highContrast: highContrast,
        actionable: actionable,
        hovered: hovered,
        focused: focused,
      );

  if (!actionable) return styleFor().merge(style);

  // The focus-visible snapshot already drops the underline via `focused`; the
  // explicit `none` also clears any decoration inherited through the merge.
  final focusVisible = styleFor(
    focused: true,
  ).label(.decoration(TextDecoration.none));

  return styleFor()
      .wrap(fortalTouchTarget())
      .onHovered(styleFor(hovered: true))
      .onFocusVisible(focusVisible)
      .merge(style);
}

/// Resolves one point in the link's state space.
///
/// Separate from [fortalLinkStyle] because the public recipe returns a style
/// carrying Mix variants, and building those variants needs the flat snapshots
/// they are built from.
LinkStyler _stateStyle(
  BuildContext context, {
  required FortalTextSize? size,
  required FortalTextWeight? weight,
  required FortalLinkUnderline underline,
  required bool softWrap,
  required bool truncate,
  required bool highContrast,
  required bool actionable,
  required bool hovered,
  required bool focused,
}) {
  var textStyle = fortalAccentForeground(
    TextStyler(),
    highContrast: highContrast,
  );
  // An omitted size anchors to the root `text3` token rather than the ambient
  // `DefaultTextStyle`, so a host text run cannot change the link's metrics or
  // its em-relative underline geometry.
  textStyle = textStyle.style(
    fortalTextSizeToken(size ?? FortalTextSize.size3).mix(),
  );
  if (weight != null) {
    textStyle = textStyle.fontWeight(fortalTextWeightToken(weight)());
  }
  // `inherit(false)` drops the text token's even leading (the text style mix
  // has no leading distribution), so set it here to keep the glyphs centred
  // in the line box as CSS does.
  textStyle = textStyle
      .inherit(false)
      .textHeightBehavior(TextHeightBehaviorMix(leadingDistribution: .even));

  final effectiveText = fortalResolveTextToken(
    context,
    size ?? FortalTextSize.size3,
  );
  final fontSize = effectiveText.fontSize!;

  final underlined =
      actionable &&
      !focused &&
      switch (underline) {
        .always => true,
        .hover => hovered,
        .auto => highContrast || hovered,
        .none => false,
      };
  if (underlined) {
    // The text's own colour at 45%, or whole when high contrast leans on the
    // underline to mark the link.
    final ink = fortalResolveColor(
      context,
      highContrast ? FortalTokens.accent12 : FortalTokens.accentContentAlpha,
    );
    final decorationColor = highContrast
        ? ink
        : ink.withValues(alpha: ink.a * 0.45);
    textStyle = textStyle
        .decoration(TextDecoration.underline)
        .decorationStyle(TextDecorationStyle.solid)
        .decorationColor(decorationColor)
        .decorationThickness(math.min(2, math.max(1, 0.05 * fontSize)));
  }
  textStyle = fortalApplyTextFlow(
    textStyle,
    softWrap: softWrap,
    truncate: truncate,
  );

  var style = LinkStyler()
      .label(textStyle)
      .borderRadius(
        BorderRadiusGeometryMix.circular(
          0.07 * fontSize * fortalRadiusFactor(context),
        ),
      );
  if (focused) {
    style = style.containerEffects(fortalFocusOutline());
  }

  return style;
}

/// Token-backed text that becomes an accessible link only when actionable.
///
/// A null [onPressed] disables the link just as [enabled] `false` does: accent
/// text with no focus stop, link role, or activation, and never underlined.
/// Reach for `FortalText(accent: true)` when the text was never meant to
/// navigate.
///
/// `linkUrl` is assistive metadata only and is never launched; navigation stays
/// the caller's responsibility in [onPressed].
///
/// An actionable link activates on pointer and Enter. Space belongs to the
/// Button role and is deliberately left unclaimed.
class FortalLink extends StatelessWidget {
  const FortalLink(
    this.text, {
    super.key,
    this.size,
    this.weight,
    this.underline = FortalLinkUnderline.auto,
    this.softWrap = true,
    this.truncate = false,
    this.highContrast = false,
    this.onPressed,
    this.enabled = true,
    this.linkUrl,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.semanticLabel,
    this.semanticHint,
    this.excludeSemantics = false,
    this.style = const LinkStyler.create(),
  }) : assert(text != ''),
       assert(semanticLabel == null || semanticLabel != ''),
       assert(semanticHint == null || semanticHint != ''),
       assert(linkUrl == null || onPressed != null);

  final String text;
  final FortalTextSize? size;
  final FortalTextWeight? weight;
  final FortalLinkUnderline underline;
  final bool softWrap;
  final bool truncate;
  final bool highContrast;
  final VoidCallback? onPressed;
  final bool enabled;
  final Uri? linkUrl;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enableFeedback;
  final MouseCursor mouseCursor;
  final String? semanticLabel;
  final String? semanticHint;
  final bool excludeSemantics;
  final LinkStyler style;

  @override
  Widget build(BuildContext context) {
    return RemixLink(
      label: text,
      onPressed: onPressed,
      enabled: enabled,
      linkUrl: linkUrl,
      focusNode: focusNode,
      autofocus: autofocus,
      enableFeedback: enableFeedback,
      mouseCursor: mouseCursor,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      excludeSemantics: excludeSemantics,
      style: fortalLinkStyle(
        context,
        size: size,
        weight: weight,
        underline: underline,
        softWrap: softWrap,
        truncate: truncate,
        highContrast: highContrast,
        actionable: enabled && onPressed != null,
        style: style,
      ),
    );
  }
}
