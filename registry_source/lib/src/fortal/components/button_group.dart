import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'menu.dart';

/// The looks a button group comes in.
enum FortalButtonGroupVariant {
  /// The surface inside a 1px border, with a muted highlight. The default.
  outline,

  /// An ink group whose highlight and dividers mix toward the page.
  solid,
}

/// The heights a button group comes in.
enum FortalButtonGroupSize {
  /// 32px, with 12px sides.
  size1,

  /// 40px, with 14px sides. The default.
  size2,
}

/// One segment of a [FortalButtonGroup]: a label, an icon, or both.
///
/// A segment without [label] shows [icon] alone in a square and is named by
/// [semanticLabel].
@immutable
class FortalButtonGroupItem {
  const FortalButtonGroupItem({
    this.key,
    this.label,
    this.icon,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.reserve = const [],
  }) : assert(
         label != null || (icon != null && semanticLabel != null),
         'A segment needs a label, or an icon and a semanticLabel.',
       );

  /// Keeps the same action focused across moves and label changes. Use a
  /// stable key when names repeat or change. Otherwise the group matches
  /// actions by their accessible name and occurrence.
  final Key? key;

  final String? label;

  /// A 16px glyph before [label].
  final IconData? icon;

  /// Null disables the segment.
  final VoidCallback? onPressed;

  final bool enabled;

  /// Names the segment for assistive technology; defaults to [label].
  final String? semanticLabel;

  /// Labels the segment will show later. The segment keeps the width of the
  /// widest, so a change between them crossfades in place; a label outside
  /// the list springs the segment to its width.
  final List<String> reserve;

  bool get iconOnly => label == null;
}

/// Several actions in one frame: segments joined by hairline dividers, with
/// one soft highlight that travels under them, and an optional chevron
/// segment that opens a menu of further actions.
///
/// The frame is 40px tall with a 1px border and a 14px corner
/// ([FortalButtonGroupSize.size1]: 32px). Segments have no fill of their
/// own: 13px medium text with 14px sides (12px), at least as wide as they
/// are tall; a segment without a label is a square. The highlight sits 3px
/// inside the segment under the pointer, or under a pressed segment, or
/// under the chevron while the menu is open. It glides between segments on
/// the snappy spring, appears in place, fades out when the pointer leaves,
/// and deepens while pressed. The dividers beside it fade away. A pressed
/// segment's content dips to 0.97 (0.9 for a square) and springs back; the
/// chevron never dips, so the menu opens from a still anchor, and it turns
/// over while the menu is open.
///
/// [FortalButtonGroupVariant.solid] is the ink group: gray 12 with gray-1
/// text, its highlight and dividers mixed toward the page. A disabled group
/// shows at 52%; a disabled segment's content shows at 40%.
///
/// Each segment is a button of its own with its own focus, keys and
/// semantics, and keyboard focus rings it. The highlight, dividers and dips
/// are visual only. The chevron is named by [menuSemanticLabel].
///
/// ```dart
/// FortalButtonGroup<String>(
///   items: [
///     FortalButtonGroupItem(key: const ValueKey('merge'), label: 'Merge', onPressed: merge),
///     FortalButtonGroupItem(label: 'Rebase', onPressed: rebase),
///   ],
///   menuItems: const [RemixMenuItem(value: 'squash', label: 'Squash')],
///   onMenuSelected: run,
/// )
/// ```
class FortalButtonGroup<T> extends StatefulWidget {
  const FortalButtonGroup({
    super.key,
    required this.items,
    this.variant = .outline,
    this.size = .size2,
    this.enabled = true,
    this.menuItems = const [],
    this.onMenuSelected,
    this.menuSemanticLabel = 'More actions',
  });

  /// The surface inside a 1px border.
  const FortalButtonGroup.outline({
    super.key,
    required this.items,
    this.size = .size2,
    this.enabled = true,
    this.menuItems = const [],
    this.onMenuSelected,
    this.menuSemanticLabel = 'More actions',
  }) : variant = FortalButtonGroupVariant.outline;

  /// The ink group.
  const FortalButtonGroup.solid({
    super.key,
    required this.items,
    this.size = .size2,
    this.enabled = true,
    this.menuItems = const [],
    this.onMenuSelected,
    this.menuSemanticLabel = 'More actions',
  }) : variant = FortalButtonGroupVariant.solid;

  final List<FortalButtonGroupItem> items;
  final FortalButtonGroupVariant variant;
  final FortalButtonGroupSize size;

  /// False disables every segment.
  final bool enabled;

  /// The chevron segment's menu rows. Empty leaves the chevron out.
  final List<RemixMenuItemData<T>> menuItems;

  final ValueChanged<T>? onMenuSelected;
  final String menuSemanticLabel;

  @override
  State<FortalButtonGroup<T>> createState() => _FortalButtonGroupState<T>();
}

class _FortalButtonGroupState<T> extends State<FortalButtonGroup<T>> {
  int? _hovered;
  int? _pressed;
  bool _menuOpen = false;

  /// The segment the highlight sat under at the last build, and the last one
  /// it sat under at all, where it fades out.
  int? _shown;
  int _last = 0;

  /// Whether the highlight came back from hidden at the last change, so it
  /// appears in place instead of gliding from where it faded out.
  bool _appear = true;

  int get _trigger => widget.items.length;

  bool _enabled(int index) =>
      widget.enabled &&
      (index == _trigger ||
          (widget.items[index].enabled &&
              widget.items[index].onPressed != null));

  int? get _active {
    if (!widget.enabled) return null;

    return _hovered ?? _pressed ?? (_menuOpen ? _trigger : null);
  }

  void _hover(int index, bool inside) => setState(() {
    if (inside) {
      _hovered = index;
    } else if (_hovered == index) {
      _hovered = null;
    }
  });

  void _press(int? index) {
    if (index != _pressed) setState(() => _pressed = index);
  }

  void _menu(bool open) {
    if (mounted && open != _menuOpen) setState(() => _menuOpen = open);
  }

  @override
  void didUpdateWidget(FortalButtonGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || widget.menuItems.isEmpty) _menuOpen = false;
    if (!widget.enabled || widget.items.length != oldWidget.items.length) {
      _hovered = null;
      _pressed = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    if (active != _shown) {
      // A pointer moving between segments leaves one and enters the next in
      // the same frame, so only a change from nothing is an appearance.
      if (active != null) {
        _appear = _shown == null;
        _last = active;
      }
      _shown = active;
    }

    final solid = widget.variant == .solid;
    final hasMenu = widget.menuItems.isNotEmpty;
    final count = widget.items.length + (hasMenu ? 1 : 0);
    final occurrences = <String, int>{};
    Key keyFor(FortalButtonGroupItem item) {
      final name = item.semanticLabel ?? item.label!;

      return item.key ??
          ValueKey((
            name,
            occurrences.update(name, (n) => n + 1, ifAbsent: () => 0),
          ));
    }

    // Keep the same subtree when an action crosses the first divider.
    Widget divided(int index, Widget segment, {Key? key}) => _Divided(
      key: key,
      first: index == 0,
      quiet: active == index || active == index - 1,
      size: widget.size,
      color: solid ? _ink(context, 0.2) : _frame(context),
      child: segment,
    );

    final segments = [
      for (final (index, item) in widget.items.indexed)
        divided(index, _segment(context, index, item), key: keyFor(item)),
      if (hasMenu) divided(_trigger, _chevron(context)),
    ];

    final group = DecoratedBox(
      decoration: BoxDecoration(
        color: solid
            ? FortalTokens.gray12.resolve(context)
            : FortalTokens.gray2.resolve(context),
        border: Border.all(
          color: solid ? FortalTokens.gray12.resolve(context) : _frame(context),
          width: FortalTokens.borderWidth1.resolve(context),
        ),
        borderRadius: BorderRadius.all(
          FortalTokens.radius4OrFull.resolve(context),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(FortalTokens.borderWidth1.resolve(context)),
        child: FortalIndicatorTrack(
          selected: count == 0 ? null : _last.clamp(0, count - 1),
          jump: _appear,
          timing: FortalTiming.snappy,
          indicator: _Highlight(
            visible: active != null,
            pressed: active != null && active == _pressed,
            variant: widget.variant,
          ),
          child: Row(mainAxisSize: .min, children: segments),
        ),
      ),
    );

    return widget.enabled
        ? group
        : Opacity(
            opacity: _disabledGroupOpacity,
            alwaysIncludeSemantics: true,
            child: group,
          );
  }

  /// Hover and press feed the highlight; the segment's own button handles
  /// the press.
  Widget _tracked(int index, {required bool dips, required Widget child}) {
    final enabled = _enabled(index);
    final scale = index < _trigger && widget.items[index].iconOnly
        ? _iconPressedScale
        : _pressedScale;
    final pressed = dips && _pressed == index;

    return FortalIndicatorAnchor(
      value: index,
      child: MouseRegion(
        onEnter: enabled ? (_) => _hover(index, true) : null,
        onExit: (_) => _hover(index, false),
        child: Listener(
          onPointerDown: enabled ? (_) => _press(index) : null,
          onPointerUp: (_) => _press(null),
          onPointerCancel: (_) => _press(null),
          child: FortalAnimatedVisual(
            visual: FortalVisual(scale: pressed ? scale : 1),
            timing: pressed ? _pressIn : _pressOut,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, int index, FortalButtonGroupItem item) {
    final enabled = widget.enabled && item.enabled;
    final icon = item.icon;
    final label = item.label;

    return _tracked(
      index,
      dips: true,
      child: label == null
          ? RemixIconButton(
              icon: icon!,
              semanticLabel: item.semanticLabel!,
              enabled: enabled,
              onPressed: item.onPressed,
              style: fortalButtonGroupIconStyle(
                variant: widget.variant,
                size: widget.size,
                dimDisabled: widget.enabled,
              ),
            )
          : RemixButton(
              label: label,
              leadingIcon: icon,
              enabled: enabled,
              onPressed: item.onPressed,
              semanticLabel: item.semanticLabel,
              textBuilder: (context, spec, text) => Stack(
                alignment: Alignment.center,
                children: [
                  for (final word in item.reserve)
                    Visibility(
                      visible: false,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: Text(word, style: spec.style, maxLines: 1),
                    ),
                  FortalSizeMorph(
                    alignment: AlignmentDirectional.center,
                    child: FortalTextSwap(
                      text,
                      style: spec.style,
                      alignment: AlignmentDirectional.center,
                    ),
                  ),
                ],
              ),
              style: fortalButtonGroupSegmentStyle(
                variant: widget.variant,
                size: widget.size,
                dimDisabled: widget.enabled,
              ),
            ),
    );
  }

  Widget _chevron(BuildContext context) => FortalMenu<T>(
    items: widget.menuItems,
    onSelected: widget.onMenuSelected,
    onOpen: () => _menu(true),
    onClose: () => _menu(false),
    style: MenuStyler().overlay(FlexBoxStyler().minWidth(_menuMinWidth)),
    positioning: const OverlayPositionConfig(
      alignment: OverlayAlignment.end,
      sideOffset: _menuGap,
      alignmentOffset: _hairline,
      collisionPadding: EdgeInsets.all(_viewportInset),
    ),
    trigger: RemixMenuTrigger.control(
      builder: (context, handle) => _tracked(
        _trigger,
        dips: false,
        child: RemixIconButton(
          icon: RemixIcons.chevronDown,
          semanticLabel: widget.menuSemanticLabel,
          enabled: widget.enabled,
          focusNode: handle.focusNode,
          onPressed: handle.toggle,
          iconBuilder: (context, spec, icon) => RemixReducedMotionBuilder(
            builder: (context, reduceMotion) => AnimatedRotation(
              turns: handle.isOpen ? 0.5 : 0,
              duration: reduceMotion
                  ? Duration.zero
                  : FortalSpringCurve.css.duration,
              curve: FortalSpringCurve.css,
              child: Icon(icon, size: spec.size, color: spec.color),
            ),
          ),
          style: fortalButtonGroupIconStyle(
            variant: widget.variant,
            size: widget.size,
            trigger: true,
            open: handle.isOpen,
            dimDisabled: widget.enabled,
          ),
        ),
      ),
    ),
  );
}

/// A labelled segment: no fill of its own, 13px medium text, 14px sides at
/// [FortalButtonGroupSize.size2] and 12px at size 1.
///
/// A disabled segment shows at 40%. Pass [dimDisabled] false inside a
/// disabled group, which dims as one.
ButtonStyler fortalButtonGroupSegmentStyle({
  FortalButtonGroupVariant variant = .outline,
  FortalButtonGroupSize size = .size2,
  bool dimDisabled = true,
}) {
  final ink = _segmentInk(variant);
  final large = size == .size2;

  return ButtonStyler()
      .direction(.horizontal)
      .mainAxisSize(.min)
      .mainAxisAlignment(.center)
      .spacing(large ? FortalTokens.space2() : _phaseGap1)
      .minHeight(_segmentExtent(size)())
      .minWidth(_segmentExtent(size)())
      .padding(.horizontal(large ? _inline2 : FortalTokens.space3()))
      .borderRadius(.all(_innerCorner()))
      .label(
        .style(
          FortalTokens.text2.mix(),
        ).fontWeight(FortalTokens.fontWeightMedium()).color(ink),
      )
      .icon(.size(FortalTokens.space4()).color(ink))
      .onFocusVisible(.containerEffects(fortalFocusOutline()))
      .onDisabled(
        ButtonStyler()
            .containerEffects(.outline(.style(.none)))
            .wrap(.opacity(dimDisabled ? _disabledSegmentOpacity : 1)),
      );
}

/// A square segment, or with [trigger] the chevron segment: 6px narrower
/// than the group is tall, in secondary ink that turns to ink while the
/// menu is [open].
IconButtonStyler fortalButtonGroupIconStyle({
  FortalButtonGroupVariant variant = .outline,
  FortalButtonGroupSize size = .size2,
  bool trigger = false,
  bool open = false,
  bool dimDisabled = true,
}) {
  final ink = _segmentInk(variant);
  final muted = variant == .solid ? _inkMuted() : FortalTokens.gray11();

  return IconButtonStyler()
      .animate(_fade)
      .size(
        (trigger ? _triggerWidth(size) : _segmentExtent(size))(),
        _segmentExtent(size)(),
      )
      .borderRadius(.all(_innerCorner()))
      .icon(.size(FortalTokens.space4()).color(trigger && !open ? muted : ink))
      .onFocusVisible(.containerEffects(fortalFocusOutline()))
      .onDisabled(
        IconButtonStyler()
            .containerEffects(.outline(.style(.none)))
            .wrap(.opacity(dimDisabled ? _disabledSegmentOpacity : 1)),
      );
}

Color _segmentInk(FortalButtonGroupVariant variant) =>
    variant == .solid ? FortalTokens.gray1() : FortalTokens.gray12();

/// The highlight: the active segment's box, drawn 3px inside it.
class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.visible,
    required this.pressed,
    required this.variant,
  });

  final bool visible;
  final bool pressed;
  final FortalButtonGroupVariant variant;

  @override
  Widget build(BuildContext context) {
    final solid = variant == .solid;
    final fill = switch ((solid, pressed)) {
      (false, false) => FortalTokens.gray3.resolve(context),
      (false, true) => _surfacePressed(context),
      (true, false) => _ink(context, 0.13),
      (true, true) => _ink(context, 0.22),
    };
    final corner =
        FortalTokens.radius4OrFull.resolve(context) -
        Radius.circular(_inset + FortalTokens.borderWidth1.resolve(context));

    return RemixReducedMotionBuilder(
      builder: (context, reduceMotion) => AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: reduceMotion ? FortalMotion.instant : FortalMotion.fast,
        curve: FortalMotion.easeStandard,
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: fill),
            duration: reduceMotion
                ? Duration.zero
                : pressed
                ? FortalMotion.instant
                : FortalMotion.fast,
            curve: FortalMotion.easeStandard,
            builder: (context, color, _) => DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.all(corner),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A hairline on [child]'s start edge, 11px from the top and bottom (9px at
/// size 1), that fades out while the highlight sits beside it.
class _Divided extends StatelessWidget {
  const _Divided({
    super.key,
    required this.first,
    required this.quiet,
    required this.size,
    required this.color,
    required this.child,
  });

  final bool first;
  final bool quiet;
  final FortalButtonGroupSize size;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inset = size == .size2 ? _dividerInset2 : _dividerInset1;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (!first)
          PositionedDirectional(
            start: -_hairline / 2,
            top: inset,
            bottom: inset,
            width: _hairline,
            child: IgnorePointer(
              child: RemixReducedMotionBuilder(
                builder: (context, reduceMotion) => AnimatedOpacity(
                  opacity: quiet ? 0 : 1,
                  duration: reduceMotion ? Duration.zero : FortalMotion.fast,
                  curve: FortalMotion.easeStandard,
                  child: ColoredBox(color: color),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

const _inset = 3.0;
const _hairline = 1.0;
const _dividerInset2 = 11.0;
const _dividerInset1 = 9.0;
const _inline2 = 14.0;
const _phaseGap1 = 6.0;
const _pressedScale = 0.97;
const _iconPressedScale = 0.9;
const _disabledGroupOpacity = 0.52;
const _disabledSegmentOpacity = 0.4;
const _menuGap = 6.0;
const _menuMinWidth = 208.0;
const _viewportInset = 12.0;

/// Content dips over 100ms and springs back over 440ms.
const _pressIn = FortalVisualTiming.all(FortalTiming.instant);
const _pressOut = FortalVisualTiming.all(
  FortalSpringTiming(FortalMotion.springCss),
);

final _fade = AnimationConfig.curve(
  duration: FortalMotion.fast,
  curve: FortalMotion.easeStandard,
);

/// A segment is as tall as the group inside its 1px border.
ContextToken<double> _segmentExtent(FortalButtonGroupSize size) =>
    ContextToken<double>(
      (context) =>
          (size == .size2
              ? FortalTokens.controlHeight2.resolve(context)
              : FortalTokens.controlHeight1.resolve(context)) -
          2 * FortalTokens.borderWidth1.resolve(context),
    );

/// The chevron segment is 6px narrower than the group is tall.
ContextToken<double> _triggerWidth(FortalButtonGroupSize size) =>
    ContextToken<double>(
      (context) =>
          (size == .size2
              ? FortalTokens.controlHeight2.resolve(context)
              : FortalTokens.controlHeight1.resolve(context)) -
          6,
    );

/// The control corner less the 1px border.
final _innerCorner = ContextToken<Radius>(
  (context) =>
      FortalTokens.radius4OrFull.resolve(context) -
      Radius.circular(FortalTokens.borderWidth1.resolve(context)),
);

Color _ink(BuildContext context, double towardPage) => mixOklabPremultiplied(
  FortalTokens.gray12.resolve(context),
  FortalTokens.gray1.resolve(context),
  towardPage,
);

final _inkMuted = ContextToken<Color>((context) => _ink(context, 0.72));

/// The muted surface mixed 30% toward the strong border.
Color _surfacePressed(BuildContext context) => mixOklabPremultiplied(
  FortalTokens.gray3.resolve(context),
  FortalTokens.gray8.resolve(context),
  0.3,
);

/// The frame and its dividers, or gray 10 under the theme's high contrast.
Color _frame(BuildContext context) =>
    (FortalTheme.maybeOf(context)?.highContrast ?? false)
    ? FortalTokens.gray10.resolve(context)
    : FortalTokens.gray7.resolve(context);
