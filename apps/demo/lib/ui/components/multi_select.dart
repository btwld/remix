import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

part 'multi_select.g.dart';

/// The sizes a multi-select comes in. Pixel values are at 100% theme scaling.
enum FortalMultiSelectSize {
  /// A 32px trigger with 22px chips.
  size1,

  /// A 40px trigger with 25px chips. The default.
  size2,

  /// A 44px trigger with 28px chips.
  size3,
}

/// The trigger's resting frame: the quiet border, or the control border once
/// the theme asks for high contrast.
final _restBorder = fortalContrastLift(
  FortalTokens.gray7,
  FortalTokens.controlBorder,
);

/// The Fortal Multi Select recipe: a rounded field showing the picks as pill
/// chips, over a floating list whose options draw a check when picked.
///
/// It reads top to bottom: the trigger at rest, hovered or open, and
/// disabled; its chips; the panel; the options; then the size.
///
/// Hovering or opening the trigger darkens its border and fills it muted,
/// and the chips lift to the surface color. The panel drops in from just
/// above the trigger. Options take a muted fill under the pointer or the
/// keyboard and fade when disabled; a picked option shows a check, not a
/// heavier label.
///
/// [highContrast] moves the resting border to the control border and the
/// placeholder and chevron to gray step 11. The theme's high contrast switch
/// moves the border too.
@MixWidget(target: RemixMultiSelect.new)
SelectStyler fortalMultiSelectStyle({
  FortalMultiSelectSize size = .size2,
  bool highContrast = false,
  SelectStyler style = const SelectStyler.create(),
}) {
  final m = _metrics(size);
  final border = highContrast ? FortalTokens.controlBorder() : _restBorder();
  final muted = highContrast ? FortalTokens.gray11() : FortalTokens.gray10();
  TextStyler text(double size, Color color) => TextStyler()
      .fontSize(size)
      .height(1.4)
      .letterSpacing(-.01 * size)
      .color(color)
      .maxLines(1)
      .overflow(.ellipsis);

  final lifted = SelectTriggerStyler()
      .color(FortalTokens.gray3())
      .border(
        .all(
          .color(
            fortalContrastLift(
              FortalTokens.gray8,
              FortalTokens.controlBorder,
            )(),
          ),
        ),
      )
      .chip(BoxStyler().color(FortalTokens.gray2()));

  return SelectStyler()
      .trigger(
        SelectTriggerStyler()
            .direction(.horizontal)
            .crossAxisAlignment(.center)
            .spacing(8)
            .constraints(.minHeight(m.height))
            // The 10px chevron box sits where a 16px one would centre its
            // mark, so the end padding takes the other 3px.
            .padding(.only(left: 12, right: 14, top: m.inset, bottom: m.inset))
            .borderRadius(.circular(14))
            .border(.all(.color(border).width(1)))
            .color(FortalTokens.gray2())
            .placeholder(text(m.text, muted))
            .indicator(.color(muted).size(_chevron))
            .chip(
              BoxStyler()
                  .constraints(.maxWidth(144))
                  .margin(.only(right: 5))
                  // The 1px ring sits inside the box, so the padding is 1px
                  // short of the chip's 4px by 8px inset.
                  .padding(.symmetric(horizontal: 7, vertical: m.chipInset))
                  .borderRadius(.circular(999))
                  .border(
                    .all(
                      .color(
                        fortalContrastLift(
                          FortalTokens.gray6,
                          FortalTokens.gray10,
                        )(),
                      ).width(1),
                    ),
                  )
                  .color(FortalTokens.gray3()),
            )
            .chipLabel(text(12, FortalTokens.gray12()))
            .overflowLabel(
              text(
                12,
                FortalTokens.gray11(),
              ).fontFeatures([const FontFeature.tabularFigures()]),
            )
            .onFocusVisible(.containerEffects(fortalFocusOutline()))
            .onHovered(lifted)
            .onSelected(lifted)
            .onDisabled(SelectTriggerStyler().wrap(.opacity(.5)))
            .animate(
              AnimationConfig.curve(
                duration: FortalMotion.fast,
                curve: FortalMotion.easeStandard,
              ),
            ),
      )
      .content(
        SelectContentStyler()
            .margin(.only(top: 8))
            .minWidth(remixAnchorWidth())
            .padding(.all(5))
            .borderRadius(.circular(20))
            .border(.all(.color(fortalHairline()).width(1)))
            .color(FortalTokens.colorPanelSolid())
            .decoration(
              BoxDecorationMix.create(boxShadow: FortalTokens.shadow5.mix()),
            )
            .clipBehavior(Clip.antiAlias),
      )
      .item(
        SelectMenuItemStyler()
            .direction(.horizontal)
            .crossAxisAlignment(.center)
            .spacing(12)
            .constraints(.minHeight(38))
            .padding(.horizontal(11))
            .borderRadius(.circular(15))
            .color(fortalClear(FortalTokens.gray3))
            .text(text(13, FortalTokens.gray12()))
            .indicator(BoxStyler(alignment: .center).size(16, 16))
            .icon(IconStyler(color: FortalTokens.gray12(), size: _check))
            .onHovered(SelectMenuItemStyler().color(FortalTokens.gray3()))
            .onFocusVisible(SelectMenuItemStyler().color(FortalTokens.gray3()))
            .onDisabled(SelectMenuItemStyler().wrap(.opacity(.42)))
            .animate(
              AnimationConfig.curve(
                duration: FortalMotion.instant,
                curve: FortalMotion.easeStandard,
              ),
            ),
      )
      .panelTransition(_panelTransition)
      .merge(style);
}

// The chevron and check glyphs fill their boxes, so these boxes draw marks
// as wide as Fortal's 16px chevron and check, which leave a margin.
const _chevron = 10.0;
const _check = 12.0;

typedef _Metrics = ({
  double height,
  double inset,
  double chipInset,
  double text,
});

_Metrics _metrics(FortalMultiSelectSize size) => switch (size) {
  .size1 => (height: 32, inset: 3, chipInset: 2, text: 13),
  .size2 => (height: 40, inset: 5, chipInset: 3, text: 13),
  .size3 => (height: 44, inset: 6, chipInset: 4, text: 13),
};

/// Drops the panel in from 6px above at 97% scale on the snappy spring while
/// it fades in over 150ms on the enter ease, and lifts it out to 4px above at
/// 98% over 100ms on the standard ease.
final _panelTransition = RemixPanelTransition(
  duration: FortalSpringCurve.snappy.duration,
  reverseDuration: FortalMotion.instant,
  builder: _panelBuilder,
);

Widget _panelBuilder(
  BuildContext context,
  RemixPanelTransitionInfo info,
  Widget panel,
) {
  final animation = info.animation;
  final span = FortalSpringCurve.snappy.duration;
  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final t = animation.value;
      final leaving =
          animation.status == AnimationStatus.reverse ||
          animation.status == AnimationStatus.dismissed;
      final double rest;
      final double opacity;
      if (leaving) {
        rest = FortalMotion.easeStandard.transform(1 - t);
        opacity = 1 - rest;
      } else {
        rest = 1 - FortalSpringCurve.snappy.transform(t);
        final faded =
            (span.inMicroseconds * t / FortalMotion.fast.inMicroseconds).clamp(
              0.0,
              1.0,
            );
        opacity = FortalMotion.easeEnter.transform(faded);
      }
      return Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (leaving ? -4 : -6) * rest),
          child: Transform.scale(
            scale: 1 - (leaving ? .02 : .03) * rest,
            alignment: Alignment.topCenter,
            child: child,
          ),
        ),
      );
    },
    child: panel,
  );
}
