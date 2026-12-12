import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../icons.dart';
import '../motion/motion.dart';
import '../theme/theme.dart';

part 'menu.g.dart';

/// The sizes a menu comes in. Pixel values are at 100% theme scaling.
enum FortalMenuSize {
  /// 32px items with 13px text.
  size1,

  /// 36px items with 13px text. The default.
  size2,
}

/// How a menu marks the item under the pointer or keyboard.
enum FortalMenuVariant {
  /// The muted neutral fill.
  solid,

  /// A faint accent tint.
  soft,
}

/// The Fortal Menu recipe: the trigger, the floating panel, its items,
/// submenu items and dividers.
///
/// The trigger is a 32px framed control with a chevron that turns over while
/// the menu is open. The panel opens below the trigger's end edge, rising and
/// growing in from it while its rows fade in one after another, and leaves
/// faster than it came.
///
/// [highContrast] marks the highlighted item with a focus ring as well and
/// draws the trigger frame in the strong border.
@MixWidget(target: RemixMenu.new)
MenuStyler fortalMenuStyle({
  FortalMenuVariant variant = .solid,
  FortalMenuSize size = .size2,
  bool highContrast = false,
  MenuStyler style = const MenuStyler.create(),
}) {
  final metrics = _metrics(size);
  final radius = FortalTokens.radius6();

  return MenuStyler()
      .containerEffects(
        RemixBoxEffectsMix.backdropBlur(FortalTokens.panelBlur()),
      )
      .positioning(
        const OverlayPositionConfig(
          alignment: OverlayAlignment.end,
          sideOffset: _panelGap,
          collisionPadding: EdgeInsets.all(_viewportInset),
        ),
      )
      .trigger(_trigger(highContrast: highContrast))
      .overlay(
        FlexBoxStyler()
            .minWidth(_panelMinWidth)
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
            .color(FortalTokens.colorPanel())
            .decoration(
              BoxDecorationMix.create(boxShadow: FortalTokens.shadow5.mix()),
            )
            .clipBehavior(Clip.antiAlias),
      )
      .item(_item(variant, metrics, highContrast: highContrast))
      .submenuItem(_submenuItem(variant, metrics, highContrast: highContrast))
      .divider(_divider())
      .panelTransition(
        const RemixPanelTransition(
          duration: FortalMotion.spring,
          reverseDuration: FortalMotion.instant,
          builder: _panelMotion,
        ),
      )
      .itemTransition(const RemixMenuItemTransition(builder: _rowMotion))
      .merge(style);
}

/// The Fortal menu item recipe, for styling one item on its own.
///
/// It is the item style [fortalMenuStyle] gives every item, so a call site can
/// match a menu's items outside the menu. [destructive] draws the label and
/// icon in the error tone over an error tint.
MenuItemStyler fortalMenuItemStyle({
  FortalMenuVariant variant = .solid,
  FortalMenuSize size = .size2,
  bool highContrast = false,
  bool destructive = false,
}) {
  final item = _item(variant, _metrics(size), highContrast: highContrast);
  if (!destructive) return item;

  final tone = FortalTokens.error11();
  final highlighted = MenuItemStyler().color(FortalTokens.error3());

  return item
      .label(.color(tone))
      .leadingIcon(.color(tone))
      .onHovered(highlighted)
      .onFocused(highlighted)
      .onPressed(highlighted);
}

const _panelMinWidth = 192.0;
// 5px inside the 1px edge, which is painted in the foreground.
const _panelPadding = 6.0;
const _panelGap = 6.0;
const _viewportInset = 12.0;
const _itemInset = 11.0;
const _iconGap = 10.0;
// The icon sits in a 17px box; a 16px glyph with one more pixel of gap puts
// the label at the same x.
const _iconSize = 16.0;
const _chevronSize = 15.0;
const _disabledOpacity = 0.45;

// The panel rises 5px and grows from 97% toward the trigger as it opens, and
// sinks half as far toward 98.5% as it closes.
const _enterRise = 5.0;
const _enterScale = 0.97;
const _exitRise = 2.5;
const _exitScale = 0.985;

const _rowRise = 2.0;
const _rowStaggerLimit = 4;
const _rowDuration = FortalMotion.standard;

final _fill = AnimationConfig.curve(
  duration: FortalMotion.fast,
  curve: FortalMotion.easeStandard,
);

/// The trigger's side padding: 12px inside its 1px frame.
final _triggerInline = ContextToken<double>(
  (context) =>
      FortalTokens.space3.resolve(context) +
      FortalTokens.borderWidth1.resolve(context),
);

RemixBoxEffectsMix _frame(Color color) =>
    .behindContent(fortalInsetSurface(strokes: [color]));

/// A 32px framed control: surface fill in a border, a muted fill and strong
/// border under the pointer and while open, and a chevron that turns over
/// while open.
MenuTriggerStyler _trigger({required bool highContrast}) {
  final strong = FortalTokens.gray8();
  final muted = MenuTriggerStyler()
      .color(FortalTokens.gray3())
      .containerEffects(_frame(strong));

  // No 40px hit target: the panel anchors to the trigger's box, and a taller
  // target would push it below the 6px gap.
  return MenuTriggerStyler()
      .animate(_fill)
      .minHeight(FortalTokens.controlHeight1())
      .padding(.horizontal(_triggerInline()))
      .spacing(FortalTokens.space2())
      .borderRadius(.all(FortalTokens.radius4OrFull()))
      .color(FortalTokens.gray2())
      .containerEffects(_frame(highContrast ? strong : FortalTokens.gray7()))
      .label(
        .style(FortalTokens.text2.mix())
            .fontWeight(FortalTokens.fontWeightMedium())
            .color(FortalTokens.gray12()),
      )
      .icon(.color(FortalTokens.gray11()).size(_iconSize))
      .trailingIcon(
        IconStyler()
            .icon(FortalIcons.chevronDown)
            .size(_chevronSize)
            .color(FortalTokens.gray10())
            .wrap(.rotate(radians: 0)),
      )
      .onHovered(
        muted.decoration(
          BoxDecorationMix.create(boxShadow: FortalTokens.shadow1.mix()),
        ),
      )
      .onPressed(muted.color(FortalTokens.gray4()))
      // Open: the trigger reports `selected` while its menu is up.
      .onSelected(
        muted.trailingIcon(IconStyler().wrap(.rotate(radians: math.pi))),
      )
      .onFocusVisible(.containerEffects(fortalFocusOutline()))
      .onDisabled(
        MenuTriggerStyler()
            .wrap(.opacity(_disabledOpacity))
            .containerEffects(.outline(.style(.none))),
      );
}

MenuItemStyler _item(
  FortalMenuVariant variant,
  _Metrics metrics, {
  required bool highContrast,
}) {
  final highlighted = MenuItemStyler().color(_highlight(variant)());

  return MenuItemStyler()
      .animate(_fill)
      .direction(.horizontal)
      .spacing(_iconGap + 1)
      .height(metrics.itemHeight)
      .padding(.horizontal(_itemInset))
      .borderRadius(.all(FortalTokens.radius4()))
      .color(fortalClear(_highlight(variant)))
      .label(.style(FortalTokens.text2.mix()).color(FortalTokens.gray12()))
      .leadingIcon(.color(FortalTokens.gray11()).size(_iconSize))
      .trailingIcon(.color(FortalTokens.gray11()).size(_iconSize))
      // A shortcut or count follows the trailing icon's color in every state.
      .trailingText(.color(FortalTokens.gray11()))
      .indicator(.color(FortalTokens.gray12()).size(_iconSize))
      .onHovered(highlighted)
      .onFocused(highlighted)
      .onPressed(highlighted)
      // The highlight marks the keyboard position; high contrast adds a ring.
      .onFocusVisible(
        MenuItemStyler().container(
          highContrast
              ? FlexBoxStyler().fortalFocusRing(radius: FortalTokens.radius4())
              : FlexBoxStyler().wrap(fortalFocusRingModifier(visible: false)),
        ),
      )
      .onDisabled(
        MenuItemStyler()
            .color(fortalClear(_highlight(variant)))
            .wrap(.opacity(_disabledOpacity))
            .container(
              FlexBoxStyler().wrap(fortalFocusRingModifier(visible: false)),
            ),
      );
}

/// A highlighted row's fill.
ColorToken _highlight(FortalMenuVariant variant) => switch (variant) {
  .solid => FortalTokens.gray3,
  .soft => FortalTokens.accentA3,
};

MenuItemStyler _submenuItem(
  FortalMenuVariant variant,
  _Metrics metrics, {
  required bool highContrast,
}) {
  final highlighted = MenuItemStyler().color(_highlight(variant)());

  return MenuItemStyler()
      .trailingIcon(.color(FortalTokens.gray11()).size(_iconSize))
      // An open submenu keeps its row highlighted.
      .onSelected(highlighted);
}

/// A 1px subtle line across the panel's content box, 4px above and below.
DividerStyler _divider() => DividerStyler()
    .height(FortalTokens.borderWidth1())
    .margin(.vertical(FortalTokens.space1()))
    .color(FortalTokens.gray6());

class _Metrics {
  const _Metrics({required this.itemHeight});

  final double itemHeight;
}

_Metrics _metrics(FortalMenuSize size) => switch (size) {
  .size1 => _Metrics(itemHeight: FortalTokens.controlHeight1()),
  .size2 => _Metrics(itemHeight: _itemHeight2()),
};

/// 36px: one 4px space over the small control height.
final _itemHeight2 = ContextToken<double>(
  (context) =>
      FortalTokens.controlHeight1.resolve(context) +
      FortalTokens.space1.resolve(context),
);

double _progress(Duration elapsed, Duration span) =>
    (elapsed.inMicroseconds / span.inMicroseconds).clamp(0.0, 1.0);

/// Where the panel grows from: the trigger's edge on the side it opened.
(Alignment, Offset) _towardTrigger(BuildContext context) {
  final placement = OverlayPlacement.maybeOf(context);
  final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
  final x = switch (placement?.alignment ?? OverlayAlignment.end) {
    OverlayAlignment.start => rtl ? 1.0 : -1.0,
    OverlayAlignment.center => 0.0,
    OverlayAlignment.end => rtl ? -1.0 : 1.0,
  };

  return switch (placement?.side ?? OverlaySide.bottom) {
    OverlaySide.bottom => (Alignment(x, -1), const Offset(0, -1)),
    OverlaySide.top => (Alignment(x, 1), const Offset(0, 1)),
    OverlaySide.left => (const Alignment(1, 0), const Offset(1, 0)),
    OverlaySide.right => (const Alignment(-1, 0), const Offset(-1, 0)),
  };
}

Widget _panelMotion(
  BuildContext context,
  RemixPanelTransitionInfo info,
  Widget panel,
) {
  final (origin, toward) = _towardTrigger(context);

  return AnimatedBuilder(
    animation: info.animation,
    child: panel,
    builder: (context, child) {
      final animation = info.animation;
      final double opacity;
      final double scale;
      final double rise;
      if (animation.status == AnimationStatus.reverse) {
        final t = FortalMotion.easeStandard.transform(1 - animation.value);
        opacity = 1 - t;
        scale = 1 - (1 - _exitScale) * t;
        rise = _exitRise * t;
      } else {
        final elapsed = FortalMotion.spring * animation.value;
        opacity = FortalMotion.easeEnter.transform(
          _progress(elapsed, FortalMotion.fast),
        );
        final travel = FortalSpringCurve.css.transform(animation.value);
        scale = _enterScale + (1 - _enterScale) * travel;
        rise = _enterRise * (1 - travel);
      }
      return Opacity(
        opacity: opacity,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: toward * rise,
          child: Transform.scale(scale: scale, alignment: origin, child: child),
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
      // Keep the row mounted when opening finishes or reverses. Replacing
      // its ancestors would discard focus acquired during the stagger.
      final elapsed = FortalMotion.spring * animation.value - delay;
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
