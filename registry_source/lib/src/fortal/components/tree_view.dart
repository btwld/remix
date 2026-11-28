import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../theme/theme.dart';

part 'tree_view.g.dart';

// A row slot is 38px: a 36px row below a 2px gap, which collapse together.
const _rowHeight = 36.0;
const _rowGap = 2.0;
const _rowPaddingX = 10.0;
const _indent = 18.0;
const _gap = 8.0;
const _disclosureSize = 14.0;
const _iconSize = 16.0;
const _guideInset = 4.0;
const _guideNudge = 1.0;
const _framePaddingTop = 6.0;
const _framePaddingX = 8.0;
const _framePaddingBottom = 8.0;
const _enterOffset = -6.0;
const _exitOffset = -4.0;
const _stagger = Duration(milliseconds: 35);
// Rows and the selection fill settle on a critically damped spring fitted
// to the design's row height frames: 90 percent of the travel in about
// 100ms, done in about 200ms.
final _rowSpring = SpringDescription.withDurationAndBounce(
  duration: const Duration(milliseconds: 165),
);

// The chevron's spring is two thirds as long, as its design token is.
final _turnSpring = SpringDescription.withDurationAndBounce(
  duration: const Duration(milliseconds: 110),
);

/// The Fortal tree view recipe: 36px rows in a `gray2` frame with a 1px
/// `gray7` edge and a 16px radius.
///
/// Each level indents a row by 18px. Rows rest with `gray11` labels and take
/// `gray12` and a `gray3` fill under the pointer. The selected row keeps a
/// `gray12` label over one `gray3` fill that glides between rows. Chevrons and file icons are `gray10`; folder icons are
/// `gray11` and turn `gray12` when open or selected. A 1px `gray7` guide runs
/// beside rows below the first level. Opening a branch grows its rows on a
/// critically damped spring while they fade in and slide 6px into place,
/// 35ms apart;
/// closing one shrinks them as they fade and slide 4px out over 100ms. The
/// chevron turns on a shorter spring.
///
/// [highContrast], or the theme's switch, moves the frame edge to `gray8`,
/// the guides to `gray10`, and outlines the selection fill in `gray10`.
@MixWidget(target: RemixTreeView.new)
TreeViewStyler fortalTreeViewStyle({
  bool highContrast = false,
  TreeViewStyler style = const TreeViewStyler.create(),
}) {
  final edge = highContrast ? FortalTokens.gray8() : _frameEdge();
  final outline = highContrast ? FortalTokens.gray10() : _selectionOutline();

  return TreeViewStyler()
      .padding(
        .only(
          top: _framePaddingTop,
          left: _framePaddingX,
          right: _framePaddingX,
          bottom: _framePaddingBottom,
        ),
      )
      .border(.all(.color(edge).width(FortalTokens.borderWidth1())))
      .borderRadius(.all(FortalTokens.radius5()))
      .color(FortalTokens.gray2())
      .indent(_indent)
      .item(fortalTreeViewItemStyle(highContrast: highContrast))
      .selection(
        BoxStyler()
            .margin(.only(top: _rowGap))
            .borderRadius(.all(FortalTokens.radius2()))
            .color(FortalTokens.gray3())
            .border(.all(.color(outline).width(FortalTokens.borderWidth1()))),
      )
      .selectionMotion(SpringAnimationConfig(spring: _rowSpring))
      .disclosureMotion(SpringAnimationConfig(spring: _turnSpring))
      .rowMotion(
        TreeViewRowMotion(
          size: SpringAnimationConfig(spring: _rowSpring),
          enter: const CurveAnimationConfig(
            duration: FortalMotion.fast,
            curve: FortalMotion.easeEnter,
          ),
          exit: const CurveAnimationConfig(
            duration: FortalMotion.instant,
            curve: FortalMotion.easeStandard,
          ),
          enterOffset: _enterOffset,
          exitOffset: _exitOffset,
          stagger: _stagger,
        ),
      )
      .merge(style);
}

/// The style every row of [fortalTreeViewStyle] resolves in its own state.
TreeViewItemStyler fortalTreeViewItemStyle({bool highContrast = false}) {
  final guide = highContrast ? FortalTokens.gray10() : _guideColor();

  return TreeViewItemStyler()
      .container(
        BoxStyler()
            .height(_rowHeight)
            .margin(.only(top: _rowGap))
            .padding(.horizontal(_rowPaddingX))
            .borderRadius(.all(FortalTokens.radius2())),
      )
      .spacing(_gap)
      .disclosure(
        IconStyler()
            .icon(RemixIcons.chevronRight)
            .size(_disclosureSize)
            .color(FortalTokens.gray10()),
      )
      .icon(
        IconStyler()
            .icon(RemixIcons.file)
            .size(_iconSize)
            .color(FortalTokens.gray10()),
      )
      .label(
        TextStyler()
            .style(FortalTokens.text2.mix())
            .color(FortalTokens.gray11())
            .maxLines(1)
            .softWrap(false)
            .overflow(.ellipsis),
      )
      .guide(
        BoxStyler()
            .width(FortalTokens.borderWidth1())
            .margin(.only(top: _rowGap + _guideInset, bottom: _guideInset))
            // Half a pixel past the chevron's center, so the line sits on
            // whole pixels. A modifier, so a caller's plain margin merges.
            .wrap(.padding(.directional(start: _guideNudge)))
            .color(guide),
      )
      .onBranch(
        TreeViewItemStyler().icon(
          IconStyler().icon(RemixIcons.folder).color(FortalTokens.gray11()),
        ),
      )
      .onExpanded(
        TreeViewItemStyler().icon(IconStyler().color(FortalTokens.gray12())),
      )
      .onHovered(
        TreeViewItemStyler()
            .container(BoxStyler().color(FortalTokens.gray3()))
            .label(TextStyler().color(FortalTokens.gray12())),
      )
      .onSelected(
        TreeViewItemStyler()
            .label(TextStyler().color(FortalTokens.gray12()))
            .onBranch(
              TreeViewItemStyler().icon(
                IconStyler().color(FortalTokens.gray12()),
              ),
            ),
      )
      .onFocusVisible(
        TreeViewItemStyler().containerEffects(fortalFocusOutline()),
      )
      .onDisabled(
        TreeViewItemStyler()
            .label(TextStyler().color(FortalTokens.gray9()))
            .icon(IconStyler().color(FortalTokens.gray9())),
      )
      .animate(
        AnimationConfig.curve(
          duration: FortalMotion.fast,
          curve: FortalMotion.easeStandard,
        ),
      );
}

bool _themeHighContrast(BuildContext context) =>
    FortalTheme.maybeOf(context)?.highContrast ?? false;

final _frameEdge = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray8.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

final _guideColor = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

final _selectionOutline = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray3.resolve(context),
);
