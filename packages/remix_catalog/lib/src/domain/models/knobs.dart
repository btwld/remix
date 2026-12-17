import 'preview_settings.dart';

/// What a story's build function uses to read knob values.
///
/// Each call declares a knob (shown in the knobs panel) and returns its
/// current value. The first build after a knob appears returns `initial`.
///
/// ```dart
/// build: (context, knobs) => VanillaButton(
///   label: knobs.text('label', 'Button'),
///   variant: knobs.choice('variant', VanillaButtonVariant.values),
///   loading: knobs.toggle('loading'),
///   onPressed: () {},
/// ),
/// ```
abstract interface class Knobs {
  /// A text field. [initial] defaults to [name] in sentence case
  /// (`label` → `Label`).
  String text(String name, [String? initial]);

  /// A switch.
  bool toggle(String name, {bool initial = false});

  /// One of [values]. [initial] defaults to the first value. Enum values are
  /// labelled with their `name`; pass [labelOf] for anything else.
  T choice<T extends Object>(
    String name,
    List<T> values, {
    T? initial,
    String Function(T value)? labelOf,
  });

  /// A number between [min] and [max].
  double number(
    String name, {
    double initial = 0,
    double min = 0,
    double max = 100,
  });
}

/// One declared knob: its name, its type and how its value maps to the URL.
sealed class KnobDefinition<T extends Object> {
  const KnobDefinition(this.name, this.initial);

  /// Key in the knob values and in the URL query.
  final String name;

  /// Value before anyone changes it.
  final T initial;

  /// Label for the knobs panel.
  String get label => sentenceCase(name);

  /// The URL form of [value].
  String encode(T value);

  /// Reads a URL value; null when [raw] is not a valid value of this knob.
  T? decode(String raw);

  /// The query value for [value]: null for the initial value, which stays
  /// out of the URL.
  String? queryValue(T value) => value == initial ? null : encode(value);
}

/// A text knob.
final class TextKnob extends KnobDefinition<String> {
  const TextKnob(super.name, super.initial);

  @override
  String encode(String value) => value;

  @override
  String decode(String raw) => raw;
}

/// A switch knob.
final class ToggleKnob extends KnobDefinition<bool> {
  const ToggleKnob(super.name, super.initial);

  @override
  String encode(bool value) => '$value';

  @override
  bool? decode(String raw) => switch (raw) {
    'true' => true,
    'false' => false,
    _ => null,
  };
}

/// A knob that picks one of [values].
final class ChoiceKnob<T extends Object> extends KnobDefinition<T> {
  ChoiceKnob(super.name, this.values, super.initial, this.labelOf);

  /// Every value, in panel order.
  final List<T> values;

  /// Label of a value in the panel and in the URL.
  final String Function(T value) labelOf;

  @override
  String encode(T value) => labelOf(value);

  @override
  T? decode(String raw) {
    for (final value in values) {
      if (labelOf(value) == raw) return value;
    }

    return null;
  }
}

/// A number knob between [min] and [max].
final class NumberKnob extends KnobDefinition<double> {
  const NumberKnob(super.name, super.initial, this.min, this.max);

  final double min;
  final double max;

  @override
  String encode(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  @override
  double? decode(String raw) =>
      double.tryParse(raw)?.clamp(min, max).toDouble();
}

/// `label` → `Label`, `isLoading` → `Is loading`, `max_lines` → `Max lines`.
String sentenceCase(String name) {
  final words = name
      .replaceAllMapped(RegExp('([a-z0-9])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .replaceAll(RegExp('[_-]+'), ' ')
      .trim()
      .toLowerCase();
  if (words.isEmpty) return name;

  return words[0].toUpperCase() + words.substring(1);
}

/// The [Knobs] handed to one call of a story's build function.
///
/// It reads each value from a query and records which knobs were declared.
/// The canvas uses it to build the story; the knobs panel calls the same
/// build function with one to learn which controls to show.
class KnobRecorder implements Knobs {
  /// Reads values from [query], the story's knob values in URL form.
  KnobRecorder(Map<String, String> query) : _query = query;

  final Map<String, String> _query;
  final Map<String, KnobDefinition<Object>> _declared = {};

  /// The knobs declared so far, in call order.
  List<KnobDefinition<Object>> get definitions =>
      List.unmodifiable(_declared.values);

  /// The current value of [definition]: the query's value when it is valid,
  /// else the initial value.
  T read<T extends Object>(KnobDefinition<T> definition) {
    final raw = _query[definition.name];

    return (raw == null ? null : definition.decode(raw)) ?? definition.initial;
  }

  T _declare<T extends Object>(KnobDefinition<T> definition) {
    if (PreviewSettings.reservedKeys.contains(definition.name)) {
      throw ArgumentError.value(
        definition.name,
        'name',
        'is used by the preview settings; pick another knob name',
      );
    }
    final existing = _declared.putIfAbsent(definition.name, () => definition);
    assert(
      existing.runtimeType == definition.runtimeType,
      'Knob "${definition.name}" is declared twice as different kinds.',
    );

    return read(definition);
  }

  @override
  String text(String name, [String? initial]) =>
      _declare(TextKnob(name, initial ?? sentenceCase(name)));

  @override
  bool toggle(String name, {bool initial = false}) =>
      _declare(ToggleKnob(name, initial));

  @override
  T choice<T extends Object>(
    String name,
    List<T> values, {
    T? initial,
    String Function(T value)? labelOf,
  }) {
    if (values.isEmpty) {
      throw ArgumentError.value(values, 'values', 'must not be empty');
    }
    if (initial != null && !values.contains(initial)) {
      throw ArgumentError.value(initial, 'initial', 'is not one of values');
    }

    return _declare(
      ChoiceKnob<T>(
        name,
        List.unmodifiable(values),
        initial ?? values.first,
        labelOf ?? _defaultLabel,
      ),
    );
  }

  @override
  double number(
    String name, {
    double initial = 0,
    double min = 0,
    double max = 100,
  }) {
    if (min > max || initial < min || initial > max) {
      throw ArgumentError(
        'Knob "$name" needs min <= initial <= max, got $min, $initial, $max.',
      );
    }

    return _declare(NumberKnob(name, initial, min, max));
  }
}

String _defaultLabel(Object value) => value is Enum ? value.name : '$value';
