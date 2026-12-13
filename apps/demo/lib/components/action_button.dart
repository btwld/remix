import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Action Button Component', type: FortalActionButton)
Widget buildActionButtonUseCase(BuildContext context) => Center(
  child: _ActionButtonStory(
    label: context.knobs.string(label: 'label', initialValue: 'Save draft'),
    fail: context.knobs.boolean(label: 'Fail the action'),
    enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
    highContrast: context.knobs.boolean(label: 'highContrast'),
  ),
);

class _ActionButtonStory extends StatefulWidget {
  const _ActionButtonStory({
    required this.label,
    required this.fail,
    required this.enabled,
    required this.highContrast,
  });

  final String label;
  final bool fail;
  final bool enabled;
  final bool highContrast;

  @override
  State<_ActionButtonStory> createState() => _ActionButtonStoryState();
}

class _ActionButtonStoryState extends State<_ActionButtonStory> {
  var _status = 'Not saved yet';
  var _saves = 0;

  Future<void> _save() async {
    final fail = widget.fail;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    if (fail) throw StateError('offline');
    setState(() {
      _saves += 1;
      _status = _saves == 1 ? 'Saved once' : 'Saved $_saves times';
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      FortalActionButton(
        label: widget.label,
        onAction: _save,
        onActionError: (error, stackTrace) =>
            setState(() => _status = 'Could not save, you are offline'),
        enabled: widget.enabled,
        highContrast: widget.highContrast,
      ),
      FortalText(
        _status,
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}
