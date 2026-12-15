import 'package:demo/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Menu Component', type: RemixMenu)
Widget buildMenuUseCase(BuildContext context) {
  final variant = context.knobs.object.dropdown(
    label: 'Variant',
    options: FortalMenuVariant.values,
    initialOption: FortalMenuVariant.solid,
    labelBuilder: (value) => value.name,
  );

  final size = context.knobs.object.dropdown(
    label: 'Size',
    options: FortalMenuSize.values,
    initialOption: FortalMenuSize.size2,
    labelBuilder: (value) => value.name,
  );

  return _MenuExample(variant: variant, size: size);
}

class _MenuExample extends StatefulWidget {
  const _MenuExample({required this.variant, required this.size});

  final FortalMenuVariant variant;
  final FortalMenuSize size;

  @override
  State<_MenuExample> createState() => _MenuExampleState();
}

class _MenuExampleState extends State<_MenuExample> {
  String _selected = 'Newest first';

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        FortalMenu<String>(
          positioning: const OverlayPositionConfig(
            side: .bottom,
            alignment: .center,
          ),
          trigger: const RemixMenuTrigger(label: 'Sort by'),
          variant: widget.variant,
          size: widget.size,
          items: [
            for (final order in ['Newest first', 'Oldest first', 'Name'])
              RemixMenuItem(label: order, value: order),
          ],
          onSelected: (value) => setState(() => _selected = value),
        ),
        FortalText('Sorted by: $_selected'),
      ],
    ),
  );
}
