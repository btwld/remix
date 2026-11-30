import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../theme/theme.dart';

part 'resizable_panels.g.dart';

const _lineWidth = 1.0;
// The line is one pixel; the pointer target around it is the smallest one
// that is still easy to hit.
const _targetWidth = 24.0;
const _gripWidth = 4.0;
const _gripLength = 32.0;
const _gripRestScale = 0.6;
const _gripNudge = 1.0;
const _tabWidth = 18.0;
const _tabLength = 40.0;
const _tabGap = 5.0;
const _tabIconSize = 14.0;
const _clear = Color(0x00000000);

/// The Fortal resizable panels recipe: panes divided by a 1px `gray7` line.
///
/// Under the pointer the line turns `gray8` and a 4 by 32 `gray8` grip fades
/// and grows in over it; keyboard focus shows the grip inside the focus ring.
/// While the handle is pressed or dragged the grip is `gray12`. Next to a
/// hidden pane the line clears and an 18 by 40 `gray2` tab with a `gray11`
/// chevron sits 5px inside the shown pane, pointing the way the pane comes
/// back. A drag follows the pointer. Arrow keys glide the panes on the
/// snappy spring; hiding and showing a pane glides on the smooth spring
/// while the pane's content fades and slides out under its edge.
///
/// [highContrast], or the theme's switch, moves the line and the tab's edge
/// to `gray10` and the hovered line and the grip to `gray12`.
@MixWidget(target: RemixResizablePanels.new)
ResizablePanelsStyler fortalResizablePanelsStyle({
  bool highContrast = false,
  ResizablePanelsStyler style = const ResizablePanelsStyler.create(),
}) {
  return ResizablePanelsStyler()
      // The focus ring runs the length of the line and stops at the group's
      // edge instead of capping 4px outside it.
      .wrap(.clipRect())
      .handleExtent(_lineWidth)
      .handleHitExtent(_targetWidth)
      .handle(fortalResizableHandleStyle(highContrast: highContrast))
      .resizeMotion(
        const SpringAnimationConfig(spring: FortalMotion.springSnappy),
      )
      .collapseMotion(
        const SpringAnimationConfig(spring: FortalMotion.springSmooth),
      )
      .merge(style);
}

/// The style every handle of [fortalResizablePanelsStyle] resolves in its
/// own state.
ResizableHandleStyler fortalResizableHandleStyle({bool highContrast = false}) {
  final line = highContrast ? FortalTokens.gray10() : _lineColor();
  final strong = highContrast ? FortalTokens.gray12() : _strongColor();
  final shownGrip = BoxStyler()
      .wrap(.opacity(1))
      .wrap(
        WidgetModifierConfig.transform(
          transform: Matrix4.identity(),
          alignment: .center,
        ),
      );
  // The line of a hidden pane stays clear under the pointer too. A state
  // variant outranks this one, so each state that colors the line repeats it.
  final clearWhenCollapsed = ResizableHandleStyler().onCollapsed(
    ResizableHandleStyler().color(_clear),
  );
  final liveTab = ResizableHandleStyler()
      .restore(
        BoxStyler().border(
          .all(.color(strong).width(FortalTokens.borderWidth1())),
        ),
      )
      .restoreIcon(IconStyler().color(FortalTokens.gray12()));

  return ResizableHandleStyler()
      .color(line)
      .grip(
        BoxStyler()
            .width(_gripWidth)
            .height(_gripLength)
            .borderRadius(.circular(_gripWidth / 2))
            .color(strong)
            // Half a pixel past the line's center, so the grip's edges sit
            // on whole pixels. A plain inset, so a caller's plain padding
            // modifier merges with it.
            .wrap(.padding(.only(left: _gripNudge)))
            .wrap(.opacity(0))
            .wrap(
              WidgetModifierConfig.transform(
                transform: Matrix4.diagonal3Values(1, _gripRestScale, 1),
                alignment: .center,
              ),
            ),
      )
      .restore(
        BoxStyler()
            .width(_tabWidth)
            .height(_tabLength)
            .alignment(.center)
            .borderRadius(.circular(_tabWidth / 2))
            .color(FortalTokens.gray2())
            .border(.all(.color(line).width(FortalTokens.borderWidth1())))
            .decoration(
              BoxDecorationMix.create(boxShadow: FortalTokens.shadow1.mix()),
            ),
      )
      .restoreGap(_tabGap)
      .restoreIcon(
        IconStyler()
            .icon(RemixIcons.chevronRight)
            .size(_tabIconSize)
            .color(FortalTokens.gray11()),
      )
      .onHovered(
        ResizableHandleStyler()
            .color(strong)
            .grip(shownGrip)
            .merge(liveTab)
            .merge(clearWhenCollapsed),
      )
      .onFocusVisible(
        ResizableHandleStyler()
            .containerEffects(fortalFocusOutline())
            .grip(shownGrip)
            .merge(liveTab),
      )
      .onPressed(
        ResizableHandleStyler()
            .color(strong)
            .grip(shownGrip.color(FortalTokens.gray12()))
            .merge(clearWhenCollapsed),
      )
      .merge(clearWhenCollapsed)
      .animate(
        AnimationConfig.curve(
          duration: FortalMotion.fast,
          curve: FortalMotion.easeStandard,
        ),
      );
}

bool _themeHighContrast(BuildContext context) =>
    FortalTheme.maybeOf(context)?.highContrast ?? false;

final _lineColor = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

final _strongColor = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray12.resolve(context)
      : FortalTokens.gray8.resolve(context),
);
