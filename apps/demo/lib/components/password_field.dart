import 'package:flutter/widgets.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _minLength = 12;

@widgetbook.UseCase(name: 'Password Field Component', type: FortalPasswordField)
Widget buildPasswordFieldUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: 320,
    child: _PasswordFieldStory(
      enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
      readOnly: context.knobs.boolean(label: 'readOnly'),
    ),
  ),
);

class _PasswordFieldStory extends StatefulWidget {
  const _PasswordFieldStory({required this.enabled, required this.readOnly});

  final bool enabled;
  final bool readOnly;

  @override
  State<_PasswordFieldStory> createState() => _PasswordFieldStoryState();
}

class _PasswordFieldStoryState extends State<_PasswordFieldStory> {
  var _length = 0;
  var _submitted = false;

  @override
  Widget build(BuildContext context) {
    final short = _length < _minLength;
    final remaining = _minLength - _length;

    return FortalPasswordField(
      label: 'New password',
      hintText: 'At least $_minLength characters',
      helperText: short
          ? '$remaining more character${remaining == 1 ? '' : 's'} needed'
          : 'Long enough',
      error: _submitted && short,
      errorText: _submitted && short
          ? 'Use at least $_minLength characters'
          : null,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofillHints: const [AutofillHints.newPassword],
      onChanged: (value) => setState(() {
        _length = value.characters.length;
        _submitted = false;
      }),
      onSubmitted: (_) => setState(() => _submitted = true),
    );
  }
}
