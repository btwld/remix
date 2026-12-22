import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

part 'avatar.g.dart';

/// The sizes an avatar comes in. Pixel values are at 100% theme scaling.
enum FortalAvatarSize {
  /// 24px circle.
  size1,

  /// 28px circle.
  size2,

  /// 36px circle. The default.
  size3,

  /// 48px circle.
  size4,

  /// 64px circle.
  size5,

  /// 88px circle.
  size6,

  /// 96px circle.
  size7,

  /// 128px circle.
  size8,

  /// 160px circle.
  size9,
}

/// The looks an avatar comes in.
enum FortalAvatarVariant {
  /// A muted gray circle inside a 1px hairline under ink initials. The
  /// default; it ignores the theme accent.
  soft,

  /// The accent's solid fill under its contrast text: ink under every accent.
  solid,
}

/// Whether the person behind an avatar is reachable, drawn by
/// [FortalAvatarStatusDot].
enum FortalAvatarStatus {
  /// A green dot.
  online,

  /// A muted gray dot.
  offline,
}

/// The Fortal Avatar recipe.
///
/// It reads top to bottom: the size and fallback text, then the variant's
/// colors. Every size is a circle at every theme radius. A photo that loads
/// after the first frame fades in from a 4px blur over 200ms.
///
/// [highContrast], or the theme's high contrast, moves the soft hairline to
/// gray step 10 and the solid fill to accent step 12.
///
/// [fallbackLength] is kept for compatibility: one and two initials share
/// the size's fallback type.
@MixWidget(target: RemixAvatar.new)
AvatarStyler fortalAvatarStyle({
  FortalAvatarVariant variant = .soft,
  FortalAvatarSize size = .size3,
  bool highContrast = false,
  int fallbackLength = 1,
  AvatarStyler style = const AvatarStyler.create(),
}) => _base(size, fallbackLength: fallbackLength)
    .merge(switch (variant) {
      .soft => _soft(highContrast),
      .solid => _solid(highContrast),
    })
    .merge(style);

/// The circle, fallback text and icon size of each step.
AvatarStyler _base(FortalAvatarSize size, {required int fallbackLength}) {
  // Icons fill half the circle.
  final (dimension, icon) = switch (size) {
    .size1 => (FortalTokens.space5(), _pixels(12)()),
    .size2 => (_pixels(28)(), _pixels(14)()),
    .size3 => (_pixels(36)(), _pixels(18)()),
    .size4 => (FortalTokens.space8(), FortalTokens.space5()),
    .size5 => (FortalTokens.space9(), FortalTokens.space6()),
    .size6 => (FortalTokens.avatarSize6(), _pixels(44)()),
    .size7 => (FortalTokens.avatarSize7(), FortalTokens.space8()),
    .size8 => (FortalTokens.avatarSize8(), FortalTokens.space9()),
    .size9 => (FortalTokens.avatarSize9(), FortalTokens.avatarIconSize9()),
  };

  return AvatarStyler()
      .clipBehavior(.antiAlias)
      .label(
        TextStyler(style: _fallbackText(size, fallbackLength).mix())
            .fontWeight(FortalTokens.fontWeightMedium())
            .maxLines(1)
            .softWrap(false)
            .wrap(WidgetModifierConfig.modifier(const _AvatarGlyphScaleMix())),
      )
      .icon(.size(icon))
      .size(dimension, dimension)
      .borderRadius(.all(FortalTokens.radiusCircle()))
      .imageTransition(
        const RemixAvatarImageTransition(
          duration: FortalMotion.standard,
          curve: FortalMotion.easeEnter,
          blurSigma: FortalMotion.blurSoft,
        ),
      );
}

/// Keeps the label at a text scale of 1: the initials, and whatever a
/// `labelBuilder` returns, such as the avatar group's `+N` counter.
///
/// The circle does not grow with text, and each size's type is a fraction of
/// its circle, so the label belongs to the graphic, as icons do. It wraps the
/// label rather than the avatar so a badge and a custom child keep the
/// system text scale.
final class _AvatarGlyphScaleMix extends ModifierMix<_AvatarGlyphScale> {
  const _AvatarGlyphScaleMix();

  @override
  _AvatarGlyphScale resolve(BuildContext context) => const _AvatarGlyphScale();

  @override
  _AvatarGlyphScaleMix merge(_AvatarGlyphScaleMix? other) => other ?? this;

  @override
  List<Object?> get props => const [];
}

final class _AvatarGlyphScale extends WidgetModifier<_AvatarGlyphScale> {
  const _AvatarGlyphScale();

  @override
  Widget build(Widget child) => MediaQuery.withNoTextScaling(child: child);

  @override
  _AvatarGlyphScale copyWith() => this;

  @override
  _AvatarGlyphScale lerp(_AvatarGlyphScale? other, double t) => this;

  @override
  List<Object?> get props => const [];
}

/// The fallback text style. One and two initials share each size's style.
TextStyleToken _fallbackText(FortalAvatarSize size, int fallbackLength) =>
    switch ((size, fallbackLength == 2)) {
      (.size1, false) => FortalTokens.avatarFallback1One,
      (.size1, true) => FortalTokens.avatarFallback1Two,
      (.size2, false) => FortalTokens.avatarFallback2One,
      (.size2, true) => FortalTokens.avatarFallback2Two,
      (.size3, false) => FortalTokens.avatarFallback3One,
      (.size3, true) => FortalTokens.avatarFallback3Two,
      (.size4, false) => FortalTokens.avatarFallback4One,
      (.size4, true) => FortalTokens.avatarFallback4Two,
      (.size5, _) => FortalTokens.avatarFallback5,
      (.size6, _) => FortalTokens.avatarFallback6,
      (.size7, _) => FortalTokens.avatarFallback7,
      (.size8, _) => FortalTokens.avatarFallback8,
      (.size9, _) => FortalTokens.avatarFallback9,
    };

AvatarStyler _soft(bool highContrast) => AvatarStyler()
    .color(FortalTokens.gray3())
    .border(
      .all(
        BorderSideMix(
          color: highContrast ? FortalTokens.gray10() : fortalHairline(),
          width: FortalTokens.borderWidth1(),
        ),
      ),
    )
    .labelColor(FortalTokens.gray12())
    .iconColor(FortalTokens.gray11());

AvatarStyler _solid(bool highContrast) {
  final content = highContrast
      ? FortalTokens.accent1()
      : FortalTokens.accentContrast();

  return AvatarStyler()
      .color(
        highContrast ? FortalTokens.accent12() : FortalTokens.accentSolid(),
      )
      .labelColor(content)
      .iconColor(content);
}

/// [value] pixels at the theme's scaling. One token per value, so equal
/// recipes stay equal.
ContextToken<double> _pixels(double value) => _pixelTokens.putIfAbsent(
  value,
  () => ContextToken<double>(
    (context) => value * FortalTheme.of(context).scaling.factor,
  ),
);

final _pixelTokens = <double, ContextToken<double>>{};

/// The presence dot an avatar wears at its bottom end corner: pass it as
/// [FortalAvatar.badge] with the avatar's [size].
///
/// A green dot for [FortalAvatarStatus.online] and a muted one for
/// [FortalAvatarStatus.offline], inside a ring in the surface color and a
/// faint hairline. A new status grows in from 0.6 on the snappy spring while
/// the old one shrinks away over 150ms; null removes the dot the same way.
class FortalAvatarStatusDot extends StatelessWidget {
  const FortalAvatarStatusDot({
    super.key,
    required this.status,
    this.size = .size3,
  });

  /// The status shown, or null for no dot.
  final FortalAvatarStatus? status;

  /// The size of the avatar the dot sits on.
  final FortalAvatarSize size;

  @override
  Widget build(BuildContext context) {
    final scaling = FortalTheme.of(context).scaling.factor;
    final (:dot, :ring, :inset) = switch (size) {
      .size1 || .size2 => (dot: 8.0, ring: 1.5, inset: 0.0),
      .size3 => (dot: 10.0, ring: 2.0, inset: 0.0),
      .size4 => (dot: 12.0, ring: 2.0, inset: 0.0),
      .size5 => (dot: 13.0, ring: 2.0, inset: 0.0),
      _ => (dot: 14.0, ring: 2.0, inset: 4.0),
    };
    final status = this.status;

    // The dot sits inside the avatar's 1px hairline, as an absolutely placed
    // child sits inside its parent's border.
    final shift = (inset + 1) * scaling;

    return Transform.translate(
      offset: Offset(-shift * _endSign(context), -shift),
      child: FortalSwap(
        motion: _dotMotion,
        alignment: AlignmentDirectional.bottomEnd,
        child: status == null
            ? const SizedBox.shrink(key: ValueKey('none'))
            : Box(
                key: ValueKey(status),
                style: BoxStyler()
                    .size(dot * scaling, dot * scaling)
                    .color(
                      status == .online
                          ? FortalTokens.success()
                          : FortalTokens.gray10(),
                    )
                    .border(
                      .all(
                        BorderSideMix(
                          color: FortalTokens.colorSurface(),
                          width: ring,
                        ),
                      ),
                    )
                    .borderRadius(.all(FortalTokens.radiusCircle()))
                    .shadow(
                      BoxShadowMix(
                        color: _dotHairline(),
                        spreadRadius: FortalTokens.borderWidth1(),
                      ),
                    ),
              ),
      ),
    );
  }
}

double _endSign(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl ? -1 : 1;

/// The status hairline: gray 7 at 70%, or gray 10 under high contrast.
final _dotHairline = ContextToken<Color>(
  (context) => fortalThemeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context).withValues(alpha: 0.7),
);

const _dotMotion = FortalSwapMotion(
  enter: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, scale: 0.6),
    timing: FortalVisualTiming.all(FortalTiming.snappy),
  ),
  exit: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, scale: 0.6),
    timing: FortalVisualTiming.all(FortalTiming.fade),
  ),
);
