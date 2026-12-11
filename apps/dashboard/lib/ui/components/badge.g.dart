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
class UiBadge extends StatelessWidget {
  const UiBadge({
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
  const UiBadge.solid({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = UiBadgeVariant.solid;

  /// A faint tint of the tone under the tone's text. The default.
  const UiBadge.soft({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = UiBadgeVariant.soft;

  /// The soft tint inside a 1px tone hairline.
  const UiBadge.surface({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = UiBadgeVariant.surface;

  /// No fill inside a 1px tone hairline.
  const UiBadge.outline({
    super.key,
    this.size = .size2,
    this.tone = .neutral,
    this.pill = false,
    this.highContrast = false,
    this.style = const BadgeStyler.create(),
    this.label,
    this.child,
    this.labelBuilder,
  }) : variant = UiBadgeVariant.outline;

  final UiBadgeVariant variant;

  final UiBadgeSize size;

  final UiBadgeTone tone;

  final bool pill;

  final bool highContrast;

  final BadgeStyler style;

  final String? label;

  final Widget? child;

  final RemixBadgeLabelBuilder? labelBuilder;

  @override
  Widget build(BuildContext _) {
    return RemixBadge(
      style: uiBadgeStyle(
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
