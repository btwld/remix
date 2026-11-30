import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

part 'tabs.g.dart';

/// The sizes a tab comes in. Pixel values are at 100% theme scaling. Both
/// draw a 32px trigger inside the 42px bar.
enum UiTabsSize {
  /// 12px text, 8px side padding and a 64px minimum width.
  size1,

  /// 13px text, 12px side padding and an 88px minimum width. The default.
  size2,
}

/// The Fortal TabBar recipe: a muted, framed bar whose raised pill glides to
/// the selected tab.
///
/// The bar hugs its tabs: the muted fill inside a 1px border with 14px
/// corners, with 4px beside and between the tabs. Each tab carries half of
/// that gap on either side, so the gap holds in whatever row the caller lays
/// the tabs out in. The pill is the surface fill with a 1px border, 11px
/// corners and the resting shadow, inset from the selected tab's 40px touch
/// target by that half gap and by 4px top and bottom, so it is 32px tall in a
/// 42px bar. It glides over 200ms on the standard ease. Under the theme's
/// high contrast both borders move to gray step 10, which keeps 3:1 against
/// the bar and the page.
@MixWidget(target: RemixTabBar.new)
TabBarStyler uiTabBarStyle({
  TabBarStyler style = const TabBarStyler.create(),
}) => TabBarStyler()
    .mainAxisSize(.min)
    .padding(.horizontal(_tabInset()))
    .color(UiTokens.gray3())
    .border(BoxBorderMix.all(_edge()))
    .borderRadius(.all(UiTokens.radius4()))
    .indicator(
      BoxStyler()
          .margin(.vertical(UiTokens.space1()).horizontal(_tabInset()))
          .color(UiTokens.gray2())
          .border(BoxBorderMix.all(_edge()))
          .borderRadius(.all(_pillRadius()))
          .decoration(
            BoxDecorationMix.create(boxShadow: UiTokens.shadow1.mix()),
          ),
    )
    // Measured against the reference glide: the standard ease over 200ms fits
    // it (sum of squared error .013), the snappy spring does not (.52).
    .indicatorMotion(
      AnimationConfig.curve(
        duration: UiMotion.standard,
        curve: UiMotion.easeStandard,
      ),
    )
    .merge(style);

/// The Fortal TabView recipe: the panel 16px under the bar, in 13px
/// secondary text.
///
/// [UiTabView] also slides and fades its panel in and out by default.
TabViewStyler uiTabViewStyle({
  TabViewStyler style = const TabViewStyler.create(),
}) => TabViewStyler(
  container: BoxStyler()
      .margin(.top(UiTokens.space4()))
      .wrap(
        WidgetModifierConfig.defaultTextStyle(
          style: UiTokens.text2.mix(),
        ).defaultTextStyle(style: TextStyleMix().color(UiTokens.gray11())),
      ),
).merge(style);

/// The Fortal TabView: a tab's panel, styled by [uiTabViewStyle].
///
/// By default the incoming panel fades in over 200ms on the enter ease while
/// it slides 8px into place on the smooth spring, and the outgoing panel fades
/// out over 100ms while it slides 6px the other way. The slide follows the
/// direction the selection moved. Pass a `null` [transitionBuilder] to swap
/// panels at once. Reduced motion swaps at once.
class UiTabView extends StatelessWidget {
  const UiTabView({
    super.key,
    this.style = const TabViewStyler.create(),
    required this.tabId,
    required this.child,
    this.maintainState = true,
    this.transitionBuilder = uiTabViewTransition,
    this.animationStyle = uiTabViewAnimationStyle,
  });

  final TabViewStyler style;

  final String tabId;

  final Widget child;

  final bool maintainState;

  final RemixTabViewTransitionBuilder? transitionBuilder;

  final AnimationStyle animationStyle;

  @override
  Widget build(BuildContext _) {
    return RemixTabView(
      style: uiTabViewStyle(style: style),
      tabId: tabId,
      maintainState: maintainState,
      transitionBuilder: transitionBuilder,
      animationStyle: animationStyle,
      child: child,
    );
  }
}

/// The timing [uiTabViewTransition] expects: the incoming panel's spring
/// forward and 100ms back, both linear because the builder applies the eases.
const uiTabViewAnimationStyle = AnimationStyle(
  curve: Curves.linear,
  duration: _panelEnter,
  reverseCurve: Curves.linear,
  reverseDuration: UiMotion.instant,
);

/// [UiTabView]'s default panel transition.
Widget uiTabViewTransition(
  BuildContext context,
  Animation<double> animation,
  int direction,
  Widget child,
) => AnimatedBuilder(
  animation: animation,
  child: child,
  builder: (context, child) {
    final (:opacity, :dx) = _panelFrame(animation, direction);

    return Opacity(
      opacity: opacity,
      // The panel fading in is already the selected tab's content.
      alwaysIncludeSemantics: true,
      child: Transform.translate(offset: Offset(dx, 0), child: child),
    );
  },
);

/// Long enough for the smooth spring to settle within a tenth of a pixel of
/// the 8px slide.
const _panelEnter = Duration(milliseconds: 460);
const _panelEnterSlide = 8.0;
const _panelExitSlide = 6.0;

({double opacity, double dx}) _panelFrame(
  Animation<double> animation,
  int direction,
) {
  final value = animation.value;
  final status = animation.status;
  if (status == .reverse || status == .dismissed) {
    final travelled = UiMotion.easeStandard.transform(1 - value);

    return (
      opacity: 1 - travelled,
      dx: -direction * _panelExitSlide * travelled,
    );
  }

  final elapsed = value * _panelEnter.inMicroseconds;
  final spring = UiSpringCurve.smooth;
  final fade = math.min(1.0, elapsed / UiMotion.standard.inMicroseconds);
  final slide = math.min(1.0, elapsed / spring.duration.inMicroseconds);

  return (
    opacity: UiMotion.easeEnter.transform(fade),
    dx: direction * _panelEnterSlide * (1 - spring.transform(slide)),
  );
}

/// The Fortal Tab recipe.
///
/// A tab is a 32px trigger with 11px corners and a medium-weight label.
/// Labels are muted at rest, foreground under the pointer and the accent's
/// strong text step when selected, where the bar's pill shows through. Colours
/// change over 150ms. A disabled tab shows at 50%.
///
/// [highContrast], or the theme's high contrast, moves resting labels from
/// gray step 10 to step 11 and the selected label to accent step 12, which
/// keeps 4.5:1 on the bar and the pill.
@MixWidget(target: RemixTab.new)
TabStyler uiTabStyle({
  UiTabsSize size = UiTabsSize.size2,
  bool highContrast = false,
  TabStyler style = const TabStyler.create(),
}) {
  final metrics = switch (size) {
    .size1 => (
      paddingX: UiTokens.space2(),
      minWidth: _minWidth1(),
      text: UiTokens.text1.mix(),
      iconSize: UiTokens.space3(),
    ),
    .size2 => (
      paddingX: UiTokens.space3(),
      minWidth: _minWidth2(),
      text: UiTokens.text2.mix(),
      iconSize: UiTokens.space4(),
    ),
  };
  final restInk = highContrast ? UiTokens.gray11() : _restInk();
  final selectedInk = highContrast ? UiTokens.accent12() : _selectedInk();

  return TabStyler()
      .animate(
        AnimationConfig.curve(
          duration: UiMotion.fast,
          curve: UiMotion.easeStandard,
        ),
      )
      .label(
        .style(
          metrics.text,
        ).fontWeight(UiTokens.fontWeightMedium()).color(restInk),
      )
      .icon(.color(restInk).size(metrics.iconSize))
      .container(
        .direction(.horizontal)
            .minHeight(UiTokens.controlHeight1())
            .minWidth(metrics.minWidth)
            .padding(.horizontal(metrics.paddingX))
            .borderRadius(.all(_pillRadius()))
            .mainAxisAlignment(.center)
            .spacing(UiTokens.space2()),
      )
      .onHovered(
        .label(.color(UiTokens.gray12())).icon(.color(UiTokens.gray12())),
      )
      .onSelected(.label(.color(selectedInk)).icon(.color(selectedInk)))
      .onFocusVisible(.containerEffects(uiFocusOutline()))
      .wrap(uiTouchTarget().padding(.horizontal(_tabInset())))
      .onDisabled(
        TabStyler()
            .label(.color(restInk))
            .icon(.color(restInk))
            .containerEffects(.outline(.style(.none)))
            .wrap(.opacity(_disabledOpacity)),
      )
      .merge(style);
}

const _disabledOpacity = 0.5;

final _restInk = ContextToken<Color>(
  (context) => UiTheme.of(context).highContrast
      ? UiTokens.gray11.resolve(context)
      : UiTokens.gray10.resolve(context),
);

final _selectedInk = ContextToken<Color>(
  (context) => UiTheme.of(context).highContrast
      ? UiTokens.accent12.resolve(context)
      : UiTokens.accent11.resolve(context),
);

final _edgeInk = ContextToken<Color>(
  (context) => UiTheme.of(context).highContrast
      ? UiTokens.gray10.resolve(context)
      : UiTokens.gray7.resolve(context),
);

BorderSideMix _edge() =>
    BorderSideMix(color: _edgeInk(), width: UiTokens.borderWidth1());

/// The bar's corner less the 3px between its border and the pill's.
final _pillRadius = ContextToken<Radius>(
  (context) => Radius.circular(
    UiTokens.radius4.resolve(context).x -
        UiTokens.space1.resolve(context) +
        UiTokens.borderWidth1.resolve(context),
  ),
);

/// Half the 4px gap between tabs.
final _tabInset = ContextToken<double>(
  (context) => UiTokens.space1.resolve(context) / 2,
);

/// 5.5 and 4 times the 16px step: 88px and 64px.
final _minWidth2 = ContextToken<double>(
  (context) => UiTokens.space4.resolve(context) * 5.5,
);
final _minWidth1 = ContextToken<double>(
  (context) => UiTokens.space4.resolve(context) * 4,
);
