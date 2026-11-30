import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

part 'disclosure.g.dart';

/// The sizes a disclosure comes in. Pixel values are at 100% theme scaling.
enum FortalDisclosureSize {
  /// 40px trigger with 12px text and 16px icons.
  size1,

  /// 44px trigger with 13px text and 17px icons. The default.
  size2,

  /// 76px trigger with 17px text, for page-level sections.
  size3,
}

/// The looks a disclosure comes in.
enum FortalDisclosureVariant {
  /// A flush section between gray rules.
  surface,

  /// The same section, with trigger icons in the accent's text step.
  soft,
}

/// The Fortal Disclosure recipe: one flush section between 1px rules, drawn
/// like an item of [FortalAccordion].
///
/// The trigger has no fill. Its text is medium weight, foreground at rest and
/// secondary under the pointer; its icons are muted at rest and foreground
/// under the pointer and while open. The content is secondary text with no
/// inset on the start side. A disabled disclosure shows at 50%. Under the
/// theme's high contrast the rules move to gray step 10, which keeps 3:1
/// against the page.
///
/// The panel's end inset is a padding modifier around the content box, so a
/// padding or margin you merge into `.content` adds to it. Clear it with
/// `.content(BoxStyler().wrap(.padding(EdgeInsetsGeometryMix.end(0))))`; a
/// padding modifier you merge must be directional too.
@MixWidget(target: RemixDisclosure.new)
DisclosureStyler fortalDisclosureStyle({
  FortalDisclosureVariant variant = .surface,
  FortalDisclosureSize size = .size2,
  DisclosureStyler style = const DisclosureStyler.create(),
}) {
  final m = _metrics(size);
  final strong = switch (variant) {
    .surface => FortalTokens.gray12(),
    .soft => _accentInk(),
  };

  return DisclosureStyler()
      .animate(
        AnimationConfig.curve(
          duration: FortalMotion.fast,
          curve: FortalMotion.easeStandard,
        ),
      )
      .container(BoxStyler().border(.top(_rule())).border(.bottom(_rule())))
      .trigger(
        BoxStyler()
            .width(.infinity)
            .minHeight(m.height)
            .alignment(.centerLeft)
            .padding(.vertical(m.paddingY))
            .wrap(
              _text(
                m.title,
                FortalTokens.gray12(),
                FortalTokens.gray10(),
                m.icon,
                medium: true,
              ),
            ),
      )
      .content(
        BoxStyler()
            .width(.infinity)
            .padding(.only(bottom: m.contentBottom))
            .wrap(
              WidgetModifierConfig.padding(
                EdgeInsetsGeometryMix.end(m.contentEnd),
              ).merge(
                _text(
                  m.content,
                  FortalTokens.gray11(),
                  FortalTokens.gray10(),
                  m.icon,
                ),
              ),
            ),
      )
      .onHovered(
        .trigger(BoxStyler().wrap(_tint(FortalTokens.gray11(), strong))),
      )
      .onExpanded(.trigger(BoxStyler().wrap(_tint(null, strong))))
      .onFocusVisible(.triggerEffects(fortalFocusOutline()))
      .onDisabled(
        DisclosureStyler()
            .triggerEffects(.outline(.style(.none)))
            .wrap(.opacity(_disabledOpacity)),
      )
      .merge(style);
}

const _disabledOpacity = 0.5;

/// A part's text style and colour and its icons' colour and size.
WidgetModifierConfig _text(
  TextStyleToken style,
  Color color,
  Color iconColor,
  double iconSize, {
  bool medium = false,
}) => WidgetModifierConfig.defaultTextStyle(style: style.mix())
    .defaultTextStyle(
      style: TextStyleMix()
          .fontWeight(
            medium
                ? FortalTokens.fontWeightMedium()
                : FortalTokens.fontWeightRegular(),
          )
          .color(color),
    )
    .merge(WidgetModifierConfig.iconTheme(color: iconColor, size: iconSize));

/// Text and icon colours, leaving the size alone.
WidgetModifierConfig _tint(Color? color, Color iconColor) => color == null
    ? WidgetModifierConfig.iconTheme(color: iconColor)
    : WidgetModifierConfig.defaultTextStyle(
        style: TextStyleMix().color(color),
      ).merge(WidgetModifierConfig.iconTheme(color: iconColor));

typedef _Metrics = ({
  double height,
  double paddingY,
  double icon,
  TextStyleToken title,
  TextStyleToken content,
  double contentEnd,
  double contentBottom,
});

_Metrics _metrics(FortalDisclosureSize size) => switch (size) {
  .size1 => (
    height: FortalTokens.controlHeight2(),
    paddingY: FortalTokens.space2(),
    icon: FortalTokens.space4(),
    title: FortalTokens.text1,
    content: FortalTokens.text1,
    contentEnd: FortalTokens.space4(),
    contentBottom: FortalTokens.space3(),
  ),
  .size2 => (
    height: FortalTokens.controlHeight3(),
    paddingY: FortalTokens.space2(),
    icon: _icon(),
    title: FortalTokens.text2,
    content: FortalTokens.text2,
    contentEnd: FortalTokens.space5(),
    contentBottom: FortalTokens.space18(),
  ),
  .size3 => (
    height: _height3(),
    paddingY: FortalTokens.space18(),
    icon: _icon(),
    title: FortalTokens.text4,
    content: FortalTokens.text3,
    contentEnd: FortalTokens.space7(),
    contentBottom: FortalTokens.space20(),
  ),
};

/// 17px, a sixteenth over the 16px step.
final _icon = ContextToken<double>(
  (context) => FortalTokens.space4.resolve(context) * 17 / 16,
);

/// 76px: the large control height plus the 32px step.
final _height3 = ContextToken<double>(
  (context) =>
      FortalTokens.controlHeight3.resolve(context) +
      FortalTokens.space6.resolve(context),
);

final _accentInk = ContextToken<Color>(
  (context) => FortalTheme.of(context).highContrast
      ? FortalTokens.accent12.resolve(context)
      : FortalTokens.accent11.resolve(context),
);

final _ruleInk = ContextToken<Color>(
  (context) => FortalTheme.of(context).highContrast
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

BorderSideMix _rule() =>
    BorderSideMix(color: _ruleInk(), width: FortalTokens.borderWidth1());
