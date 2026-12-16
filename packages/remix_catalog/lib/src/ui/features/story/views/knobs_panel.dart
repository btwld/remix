import 'package:flutter/widgets.dart';

import '../../../../domain/models/catalog_story.dart';
import '../../../../domain/models/knobs.dart';
import '../../../core/shell_controls.dart';
import '../../../core/shell_style.dart';

/// Called with a knob's new query value; null puts it back to its initial
/// value.
typedef KnobChanged = void Function(String name, String? value);

/// The properties panel of one story: a header, then a Parameters section
/// with one control per declared knob.
///
/// It learns the knobs by calling the story's build function itself and
/// throwing the widget away. That only creates widget configuration, so it
/// is cheap, and it means the panel never waits for the canvas.
class KnobsPanel extends StatelessWidget {
  const KnobsPanel({
    super.key,
    required this.story,
    required this.values,
    required this.onChanged,
    this.trailing,
  });

  final CatalogStory story;

  /// The story's knob values in URL form.
  final Map<String, String> values;

  final KnobChanged onChanged;

  /// Shown after the parameters, such as the Preview section.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final knobs = KnobRecorder(values);
    Object? failure;
    try {
      story.build(context, knobs);
    } on Object catch (error) {
      // The build function ran outside the canvas, without the design
      // system's theme. A story that reads it there fails here only.
      failure = error;
    }

    return ListView(
      padding: .zero,
      children: [
        const SizedBox(
          height: 24,
          child: Text('Properties', style: ShellText.title),
        ),
        const SizedBox(height: 12),
        ShellSection(
          label: 'Parameters',
          children: [
            if (failure != null)
              Text(
                'Could not list the knobs: $failure\n'
                'Read the theme or other context inside a widget, not '
                'directly in the story\'s build function.',
                style: ShellText.body.copyWith(color: ShellColors.muted),
              )
            else if (knobs.definitions.isEmpty)
              Text(
                'This story has no knobs.',
                style: ShellText.body.copyWith(color: ShellColors.muted),
              ),
            if (failure == null)
              for (final definition in knobs.definitions)
                KeyedSubtree(
                  key: ValueKey('knob:${definition.name}'),
                  child: _field(knobs, definition),
                ),
          ],
        ),
        ?trailing,
      ],
    );
  }

  Widget _field(KnobRecorder knobs, KnobDefinition<Object> definition) =>
      switch (definition) {
        ToggleKnob() => ShellInlineField(
          title: definition.label,
          child: ShellSwitch(
            value: knobs.read(definition),
            semanticLabel: definition.label,
            onChanged: (value) => _set(definition, value),
          ),
        ),
        TextKnob() => ShellField(
          title: definition.label,
          child: ShellTextInput(
            value: knobs.read(definition),
            semanticLabel: definition.label,
            onChanged: (value) => _set(definition, value),
          ),
        ),
        ChoiceKnob() => ShellField(
          title: definition.label,
          child: _choice(knobs, definition),
        ),
        NumberKnob() => ShellField(
          title: definition.label,
          child: ShellDial(
            value: knobs.read(definition),
            min: definition.min,
            max: definition.max,
            step: (definition.max - definition.min) / 100,
            semanticLabel: definition.label,
            format: definition.encode,
            onChanged: (value) => _set(definition, value),
          ),
        ),
      };

  Widget _choice<T extends Object>(
    KnobRecorder knobs,
    ChoiceKnob<T> definition,
  ) => ShellChoice<T>(
    values: definition.values,
    selected: knobs.read(definition),
    labelOf: definition.labelOf,
    semanticLabel: definition.label,
    onSelected: (value) => _set(definition, value),
  );

  void _set<T extends Object>(KnobDefinition<T> definition, T value) =>
      onChanged(definition.name, definition.queryValue(value));
}
