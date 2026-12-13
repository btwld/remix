// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badge.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal Badge recipe.
///
/// It reads top to bottom: the size, then the variant's colors in the
/// [tone]. Colors and the hairline ease over 200ms when the tone or variant
/// changes. [pill] rounds the ends fully.
///
/// [highContrast], or the theme's high contrast, moves the label most of the
/// way to the foreground and draws the hairline in the full tone.
class FortalBadge extends StatelessWidget {
  const FortalBadge({
    super.key,
    this.variant = .soft,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  });

  /// The tone's solid fill under a page-colored label; ink for neutral.
  const FortalBadge.solid({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = FortalBadgeVariant.solid;

  /// A faint tint of the tone under the tone's text. The default.
  const FortalBadge.soft({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = FortalBadgeVariant.soft;

  /// The soft tint inside a 1px tone hairline.
  const FortalBadge.surface({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = FortalBadgeVariant.surface;

  /// No fill inside a 1px tone hairline.
  const FortalBadge.outline({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = FortalBadgeVariant.outline;

  final FortalBadgeVariant variant;

  final FortalBadgeSize size;

  final FortalBadgeTone tone;

  final bool pill;

  final bool highContrast;

  final BadgeStyler style;

  final String? label;

  final Widget? child;

  final RemixBadgeLabelBuilder? labelBuilder;

  @override
  Widget build(BuildContext _) {
    return RemixBadge(
      style: fortalBadgeStyle(
        variant: variant,
        size: size,
        tone: tone,
        pill: pill,
        highContrast: highContrast,
        style: style,
      ),
      label: label,
      labelBuilder: labelBuilder,
      child: child,
    );
  }
}
