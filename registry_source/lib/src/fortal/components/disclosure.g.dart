// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'disclosure.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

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
class FortalDisclosure extends StatelessWidget {
  const FortalDisclosure({
    super.key,
    this.variant = .surface,
    this.size = .size2,
    this.style = const DisclosureStyler.create(),
    required this.trigger,
    required this.content,
    this.triggerBuilder,
    this.expanded,
    this.defaultExpanded = false,
    this.onExpandedChanged,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.onPressChange,
    this.semanticLabel,
    this.semanticHint,
    this.excludeSemantics = false,
    this.transitionBuilder,
    this.animationStyle = const AnimationStyle(
      curve: Curves.ease,
      duration: Duration(milliseconds: 200),
      reverseDuration: Duration(milliseconds: 200),
    ),
  });

  /// A flush section between gray rules.
  const FortalDisclosure.surface({
    super.key,
    this.size = .size2,
    this.style = const DisclosureStyler.create(),
    required this.trigger,
    required this.content,
    this.triggerBuilder,
    this.expanded,
    this.defaultExpanded = false,
    this.onExpandedChanged,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.onPressChange,
    this.semanticLabel,
    this.semanticHint,
    this.excludeSemantics = false,
    this.transitionBuilder,
    this.animationStyle = const AnimationStyle(
      curve: Curves.ease,
      duration: Duration(milliseconds: 200),
      reverseDuration: Duration(milliseconds: 200),
    ),
  }) : variant = FortalDisclosureVariant.surface;

  /// The same section, with trigger icons in the accent's text step.
  const FortalDisclosure.soft({
    super.key,
    this.size = .size2,
    this.style = const DisclosureStyler.create(),
    required this.trigger,
    required this.content,
    this.triggerBuilder,
    this.expanded,
    this.defaultExpanded = false,
    this.onExpandedChanged,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.onPressChange,
    this.semanticLabel,
    this.semanticHint,
    this.excludeSemantics = false,
    this.transitionBuilder,
    this.animationStyle = const AnimationStyle(
      curve: Curves.ease,
      duration: Duration(milliseconds: 200),
      reverseDuration: Duration(milliseconds: 200),
    ),
  }) : variant = FortalDisclosureVariant.soft;

  final FortalDisclosureVariant variant;

  final FortalDisclosureSize size;

  final DisclosureStyler style;

  final Widget trigger;

  final Widget content;

  final ValueWidgetBuilder<NakedDisclosureState>? triggerBuilder;

  final bool? expanded;

  final bool defaultExpanded;

  final ValueChanged<bool>? onExpandedChanged;

  final bool enabled;

  final MouseCursor mouseCursor;

  final bool enableFeedback;

  final FocusNode? focusNode;

  final bool autofocus;

  final ValueChanged<bool>? onFocusChange;

  final ValueChanged<bool>? onHoverChange;

  final ValueChanged<bool>? onPressChange;

  final String? semanticLabel;

  final String? semanticHint;

  final bool excludeSemantics;

  final NakedDisclosureTransitionBuilder? transitionBuilder;

  final AnimationStyle animationStyle;

  @override
  Widget build(BuildContext _) {
    return RemixDisclosure(
      style: fortalDisclosureStyle(variant: variant, size: size, style: style),
      trigger: trigger,
      content: content,
      triggerBuilder: triggerBuilder,
      expanded: expanded,
      defaultExpanded: defaultExpanded,
      onExpandedChanged: onExpandedChanged,
      enabled: enabled,
      mouseCursor: mouseCursor,
      enableFeedback: enableFeedback,
      focusNode: focusNode,
      autofocus: autofocus,
      onFocusChange: onFocusChange,
      onHoverChange: onHoverChange,
      onPressChange: onPressChange,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      excludeSemantics: excludeSemantics,
      transitionBuilder: transitionBuilder,
      animationStyle: animationStyle,
    );
  }
}
