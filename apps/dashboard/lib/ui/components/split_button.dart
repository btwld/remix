import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'menu.dart';

/// The looks a split button comes in.
enum UiSplitButtonVariant {
  /// An ink pill, 42px tall. The default.
  solid,

  /// A surface pill inside a 1px border, 34px tall.
  surface,
}

/// One pill with two actions: a main button and a chevron that opens a
/// menu of related actions.
///
/// The halves share one frame: a 1px edge around both, a 14px corner on
/// [UiSplitButtonVariant.solid] and a full pill on
/// [UiSplitButtonVariant.surface], and a hairline between them. The main
/// half is 40px tall with 16px sides (surface: 32px, 12px sides, 12px text
/// and at least 142px wide); the chevron half is 38px wide (surface: 32px).
/// Each half tints under the pointer and deepens while pressed; the chevron
/// half stays deep while the menu is open and its chevron turns over. The
/// whole pill presses to 0.97 with the main half and springs back; the
/// chevron half never scales, so the menu opens from a still anchor.
///
/// The menu is a [UiMenu] of 32px rows, opened 4px below the chevron
/// half and aligned to its end. When [label] or [icon] changes, the new one
/// swaps in and the main half's width follows on a spring.
///
/// Each half is its own button with its own focus and semantics; the chevron
/// half is named by [menuSemanticLabel], "[label] more actions" by default.
/// The pill's press is visual only.
///
/// ```dart
/// UiSplitButton<String>(
///   label: 'Deploy',
///   onPressed: deploy,
///   items: const [RemixMenuItem(value: 'preview', label: 'Deploy preview')],
///   onSelected: deployTo,
/// )
/// ```
class UiSplitButton<T> extends StatefulWidget {
  const UiSplitButton({
    super.key,
    this.variant = .solid,
    required this.label,
    this.icon,
    this.onPressed,
    required this.items,
    this.onSelected,
    this.enabled = true,
    this.menuSemanticLabel,
    this.focusNode,
  });

  /// An ink pill, 42px tall.
  const UiSplitButton.solid({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    required this.items,
    this.onSelected,
    this.enabled = true,
    this.menuSemanticLabel,
    this.focusNode,
  }) : variant = UiSplitButtonVariant.solid;

  /// A surface pill inside a 1px border, 34px tall.
  const UiSplitButton.surface({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    required this.items,
    this.onSelected,
    this.enabled = true,
    this.menuSemanticLabel,
    this.focusNode,
  }) : variant = UiSplitButtonVariant.surface;

  final UiSplitButtonVariant variant;
  final String label;

  /// A 16px glyph before [label].
  final IconData? icon;

  /// The main action. Null disables the main half.
  final VoidCallback? onPressed;

  /// The menu's rows. Style a destructive row with
  /// `uiMenuItemStyle(destructive: true)`.
  final List<RemixMenuItemData<T>> items;

  final ValueChanged<T>? onSelected;

  /// False disables both halves and closes any open menu.
  final bool enabled;

  final String? menuSemanticLabel;

  /// The main half's focus node.
  final FocusNode? focusNode;

  @override
  State<UiSplitButton<T>> createState() => _UiSplitButtonState<T>();
}

class _UiSplitButtonState<T> extends State<UiSplitButton<T>> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final solid = widget.variant == .solid;
    final enabled = widget.enabled;
    final mainEnabled = enabled && widget.onPressed != null;

    final main = Listener(
      onPointerDown: mainEnabled ? (_) => _press(true) : null,
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: RemixButton(
        label: widget.label,
        leadingIcon: widget.icon,
        enabled: enabled,
        onPressed: widget.onPressed,
        focusNode: widget.focusNode,
        leadingIconBuilder: widget.icon == null
            ? null
            : (context, spec, icon) => UiSwap(
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  key: ValueKey(icon),
                  size: spec.size,
                  color: spec.color,
                ),
              ),
        textBuilder: (context, spec, text) => UiSizeMorph(
          widthTiming: UiTiming.morph,
          heightTiming: UiTiming.morph,
          alignment: AlignmentDirectional.centerStart,
          child: UiTextSwap(text, style: spec.style),
        ),
        style: uiSplitButtonMainStyle(
          variant: widget.variant,
          direction: Directionality.of(context),
        ),
      ),
    );

    final menu = UiMenu<T>(
      // Disabling removes the entire open menu, including any submenu and
      // its item callbacks, without waiting for an exit animation.
      key: ValueKey(enabled),
      size: .size1,
      items: widget.items,
      onSelected: enabled ? widget.onSelected : null,
      positioning: const OverlayPositionConfig(
        alignment: OverlayAlignment.end,
        sideOffset: _menuGap,
        collisionPadding: EdgeInsets.all(_viewportInset),
      ),
      trigger: RemixMenuTrigger.control(
        builder: (context, handle) => RemixIconButton(
          icon: RemixIcons.chevronDown,
          semanticLabel:
              widget.menuSemanticLabel ?? '${widget.label} more actions',
          enabled: enabled,
          focusNode: handle.focusNode,
          onPressed: handle.toggle,
          iconBuilder: (context, spec, icon) => RemixReducedMotionBuilder(
            builder: (context, reduceMotion) => AnimatedRotation(
              turns: handle.isOpen ? 0.5 : 0,
              duration: reduceMotion
                  ? Duration.zero
                  : UiSpringCurve.css.duration,
              curve: UiSpringCurve.css,
              child: Icon(icon, size: spec.size, color: spec.color),
            ),
          ),
          style: uiSplitButtonTriggerStyle(
            variant: widget.variant,
            open: handle.isOpen,
            direction: Directionality.of(context),
          ),
        ),
      ),
    );

    return UiAnimatedVisual(
      visual: UiVisual(scale: _pressed ? _pressedScale : 1),
      timing: _pressed ? _pressIn : _pressOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: solid
              ? UiTokens.gray12.resolve(context)
              : UiTokens.gray2.resolve(context),
          border: Border.all(
            color: solid ? UiTokens.gray12.resolve(context) : _frame(context),
            width: UiTokens.borderWidth1.resolve(context),
          ),
          borderRadius: BorderRadius.all(
            solid ? UiTokens.radius4OrFull.resolve(context) : _pill,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(UiTokens.borderWidth1.resolve(context)),
          child: Row(mainAxisSize: .min, children: [main, menu]),
        ),
      ),
    );
  }
}

/// The main half: the pill's start side, tinting under the pointer.
///
/// [direction] puts the rounded corners on the start side.
ButtonStyler uiSplitButtonMainStyle({
  UiSplitButtonVariant variant = .solid,
  TextDirection direction = .ltr,
}) {
  final solid = variant == .solid;
  final corner = solid ? _innerCorner() : _pill;

  return _half(solid)
      .direction(.horizontal)
      .mainAxisSize(.min)
      .mainAxisAlignment(.center)
      .spacing(UiTokens.space2())
      .minHeight(solid ? UiTokens.controlHeight2() : UiTokens.controlHeight1())
      .minWidth(solid ? 0 : _surfaceMainMinWidth)
      .padding(.horizontal(solid ? UiTokens.space4() : UiTokens.space3()))
      .borderRadius(
        direction == .ltr
            ? BorderRadiusMix(topLeft: corner, bottomLeft: corner)
            : BorderRadiusMix(topRight: corner, bottomRight: corner),
      )
      .label(
        .style(
          (solid ? UiTokens.text2 : UiTokens.text1).mix(),
        ).fontWeight(UiTokens.fontWeightMedium()),
      )
      .icon(.size(UiTokens.space4()));
}

/// The chevron half: the pill's end side behind a hairline, deep while the
/// menu is [open].
///
/// [direction] puts the rounded corners and the hairline on their sides.
IconButtonStyler uiSplitButtonTriggerStyle({
  UiSplitButtonVariant variant = .solid,
  bool open = false,
  TextDirection direction = .ltr,
}) {
  final ltr = direction == .ltr;
  final solid = variant == .solid;
  final corner = solid ? _innerCorner() : _pill;
  final width = solid ? _solidTriggerWidth : UiTokens.controlHeight1();
  final style = IconButtonStyler()
      .animate(_fill)
      .size(
        width,
        solid ? UiTokens.controlHeight2() : UiTokens.controlHeight1(),
      )
      .borderRadius(
        ltr
            ? BorderRadiusMix(topRight: corner, bottomRight: corner)
            : BorderRadiusMix(topLeft: corner, bottomLeft: corner),
      )
      .border(
        (ltr ? BorderMix.left : BorderMix.right)(
          BorderSideMix(
            color: solid
                ? uiContrastLift(_inkDivider, _inkDividerLifted)()
                : uiContrastLift(UiTokens.gray6, UiTokens.gray10)(),
            width: UiTokens.borderWidth1(),
          ),
        ),
      )
      .color(solid ? UiTokens.gray12() : UiTokens.gray2())
      .icon(
        .size(
          UiTokens.space4(),
        ).color(solid ? UiTokens.gray1() : UiTokens.gray12()),
      )
      .onHovered(
        IconButtonStyler().color(solid ? _inkHover() : UiTokens.gray3()),
      )
      .onPressed(
        IconButtonStyler().color(solid ? _inkPressed() : _surfacePressed()),
      )
      .onFocusVisible(.containerEffects(uiFocusOutline()))
      .onDisabled(
        IconButtonStyler()
            .containerEffects(.outline(.style(.none)))
            .wrap(.opacity(_disabledOpacity)),
      );

  if (!open) return style;
  final deep = IconButtonStyler().color(
    solid ? _inkPressed() : _surfacePressed(),
  );

  return style.merge(deep).onHovered(deep);
}

ButtonStyler _half(bool solid) {
  final ink = solid ? UiTokens.gray1() : UiTokens.gray12();

  return ButtonStyler()
      .animate(_fill)
      .color(solid ? UiTokens.gray12() : UiTokens.gray2())
      .label(.color(ink))
      .icon(.color(ink))
      .onHovered(ButtonStyler().color(solid ? _inkHover() : UiTokens.gray3()))
      .onPressed(
        ButtonStyler().color(solid ? _inkPressed() : _surfacePressed()),
      )
      .onFocusVisible(.containerEffects(uiFocusOutline()))
      .onDisabled(
        ButtonStyler()
            .containerEffects(.outline(.style(.none)))
            .wrap(.opacity(_disabledOpacity)),
      );
}

const _pressedScale = 0.97;
const _pill = Radius.circular(9999);
const _disabledOpacity = 0.52;
const _menuGap = 4.0;
const _viewportInset = 12.0;
const _solidTriggerWidth = 38.0;
const _surfaceMainMinWidth = 142.0;

/// The pill presses in over 100ms and springs back over 440ms.
const _pressIn = UiVisualTiming.all(UiTiming.instant);
const _pressOut = UiVisualTiming.all(UiSpringTiming(UiMotion.springCss));

final _fill = AnimationConfig.curve(
  duration: UiMotion.fast,
  curve: UiMotion.easeStandard,
);

/// The control corner less the 1px edge, so the halves sit flush inside it.
final _innerCorner = ContextToken<Radius>(
  (context) =>
      UiTokens.radius4OrFull.resolve(context) -
      Radius.circular(UiTokens.borderWidth1.resolve(context)),
);

Color _ink(BuildContext context, double towardPage) => mixOklabPremultiplied(
  UiTokens.gray12.resolve(context),
  UiTokens.gray1.resolve(context),
  towardPage,
);

final _inkHover = ContextToken<Color>((context) => _ink(context, 0.12));
final _inkPressed = ContextToken<Color>((context) => _ink(context, 0.2));
final _inkDivider = ContextToken<Color>((context) => _ink(context, 0.18));

/// The divider over the ink fill under high contrast: past halfway to the
/// page, so it clears 3:1 against the fill on both sides.
final _inkDividerLifted = ContextToken<Color>((context) => _ink(context, 0.55));

/// The muted surface mixed 55% toward the border.
final _surfacePressed = ContextToken<Color>(
  (context) => mixOklabPremultiplied(
    UiTokens.gray3.resolve(context),
    UiTokens.gray7.resolve(context),
    0.55,
  ),
);

/// The surface pill's border, or gray 10 under the theme's high contrast.
Color _frame(BuildContext context) =>
    (UiTheme.maybeOf(context)?.highContrast ?? false)
    ? UiTokens.gray10.resolve(context)
    : UiTokens.gray7.resolve(context);
