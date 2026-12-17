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

/// A section of the properties panel with a top rule and an all-caps label.
class ShellSection extends StatelessWidget {
  const ShellSection({super.key, required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .only(top: 16, bottom: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: ShellColors.border)),
      ),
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
