import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_catalog/remix_catalog.dart';

import '../ui/ui.dart';

final selectStory = CatalogStory(
  id: 'select',
  name: 'Select',
  build: (context, knobs) => _SelectDemo(
    placeholder: knobs.text('placeholder', 'Pick a fruit'),
    enabled: knobs.toggle('enabled', initial: true),
  ),
);

/// A select with sample items. It keeps its own selection, because the
/// chosen value is the user's input, not a knob.
class _SelectDemo extends StatefulWidget {
  const _SelectDemo({required this.placeholder, required this.enabled});

  final String placeholder;
  final bool enabled;

  @override
  State<_SelectDemo> createState() => _SelectDemoState();
}

class _SelectDemoState extends State<_SelectDemo> {
  String? _value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: VanillaSelect<String>(
        trigger: RemixSelectTrigger(placeholder: widget.placeholder),
        items: const [
          RemixSelectItem(value: 'apple', label: 'Apple'),
          RemixSelectItem(value: 'pear', label: 'Pear'),
          RemixSelectItem(value: 'plum', label: 'Plum'),
        ],
        selectedValue: _value,
        enabled: widget.enabled,
        onChanged: (value) => setState(() => _value = value),
      ),
    );
  }
}
