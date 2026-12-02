import 'package:flutter/widgets.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Time Picker Component', type: FortalTimePicker)
Widget buildTimePickerUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: 280,
    child: _TimePickerStory(
      format: context.knobs.object.dropdown(
        label: 'format',
        options: FortalTimeFormat.values,
        labelBuilder: (format) => format.name,
      ),
      minuteStep: context.knobs.object.dropdown(
        label: 'minuteStep',
        options: const [15, 30, 10, 5, 1],
      ),
      enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
      highContrast: context.knobs.boolean(label: 'highContrast'),
    ),
  ),
);

const _meetingMinutes = 45;

class _TimePickerStory extends StatefulWidget {
  const _TimePickerStory({
    required this.format,
    required this.minuteStep,
    required this.enabled,
    required this.highContrast,
  });

  final FortalTimeFormat format;
  final int minuteStep;
  final bool enabled;
  final bool highContrast;

  @override
  State<_TimePickerStory> createState() => _TimePickerStoryState();
}

class _TimePickerStoryState extends State<_TimePickerStory> {
  FortalTime? _start;

  @override
  Widget build(BuildContext context) {
    final start = _start;
    final String description;
    if (start == null) {
      description = 'Meetings last $_meetingMinutes minutes';
    } else {
      final end =
          (start.hour * 60 + start.minute + _meetingMinutes) % (24 * 60);
      description =
          'Ends at ${FortalTime(end ~/ 60, end % 60).format(widget.format)}';
    }

    return FortalTimePicker(
      label: 'Start time',
      value: start,
      onChanged: (time) => setState(() => _start = time),
      description: description,
      minuteStep: widget.minuteStep,
      format: widget.format,
      enabled: widget.enabled,
      highContrast: widget.highContrast,
    );
  }
}
