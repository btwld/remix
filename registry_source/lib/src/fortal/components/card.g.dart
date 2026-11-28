// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal Card recipe: a quiet surface that rises when hovered.
///
/// It reads top to bottom: the size and focus, then the variant's colors for
/// rest, hover and selected, then disabled. A surface card's frame darkens,
/// a raised shadow appears and the card lifts 2px on hover, all on the snappy
/// spring. Keyboard focus darkens the frame; the theme's high contrast draws
/// the focus ring instead and strengthens the frame.
///
/// [padded] false runs content to the frame, as full-bleed media needs.
class FortalCard extends StatelessWidget {
  const FortalCard({
    super.key,
    this.variant = .surface,
    this.size = .size1,
    this.padded = true,
    this.style = const CardStyler.create(),
    this.child,
  });

  /// A surface fill inside a 1px gray frame that lifts 2px under a raised
  /// shadow when hovered.
  const FortalCard.surface({
    super.key,
    this.size = .size1,
    this.padded = true,
    this.style = const CardStyler.create(),
    this.child,
  }) : variant = FortalCardVariant.surface;

  /// No fill or frame until hovered. It sits in a negative margin equal to its
  /// padding, so its content lines up with the content around it.
  const FortalCard.ghost({
    super.key,
    this.size = .size1,
    this.padded = true,
    this.style = const CardStyler.create(),
    this.child,
  }) : variant = FortalCardVariant.ghost;

  final FortalCardVariant variant;

  final FortalCardSize size;

  final bool padded;

  final CardStyler style;

  final Widget? child;

  @override
  Widget build(BuildContext _) {
    return RemixCard(
      style: fortalCardStyle(
        variant: variant,
        size: size,
        padded: padded,
        style: style,
      ),
      child: child,
    );
  }
}
