import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _maxTags = 5;

@widgetbook.UseCase(name: 'Tag Input Component', type: RemixTagInput)
Widget buildTagInputUseCase(BuildContext context) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: _TagInputStory(
      enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
      readOnly: context.knobs.boolean(label: 'readOnly'),
      error: context.knobs.boolean(label: 'error'),
      highContrast: context.knobs.boolean(label: 'highContrast'),
    ),
  ),
);

class _TagInputStory extends StatefulWidget {
  const _TagInputStory({
    required this.enabled,
    required this.readOnly,
    required this.error,
    required this.highContrast,
  });

  final bool enabled;
  final bool readOnly;
  final bool error;
  final bool highContrast;

  @override
  State<_TagInputStory> createState() => _TagInputStoryState();
}

class _TagInputStoryState extends State<_TagInputStory> {
  var _tags = const ['flutter', 'design systems'];
  String? _duplicate;

  @override
  Widget build(BuildContext context) => FortalTagInput(
    value: _tags,
    onChanged: (next) => setState(() {
      _tags = next;
      _duplicate = null;
    }),
    onDuplicate: (index) => setState(() => _duplicate = _tags[index]),
    label: 'Topics',
    hintText: _tags.length < _maxTags ? 'Add a topic' : null,
    helperText: _duplicate != null
        ? '"$_duplicate" is already added'
        : '${_tags.length} of $_maxTags topics. Press Enter or type a comma.',
    maxTags: _maxTags,
    error: widget.error,
    enabled: widget.enabled,
    readOnly: widget.readOnly,
    highContrast: widget.highContrast,
  );
}
