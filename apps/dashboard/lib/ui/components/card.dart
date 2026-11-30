import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

part 'card.g.dart';

/// The looks a card comes in.
enum UiCardVariant {
  /// A surface fill inside a 1px gray frame that lifts 2px under a raised
  /// shadow when hovered.
  surface,

  /// No fill or frame until hovered. It sits in a negative margin equal to its
  /// padding, so its content lines up with the content around it.
  ghost,
}

/// The sizes a card comes in. Pixel values are at 100% theme scaling.
enum UiCardSize {
  /// 18px padding and a 20px corner. The default.
  size1,

  /// 20px padding and a 20px corner.
  size2,

  /// 24px padding and a 24px corner.
  size3,

  /// 32px padding and a 24px corner.
  size4,

  /// 48px padding and a 24px corner.
  size5,
}

/// The Fortal Card recipe: a quiet surface that rises when hovered.
///
/// It reads top to bottom: the size and focus, then the variant's colors for
/// rest, hover and selected, then disabled. A surface card's frame darkens,
/// a raised shadow appears and the card lifts 2px on hover, all on the snappy
/// spring. Keyboard focus darkens the frame inside the focus ring. The theme's
/// high contrast strengthens both frames.
///
/// [padded] false runs content to the frame, as full-bleed media needs.
@MixWidget(target: RemixCard.new)
CardStyler uiCardStyle({
  UiCardVariant variant = .surface,
  UiCardSize size = .size1,
  bool padded = true,
  CardStyler style = const CardStyler.create(),
}) => _base(size)
    .merge(switch (variant) {
      .surface => _surface(),
      .ghost => _ghost(size),
    })
    .merge(padded ? null : CardStyler().padding(.all(0)))
    .onDisabled(.containerEffects(.outline(.style(.none))))
    .merge(style);

/// The padding, corner size and clipping of each step, and the focus ring.
CardStyler _base(UiCardSize size) {
  final (:padding, :radius) = switch (size) {
    .size1 => (padding: UiTokens.space18(), radius: UiTokens.radius6()),
    .size2 => (padding: UiTokens.space20(), radius: UiTokens.radius6()),
    .size3 => (padding: UiTokens.space5(), radius: UiTokens.radius7()),
    .size4 => (padding: UiTokens.space6(), radius: UiTokens.radius7()),
    .size5 => (padding: UiTokens.space8(), radius: UiTokens.radius7()),
  };

  return CardStyler()
      .padding(.all(padding))
      .borderRadius(.all(radius))
      .clipBehavior(.antiAlias)
      .onFocusVisible(.containerEffects(uiFocusOutline()));
}

CardStyler _surface() => CardStyler()
    .color(UiTokens.colorSurface())
    .border(.all(.color(_frame()).width(UiTokens.borderWidth1())))
    .onHovered(
      CardStyler()
          .border(.all(.color(_strongFrame())))
          .decoration(
            BoxDecorationMix.create(boxShadow: UiTokens.shadow3.mix()),
          )
          .translate(0, -2)
          // Hover owns the timing, so focus and its ring still land at once.
          .animate(_lift),
    )
    .onFocusVisible(.border(.all(.color(_strongFrame()))))
    .onSelected(.color(UiTokens.gray3()));

CardStyler _ghost(UiCardSize size) => CardStyler()
    .margin(.all(_ghostMargin(size)))
    .color(const Color(0x00000000))
    .onHovered(CardStyler().color(UiTokens.grayA3()).animate(_lift))
    .onFocusVisible(.color(UiTokens.grayA3()))
    .onPressed(.color(UiTokens.grayA4()))
    .onSelected(.color(UiTokens.grayA3()));

const _lift = SpringAnimationConfig(spring: UiMotion.springSnappy);

/// Gray 7, or gray 10 under the theme's high contrast.
final _frame = ContextToken<Color>(
  (context) => UiTheme.of(context).highContrast
      ? UiTokens.gray10.resolve(context)
      : UiTokens.gray7.resolve(context),
);

/// Gray 8, or gray 11 under the theme's high contrast.
final _strongFrame = ContextToken<Color>(
  (context) => UiTheme.of(context).highContrast
      ? UiTokens.gray11.resolve(context)
      : UiTokens.gray8.resolve(context),
);

/// The negative margin that cancels a ghost card's padding.
double _ghostMargin(UiCardSize size) => switch (size) {
  .size1 => UiTokens.cardGhostMargin1(),
  .size2 => UiTokens.cardGhostMargin2(),
  .size3 => UiTokens.cardGhostMargin3(),
  .size4 => UiTokens.cardGhostMargin4(),
  .size5 => UiTokens.cardGhostMargin5(),
};
