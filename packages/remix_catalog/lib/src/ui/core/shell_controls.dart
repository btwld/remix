import 'package:flutter/widgets.dart';
import 'package:naked_ui/naked_ui.dart';

import 'shell_style.dart';

/// A row in the story tree.
class ShellNavItem extends StatelessWidget {
  const ShellNavItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return NakedButton(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, state, _) => Container(
        height: 32,
        padding: const .symmetric(horizontal: 12),
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: selected
              ? ShellColors.selected
              : state.isHovered
              ? ShellColors.hover
              : null,
          border: state.isFocused
              ? focusRing(true)
              : selected
              ? Border.all(color: ShellColors.border)
              : null,
          borderRadius: .circular(10),
        ),
        child: Text(
          label,
          style: ShellText.nav,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Pick one of [values] as a row of pills that wraps.
class ShellChoice<T> extends StatelessWidget {
  const ShellChoice({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.semanticLabel,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return NakedToggleGroup<T>(
      selectedValue: selected,
      semanticLabel: semanticLabel,
      onChanged: (value) {
        if (value is T) onSelected(value);
      },
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (final value in values)
            NakedToggleOption<T>(
              value: value,
              builder: (context, state, _) => _Pill(
                label: labelOf(value),
                selected: value == selected,
                hovered: state.isHovered,
                focused: state.isFocused,
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.hovered,
    required this.focused,
  });

  final String label;
  final bool selected;
  final bool hovered;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    // No alignment: inside a Wrap that would stretch each pill to the full
    // row. 8 + 16 + 8 gives the 32px height of the design.
    return Container(
      padding: const .symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? ShellColors.pillSelected
            : hovered
            ? ShellColors.input
            : null,
        border: focusRing(focused),
        borderRadius: .circular(16),
      ),
      child: Text(
        label,
        style: ShellText.fieldTitle.copyWith(
          color: selected ? ShellColors.text : ShellColors.secondary,
        ),
      ),
    );
  }
}

/// An on/off switch, 36 × 20.
class ShellSwitch extends StatelessWidget {
  const ShellSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return NakedToggle(
      value: value,
      asSwitch: true,
      semanticLabel: semanticLabel,
      onChanged: onChanged,
      builder: (context, state, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 36,
        height: 20,
        padding: const .all(2),
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: value ? ShellColors.text : ShellColors.track,
          border: focusRing(state.isFocused),
          borderRadius: .circular(10),
        ),
        child: Container(
          width: 20,
          height: 16,
          decoration: BoxDecoration(
            color: ShellColors.background,
            borderRadius: .circular(8),
          ),
        ),
      ),
    );
  }
}

/// A one-line text input, 32 high.
///
/// Owns its controller. A new [value] from outside (a link, Back)
/// replaces the text unless it already matches.
class ShellTextInput extends StatefulWidget {
  const ShellTextInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.trailing,
    this.focusNode,
    this.pill = false,
    this.semanticLabel,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? placeholder;
  final Widget? trailing;
  final FocusNode? focusNode;

  /// Fully rounded, like the search field; otherwise 8px corners.
  final bool pill;
  final String? semanticLabel;

  @override
  State<ShellTextInput> createState() => _ShellTextInputState();
}

class _ShellTextInputState extends State<ShellTextInput> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(ShellTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NakedTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      onChanged: widget.onChanged,
      style: ShellText.body,
      cursorColor: ShellColors.text,
      semanticLabel: widget.semanticLabel,
      builder: (context, state, editableText) => Container(
        height: 32,
        padding: const .symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: widget.pill ? ShellColors.surface : ShellColors.input,
          border: state.isFocused
              ? focusRing(true)
              : widget.pill
              ? Border.all(color: ShellColors.border)
              : null,
          borderRadius: .circular(widget.pill ? 16 : 8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  if (!state.hasText && widget.placeholder != null)
                    Text(
                      widget.placeholder!,
                      style: ShellText.body.copyWith(color: ShellColors.muted),
                      maxLines: 1,
                    ),
                  editableText,
                ],
              ),
            ),
            if (widget.trailing case final trailing?) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
      ),
    );
  }
}

/// A titled field in the properties panel.
class ShellField extends StatelessWidget {
  const ShellField({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Text(title, style: ShellText.fieldTitle),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

/// A titled row with a control on the end, such as a switch.
class ShellInlineField extends StatelessWidget {
  const ShellInlineField({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          Expanded(child: Text(title, style: ShellText.fieldTitle)),
          child,
        ],
      ),
    );
  }
}

/// A section of the properties panel with an all-caps label, and a top
/// rule when [divided].
class ShellSection extends StatelessWidget {
  const ShellSection({
    super.key,
    required this.label,
    required this.children,
    this.divided = true,
  });

  final String label;
  final List<Widget> children;

  /// Draws a rule above the section; off for the first one in a panel.
  final bool divided;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .only(top: divided ? 16 : 0, bottom: 20),
      decoration: divided
          ? const BoxDecoration(
              border: Border(top: BorderSide(color: ShellColors.border)),
            )
          : null,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Text(label.toUpperCase(), style: ShellText.groupLabel),
          for (final child in children) ...[const SizedBox(height: 16), child],
        ],
      ),
    );
  }
}

/// A 32px dial: drag or use the arrow keys to pick a number between [min]
/// and [max]. Shows [label] on the start side and the value on the end.
class ShellDial extends StatelessWidget {
  const ShellDial({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.label,
    this.format,
    this.semanticLabel,
  });

  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;
  final String? label;
  final String Function(double value)? format;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final text = format?.call(value) ?? '$value';

    return NakedSlider(
      values: [value],
      min: min,
      max: max,
      step: step,
      semanticLabels: semanticLabel == null ? null : [semanticLabel!],
      onChanged: (values) => onChanged(values.single),
      builder: (context, state, _) => Container(
        height: 32,
        decoration: BoxDecoration(
          color: ShellColors.input,
          border: focusRing(state.focusedThumbIndex != null),
          borderRadius: .circular(8),
        ),
        clipBehavior: .antiAlias,
        child: Stack(
          alignment: AlignmentDirectional.center,
          children: [
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: state.percentageAt(0).clamp(0, 1),
                child: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  color: ShellColors.track,
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Container(
                    width: 1,
                    height: 14,
                    color: ShellColors.secondary,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const .symmetric(horizontal: 12),
              child: Row(
                children: [
                  if (label case final label?)
                    Text(
                      label,
                      style: ShellText.body.copyWith(
                        color: ShellColors.secondary,
                      ),
                    ),
                  const Spacer(),
                  Text(text, style: ShellText.body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tab of [ShellTabBar]: an icon and a label.
class ShellTab<T> {
  const ShellTab({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final ShellIcon icon;
}

/// A row of equal-width tabs in a rounded track, such as Preview,
/// Inspector and Motion.
class ShellTabBar<T> extends StatelessWidget {
  const ShellTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.semanticLabel,
  });

  final List<ShellTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onSelected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(4),
      decoration: BoxDecoration(
        color: ShellColors.surface,
        border: .all(color: ShellColors.border),
        borderRadius: .circular(25),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            offset: Offset(0, 4),
            blurRadius: 10,
            spreadRadius: -2,
          ),
        ],
      ),
      child: NakedToggleGroup<T>(
        selectedValue: selected,
        semanticLabel: semanticLabel,
        onChanged: (value) {
          if (value is T) onSelected(value);
        },
        child: Row(
          spacing: 4,
          children: [
            for (final tab in tabs)
              Expanded(
                child: NakedToggleOption<T>(
                  value: tab.value,
                  builder: (context, state, _) => _TabButton(
                    tab: tab,
                    selected: tab.value == selected,
                    hovered: state.isHovered,
                    focused: state.isFocused,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabButton<T> extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.hovered,
    required this.focused,
  });

  final ShellTab<T> tab;
  final bool selected;
  final bool hovered;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final color = selected ? ShellColors.text : ShellColors.secondary;

    return Container(
      height: 32,
      padding: const .symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: selected
            ? ShellColors.pillSelected
            : hovered
            ? ShellColors.hover
            : null,
        border: focusRing(focused),
        borderRadius: .circular(16),
        boxShadow: selected
            ? const [
                BoxShadow(
                  color: Color(0x080F172A),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: .center,
        spacing: 8,
        children: [
          CustomPaint(
            size: const Size.square(16),
            painter: _IconPainter(tab.icon, color),
          ),
          Flexible(
            child: Text(
              tab.label,
              style: ShellText.tab.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// The shell's line icons, drawn in a 16px box with a 1.5px stroke.
enum ShellIcon {
  /// Two slider tracks with knobs.
  sliders,

  /// A pair of curly braces.
  braces,

  /// An ease-in-out curve.
  easing,
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);

  final ShellIcon icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // The paths are on the 12px grid of the design, inset 2px in the 16px
    // box.
    canvas
      ..save()
      ..scale(size.width / 16)
      ..translate(2, 2);
    final path = switch (icon) {
      .sliders =>
        Path()
          ..moveTo(0, 2)
          ..lineTo(12, 2)
          ..moveTo(8, 0)
          ..lineTo(8, 4)
          ..moveTo(0, 10)
          ..lineTo(12, 10)
          ..moveTo(4, 8)
          ..lineTo(4, 12),
      .braces =>
        Path()
          ..addPath(_brace(), Offset.zero)
          ..addPath(
            _brace(),
            Offset.zero,
            matrix4:
                (Matrix4.identity()
                      ..translateByDouble(12, 0, 0, 1)
                      ..scaleByDouble(-1, 1, 1, 1))
                    .storage,
          ),
      .easing =>
        Path()
          ..moveTo(0, 12)
          ..cubicTo(6, 12, 6, 0, 12, 0),
    };
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  /// The left brace; the right one is its mirror image.
  static Path _brace() => Path()
    ..moveTo(3, 0)
    ..cubicTo(1.5, 0, 1.5, 1, 1.5, 2)
    ..lineTo(1.5, 4)
    ..cubicTo(1.5, 5, 0.5, 6, 0, 6)
    ..cubicTo(0.5, 6, 1.5, 7, 1.5, 8)
    ..lineTo(1.5, 10)
    ..cubicTo(1.5, 11, 1.5, 12, 3, 12);

  @override
  bool shouldRepaint(_IconPainter oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}
