import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

part 'context_menu.g.dart';

const _rowHeight = 34.0;
const _rowInset = 11.0;
const _iconSize = 15.0;
// The icon sits in a 16px box followed by a 9px gap; a 15px glyph with a
// 10px gap puts the label at the same x.
const _iconGap = 10.0;
// 5px inside the 1px edge, which is painted in the foreground.
const _panelPadding = 6.0;
const _dividerGap = 5.0;
const _panelMinWidth = 208.0;
const _panelMaxHeight = 300.0;
const _viewportInset = 8.0;
const _disabledOpacity = .45;

const _enterScaleFrom = .96;
const _exitScaleTo = .98;
const _rowDuration = Duration(milliseconds: 200);
const _rowRise = 2.0;
const _rowStaggerLimit = 4;
const _rowFill = FortalMotion.instant;

/// The open transition runs until the last staggered row settles.
final _openDuration =
    FortalMotion.staggerItem * _rowStaggerLimit + _rowDuration;

/// The Fortal context menu recipe: the floating panel opened at the pointer,
/// its rows, and their motion.
///
/// The panel grows from the point it opened at and fades in; rows rise into
/// place one after another. Mark a destructive row with
/// [fortalContextMenuItemStyle] and `destructive: true`.
///
/// [highContrast] draws the focus ring on the keyboard-focused row, on top of
/// the highlight fill.
///
/// A [FortalContextMenu] draws the focus ring around its target while the
/// keyboard has focused it. `targetRadius` sets the ring's corner for a target
/// that is not a default [FortalCard].
@MixWidget(target: _FocusRingedContextMenu.new)
MenuStyler fortalContextMenuStyle({
  bool highContrast = false,
  MenuStyler style = const MenuStyler.create(),
}) {
  final radius = FortalTokens.radius6();

  return MenuStyler()
      .positioning(
        const OverlayPositionConfig(
          collisionPadding: EdgeInsets.all(_viewportInset),
        ),
      )
      .overlay(
        FlexBoxStyler()
            .minWidth(_panelMinWidth)
            .maxHeight(_panelMaxHeight)
            .padding(.all(_panelPadding))
            .borderRadius(.all(radius))
            // The panel edge, drawn in the foreground to take no layout space.
            .foregroundDecoration(
              BoxDecorationMix(
                border: BoxBorderMix.all(
                  BorderSideMix(
                    color: FortalTokens.gray7(),
                    width: FortalTokens.borderWidth1(),
                  ),
                ),
                borderRadius: BorderRadiusMix.all(radius),
              ),
            )
            .color(FortalTokens.colorPanelSolid())
            .decoration(
              BoxDecorationMix.create(boxShadow: FortalTokens.shadow5.mix()),
            )
            .clipBehavior(Clip.antiAlias),
      )
      .item(fortalContextMenuItemStyle(highContrast: highContrast))
      .divider(
        DividerStyler()
            .height(FortalTokens.borderWidth1())
            .margin(.vertical(_dividerGap))
            .color(FortalTokens.gray7()),
      )
      .panelTransition(
        RemixPanelTransition(
          duration: _openDuration,
          reverseDuration: FortalMotion.instant,
          builder: _panelMotion,
        ),
      )
      .itemTransition(const RemixMenuItemTransition(builder: _rowMotion))
      .merge(style);
}

/// The Fortal context menu row recipe.
///
/// It is the style [fortalContextMenuStyle] gives every row. Pass it as a
/// row's `style` with [destructive] set to draw that row in the danger color.
MenuItemStyler fortalContextMenuItemStyle({
  bool destructive = false,
  bool highContrast = false,
}) {
  final text = destructive ? FortalTokens.error11() : FortalTokens.gray12();
  final icon = destructive ? FortalTokens.error11() : FortalTokens.gray11();
  final radius = FortalTokens.radius4();
  final fill = destructive ? FortalTokens.error3 : FortalTokens.gray3;
  final highlighted = MenuItemStyler().color(fill());
  final pressed = MenuItemStyler().container(
    FlexBoxStyler().foregroundDecoration(
      BoxDecorationMix(
        color: FortalTokens.grayA3(),
        borderRadius: BorderRadiusMix.all(radius),
      ),
    ),
  );

  return MenuItemStyler()
      .direction(.horizontal)
      .spacing(_iconGap)
      .height(_rowHeight)
      .padding(.horizontal(_rowInset))
      .borderRadius(.all(radius))
      .color(fortalClear(fill))
      .label(.style(FortalTokens.text2.mix()).color(text))
      .leadingIcon(.color(icon).size(_iconSize))
      .trailingIcon(.color(icon).size(_iconSize))
      .trailingText(.color(FortalTokens.gray11()))
      .indicator(.color(icon).size(_iconSize))
      .onHovered(highlighted)
      .onFocused(highlighted)
      .onPressed(pressed)
      .onFocusVisible(
        MenuItemStyler().container(
          highContrast
              ? FlexBoxStyler().fortalFocusRing(radius: radius)
              : FlexBoxStyler().wrap(fortalFocusRingModifier(visible: false)),
        ),
      )
      .onDisabled(
        MenuItemStyler()
            .color(fortalClear(fill))
            .wrap(.opacity(_disabledOpacity)),
      )
      .animate(
        AnimationConfig.curve(
          duration: _rowFill,
          curve: FortalMotion.easeStandard,
        ),
      );
}

/// Draws [RemixContextMenu] and the focus ring around its target.
///
/// It publishes no widget states to [child]. Under a `WidgetStateProvider`
/// Mix stops tracking each descendant's own pointer, so every card inside one
/// target would hover together.
class _FocusRingedContextMenu<T> extends StatefulWidget {
  const _FocusRingedContextMenu({
    super.key,
    required this.style,
    required this.child,
    required this.items,
    this.controller,
    this.onSelected,
    this.onOpen,
    this.onClose,
    this.onCanceled,
    this.onOpenRequested,
    this.onCloseRequested,
    this.enabled = true,
    this.focusNode,
    this.useRootOverlay = false,
    this.positioning,
    this.targetRadius,
  });

  final MenuStyler style;
  final Widget child;
  final List<RemixMenuItemData<T>> items;
  final MenuController? controller;
  final ValueChanged<T>? onSelected;
  final VoidCallback? onOpen;
  final VoidCallback? onClose;
  final VoidCallback? onCanceled;
  final RawMenuAnchorOpenRequestedCallback? onOpenRequested;
  final RawMenuAnchorCloseRequestedCallback? onCloseRequested;
  final bool enabled;
  final FocusNode? focusNode;
  final bool useRootOverlay;
  final OverlayPositionConfig? positioning;
  final Radius? targetRadius;

  @override
  State<_FocusRingedContextMenu<T>> createState() =>
      _FocusRingedContextMenuState<T>();
}

class _FocusRingedContextMenuState<T>
    extends State<_FocusRingedContextMenu<T>> {
  FocusNode? _ownNode;

  FocusNode get _node =>
      widget.focusNode ??
      (_ownNode ??= FocusNode(debugLabel: 'FortalContextMenu target'));

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final node = _node;

    return RemixContextMenu<T>(
      style: widget.style,
      items: widget.items,
      controller: widget.controller,
      onSelected: widget.onSelected,
      onOpen: widget.onOpen,
      onClose: widget.onClose,
      onCanceled: widget.onCanceled,
      onOpenRequested: widget.onOpenRequested,
      onCloseRequested: widget.onCloseRequested,
      enabled: widget.enabled,
      focusNode: node,
      useRootOverlay: widget.useRootOverlay,
      positioning: widget.positioning,
      child: FocusVisibilityScope(
        child: ListenableBuilder(
          listenable: node,
          child: widget.child,
          builder: (context, child) => Box(
            // A built spec, because `style:` would merge in whatever
            // `StyleProvider<BoxSpec>` an ancestor set: its padding would
            // grow the target and its hover rule would track the pointer
            // for every card inside.
            styleSpec: BoxStyler()
                .wrap(
                  fortalFocusRingModifier(
                    radius: widget.targetRadius ?? FortalTokens.radius6(),
                    // A focused control inside the target shows its own
                    // ring, so only primary focus counts.
                    visible:
                        node.hasPrimaryFocus && FocusVisibility.of(context),
                  ),
                )
                .build(context),
            child: child,
          ),
        ),
      ),
    );
  }
}

double _progress(Duration elapsed, Duration span) =>
    (elapsed.inMicroseconds / span.inMicroseconds).clamp(0.0, 1.0);

/// The snappy spring from rest, sampled at [elapsed].
double _snappy(Duration elapsed) =>
    _scaleSpring.x(elapsed.inMicroseconds / Duration.microsecondsPerSecond);

final _scaleSpring = SpringSimulation(FortalMotion.springSnappy, 0, 1, 0);

Widget _panelMotion(
  BuildContext context,
  RemixPanelTransitionInfo info,
  Widget panel,
) {
  final placement = OverlayPlacement.maybeOf(context);
  final point = info.openPosition;
  final origin = point == null || placement == null
      ? Offset.zero
      : point - placement.offset;

  return AnimatedBuilder(
    animation: info.animation,
    child: panel,
    builder: (context, child) {
      final animation = info.animation;
      final double opacity;
      final double scale;
      if (animation.status == AnimationStatus.reverse) {
        final t = FortalMotion.easeStandard.transform(1 - animation.value);
        opacity = 1 - t;
        scale = 1 - (1 - _exitScaleTo) * t;
      } else {
        final elapsed = _openDuration * animation.value;
        opacity = FortalMotion.easeEnter.transform(
          _progress(elapsed, FortalMotion.fast),
        );
        scale = animation.value == 1
            ? 1
            : _enterScaleFrom + (1 - _enterScaleFrom) * _snappy(elapsed);
      }
      return Opacity(
        opacity: opacity,
        alwaysIncludeSemantics: true,
        child: Transform.scale(
          scale: scale,
          alignment: Alignment.topLeft,
          origin: origin,
          child: child,
        ),
      );
    },
  );
}

Widget _rowMotion(
  BuildContext context,
  RemixMenuItemTransitionInfo info,
  Widget entry,
) {
  final delay =
      FortalMotion.staggerItem * math.min(info.index, _rowStaggerLimit);

  return AnimatedBuilder(
    animation: info.animation,
    child: entry,
    builder: (context, child) {
      final animation = info.animation;
      final elapsed = _openDuration * animation.value - delay;
      // Keep the row mounted if the keyboard focused it during entry.
      final t = animation.status == AnimationStatus.reverse
          ? 1.0
          : FortalMotion.easeEnter.transform(
              elapsed.isNegative ? 0 : _progress(elapsed, _rowDuration),
            );
      return Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, -_rowRise * (1 - t)),
          child: child,
        ),
      );
    },
  );
}
