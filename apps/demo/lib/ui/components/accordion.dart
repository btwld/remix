import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../theme/theme.dart';

/// The sizes an accordion comes in. Pixel values are at 100% theme scaling.
enum FortalAccordionSize {
  /// 40px triggers with 12px titles and 16px chevrons.
  size1,

  /// 44px triggers with 13px titles and 17px chevrons. The default.
  size2,

  /// 76px triggers with 17px titles, for page-level questions and answers.
  size3,
}

/// The looks an accordion comes in.
enum FortalAccordionVariant {
  /// A flush list of gray rules.
  surface,

  /// The same list, with the chevron and the open title in the accent's text
  /// step.
  soft,
}

/// The Fortal Accordion recipe: a flush list of items between 1px rules.
///
/// Each item has a bottom rule; [FortalAccordionGroup] draws the one above the
/// first item. Triggers have no fill. Titles are medium weight, foreground at
/// rest and secondary under the pointer. The chevron is muted at rest and
/// foreground under the pointer and while open, and turns over as the item
/// opens. Colours and the turn ride the snappy spring. Panels open over 200ms
/// on the enter ease and close over 150ms on the standard ease, with 13px
/// secondary text and no inset on the start side. A disabled item shows at
/// 50%.
///
/// The panel's end inset is a padding modifier around the content box, so a
/// padding or margin you merge into `.content` adds to it. Clear it with
/// `.content(BoxStyler().wrap(.padding(EdgeInsetsGeometryMix.end(0))))`; a
/// padding modifier you merge must be directional too.
///
/// Under the theme's high contrast the rules move to gray step 10, which keeps
/// 3:1 against the page.
AccordionStyler fortalAccordionStyle({
  FortalAccordionVariant variant = .surface,
  FortalAccordionSize size = .size2,
  AccordionStyler style = const AccordionStyler.create(),
}) {
  final m = _metrics(size);
  final strong = switch (variant) {
    .surface => FortalTokens.gray12(),
    .soft => _accentInk(),
  };

  return AccordionStyler()
      .animate(const SpringAnimationConfig(spring: FortalMotion.springSnappy))
      // Measured against the reference: panels open on the enter ease over
      // 200ms (sum of squared error .009) and close on the standard ease over
      // 150ms (.0003), not on the smooth spring (1.4 and 2.1).
      .contentMotion(
        AnimationConfig.reversible(
          AnimationConfig.curve(
            duration: FortalMotion.standard,
            curve: FortalMotion.easeEnter,
          ),
          reverse: AnimationConfig.curve(
            duration: FortalMotion.fast,
            curve: FortalMotion.easeStandard,
          ),
        ),
      )
      .container(BoxStyler().border(.bottom(_rule())))
      .trigger(
        FlexBoxStyler()
            .direction(.horizontal)
            .crossAxisAlignment(.center)
            .minHeight(m.height)
            .padding(.vertical(m.paddingY))
            .spacing(m.gap),
      )
      .leadingIcon(.color(FortalTokens.gray10()).size(m.icon))
      .title(
        .style(m.title.mix())
            .fontWeight(FortalTokens.fontWeightMedium())
            .color(FortalTokens.gray12()),
      )
      .trailingIcon(
        IconStyler()
            .icon(RemixIcons.chevronDown)
            .size(m.icon)
            .color(FortalTokens.gray10())
            .wrap(.rotate(radians: 0)),
      )
      .content(
        BoxStyler()
            .width(.infinity)
            .padding(.only(bottom: m.contentBottom))
            .wrap(
              WidgetModifierConfig.padding(
                    EdgeInsetsGeometryMix.end(m.contentEnd),
                  )
                  .defaultTextStyle(style: m.content.mix())
                  .defaultTextStyle(
                    style: TextStyleMix().color(FortalTokens.gray11()),
                  ),
            ),
      )
      .onHovered(
        .title(.color(FortalTokens.gray11()))
            .leadingIcon(.color(FortalTokens.gray12()))
            .trailingIcon(.color(strong)),
      )
      .onExpanded(
        AccordionStyler()
            .trailingIcon(
              IconStyler().color(strong).wrap(.rotate(radians: math.pi)),
            )
            .title(variant == .soft ? .color(strong) : TextStyler()),
      )
      .onFocusVisible(.triggerEffects(fortalFocusOutline()))
      .onDisabled(
        AccordionStyler()
            .triggerEffects(.outline(.style(.none)))
            .wrap(.opacity(_disabledOpacity)),
      )
      .merge(style);
}

/// A [RemixAccordionGroup] under the 1px rule that opens a Fortal accordion
/// list.
class FortalAccordionGroup<T> extends StatelessWidget {
  const FortalAccordionGroup({
    super.key,
    required this.controller,
    this.initialExpandedValues = const [],
    required this.child,
  });

  final RemixAccordionController<T> controller;
  final List<T> initialExpandedValues;
  final Widget child;

  @override
  Widget build(BuildContext context) => Box(
    style: BoxStyler().border(.top(_rule())),
    child: RemixAccordionGroup<T>(
      controller: controller,
      initialExpandedValues: initialExpandedValues,
      child: child,
    ),
  );
}

/// The Fortal Accordion: one item of an accordion list, styled by
/// [fortalAccordionStyle].
///
/// By default the panel's content fades in with its height, settling 6px down
/// out of a 2px blur, and fades, lifts and blurs again as it closes. Pass
/// [transitionBuilder] to replace that. The panel keeps an end inset that a
/// merged padding or margin does not remove; see [fortalAccordionStyle].
class FortalAccordion<T> extends StatelessWidget {
  const FortalAccordion({
    super.key,
    this.variant = .surface,
    this.size = .size2,
    this.style = const AccordionStyler.create(),
    required this.value,
    required this.child,
    this.title,
    this.leadingIcon,
    this.trailingIcon,
    this.builder,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    this.onPressChange,
    this.semanticLabel,
    this.transitionBuilder = fortalAccordionTransition,
  });

  /// The flush gray look.
  const FortalAccordion.surface({
    super.key,
    this.size = .size2,
    this.style = const AccordionStyler.create(),
    required this.value,
    required this.child,
    this.title,
    this.leadingIcon,
    this.trailingIcon,
    this.builder,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    this.onPressChange,
    this.semanticLabel,
    this.transitionBuilder = fortalAccordionTransition,
  }) : variant = FortalAccordionVariant.surface;

  /// The accent-tinted look.
  const FortalAccordion.soft({
    super.key,
    this.size = .size2,
    this.style = const AccordionStyler.create(),
    required this.value,
    required this.child,
    this.title,
    this.leadingIcon,
    this.trailingIcon,
    this.builder,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    this.onPressChange,
    this.semanticLabel,
    this.transitionBuilder = fortalAccordionTransition,
  }) : variant = FortalAccordionVariant.soft;

  final FortalAccordionVariant variant;
  final FortalAccordionSize size;
  final AccordionStyler style;
  final T value;
  final Widget child;
  final String? title;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final NakedAccordionTriggerBuilder<T>? builder;
  final bool enabled;
  final MouseCursor mouseCursor;
  final bool enableFeedback;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;
  final ValueChanged<bool>? onHoverChange;
  final ValueChanged<bool>? onPressChange;
  final String? semanticLabel;
  final Widget Function(Widget, Animation<double>)? transitionBuilder;

  @override
  Widget build(BuildContext _) {
    return RemixAccordion<T>(
      style: fortalAccordionStyle(variant: variant, size: size, style: style),
      value: value,
      title: title,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      builder: builder,
      enabled: enabled,
      mouseCursor: mouseCursor,
      enableFeedback: enableFeedback,
      autofocus: autofocus,
      focusNode: focusNode,
      onFocusChange: onFocusChange,
      onHoverChange: onHoverChange,
      onPressChange: onPressChange,
      semanticLabel: semanticLabel,
      transitionBuilder: transitionBuilder,
      child: child,
    );
  }
}

/// [FortalAccordion]'s default panel transition: the panel's height, its
/// content's opacity, a 6px rise and a 2px blur all follow [animation].
Widget fortalAccordionTransition(Widget panel, Animation<double> animation) =>
    AnimatedBuilder(
      animation: animation,
      child: panel,
      builder: (context, panel) {
        final shown = animation.value.clamp(0.0, 1.0);
        final blur = FortalMotion.blurSubtle * (1 - shown);

        return ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: shown,
            child: Opacity(
              opacity: shown,
              // Content fading in is already the open item's.
              alwaysIncludeSemantics: true,
              child: ImageFiltered(
                enabled: blur > 0,
                imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: Transform.translate(
                  offset: Offset(0, -_rise * (1 - shown)),
                  child: panel,
                ),
              ),
            ),
          ),
        );
      },
    );

const _rise = 6.0;
const _disabledOpacity = 0.5;

typedef _Metrics = ({
  double height,
  double paddingY,
  double gap,
  double icon,
  TextStyleToken title,
  TextStyleToken content,
  double contentEnd,
  double contentBottom,
});

_Metrics _metrics(FortalAccordionSize size) => switch (size) {
  .size1 => (
    height: FortalTokens.controlHeight2(),
    paddingY: FortalTokens.space2(),
    gap: FortalTokens.space3(),
    icon: FortalTokens.space4(),
    title: FortalTokens.text1,
    content: FortalTokens.text1,
    contentEnd: FortalTokens.space4(),
    contentBottom: FortalTokens.space3(),
  ),
  .size2 => (
    height: FortalTokens.controlHeight3(),
    paddingY: FortalTokens.space2(),
    gap: FortalTokens.space18(),
    icon: _chevron(),
    title: FortalTokens.text2,
    content: FortalTokens.text2,
    contentEnd: FortalTokens.space5(),
    contentBottom: FortalTokens.space18(),
  ),
  .size3 => (
    height: _height3(),
    paddingY: FortalTokens.space18(),
    gap: FortalTokens.space5(),
    icon: _chevron(),
    title: FortalTokens.text4,
    content: FortalTokens.text3,
    contentEnd: FortalTokens.space7(),
    contentBottom: FortalTokens.space20(),
  ),
};

/// 17px, a sixteenth over the 16px step.
final _chevron = ContextToken<double>(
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
