import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Split Button Component', type: FortalSplitButton)
Widget buildSplitButtonUseCase(BuildContext context) => Center(
  child: _SplitButtonStory(
    variant: context.knobs.object.dropdown(
      label: 'variant',
      options: FortalSplitButtonVariant.values,
      labelBuilder: (variant) => variant.name,
    ),
    enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
  ),
);

@widgetbook.UseCase(name: 'Catalog', type: FortalSplitButton)
Widget buildSplitButtonCatalogUseCase(BuildContext context) => CatalogMatrix(
  cellWidth: 220,
  columns: const ['label', 'with icon', 'disabled'],
  rows: labelsOf(FortalSplitButtonVariant.values),
  cell: (row, column) => FortalSplitButton<String>(
    variant: FortalSplitButtonVariant.values[row],
    label: 'Deploy',
    icon: column == 1 ? Icons.rocket_launch_outlined : null,
    enabled: column != 2,
    onPressed: () {},
    items: const [RemixMenuItem(value: 'preview', label: 'Deploy preview')],
    onSelected: (_) {},
  ),
);

enum _Target {
  production('Deploy', 'Deployed to production'),
  staging('Deploy to staging', 'Deployed to staging'),
  preview('Deploy preview', 'Preview is live');

  const _Target(this.label, this.done);

  final String label;
  final String done;
}

class _SplitButtonStory extends StatefulWidget {
  const _SplitButtonStory({required this.variant, required this.enabled});

  final FortalSplitButtonVariant variant;
  final bool enabled;

  @override
  State<_SplitButtonStory> createState() => _SplitButtonStoryState();
}

class _SplitButtonStoryState extends State<_SplitButtonStory> {
  var _target = _Target.production;
  var _status = 'Last deploy 2 hours ago';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      FortalSplitButton<Object>(
        variant: widget.variant,
        label: _target.label,
        icon: Icons.rocket_launch_outlined,
        enabled: widget.enabled,
        onPressed: () => setState(() => _status = _target.done),
        items: [
          for (final target in _Target.values)
            if (target != _target)
              RemixMenuItem(value: target, label: target.label),
          const RemixMenuDivider(),
          RemixMenuItem(
            value: 'rollback',
            label: 'Roll back',
            style: fortalMenuItemStyle(destructive: true),
          ),
        ],
        // Picking a target makes it the main action, as a remembered default.
        onSelected: (value) => setState(() {
          if (value is _Target) {
            _target = value;
            _status = value.done;
          } else {
            _status = 'Rolled back to the previous release';
          }
        }),
      ),
      FortalText(
        _status,
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}
