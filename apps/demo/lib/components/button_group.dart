import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Button Group Component', type: FortalButtonGroup)
Widget buildButtonGroupUseCase(BuildContext context) => Center(
  child: _ButtonGroupStory(
    variant: context.knobs.object.dropdown(
      label: 'variant',
      options: FortalButtonGroupVariant.values,
      labelBuilder: (variant) => variant.name,
    ),
    size: context.knobs.object.dropdown(
      label: 'size',
      options: FortalButtonGroupSize.values,
      labelBuilder: (size) => size.name,
      initialOption: FortalButtonGroupSize.size2,
    ),
    enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
    rebaseFirst: context.knobs.boolean(label: 'Rebase first'),
  ),
);

@widgetbook.UseCase(name: 'Catalog', type: FortalButtonGroup)
Widget buildButtonGroupCatalogUseCase(BuildContext context) => CatalogMatrix(
  cellWidth: 280,
  columns: labelsOf(FortalButtonGroupSize.values),
  rows: labelsOf(FortalButtonGroupVariant.values),
  cell: (row, column) => FortalButtonGroup<String>(
    variant: FortalButtonGroupVariant.values[row],
    size: FortalButtonGroupSize.values[column],
    items: [
      FortalButtonGroupItem(label: 'Merge', onPressed: () {}),
      FortalButtonGroupItem(label: 'Rebase', onPressed: () {}),
      FortalButtonGroupItem(
        icon: Icons.refresh,
        semanticLabel: 'Update branch',
        onPressed: () {},
      ),
    ],
    menuItems: const [RemixMenuItem(value: 'squash', label: 'Squash')],
    onMenuSelected: (_) {},
  ),
);

class _ButtonGroupStory extends StatefulWidget {
  const _ButtonGroupStory({
    required this.variant,
    required this.size,
    required this.enabled,
    required this.rebaseFirst,
  });

  final FortalButtonGroupVariant variant;
  final FortalButtonGroupSize size;
  final bool enabled;
  final bool rebaseFirst;

  @override
  State<_ButtonGroupStory> createState() => _ButtonGroupStoryState();
}

class _ButtonGroupStoryState extends State<_ButtonGroupStory> {
  var _last = 'No action yet';

  void _run(String action) => setState(() => _last = action);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      FortalButtonGroup<String>(
        variant: widget.variant,
        size: widget.size,
        enabled: widget.enabled,
        items: [
          ..._actions,
          FortalButtonGroupItem(
            icon: Icons.refresh,
            semanticLabel: 'Update branch',
            onPressed: () => _run('Branch updated'),
          ),
        ],
        menuItems: const [
          RemixMenuItem(
            value: 'Squashed and merged',
            label: 'Squash and merge',
          ),
          RemixMenuItem(value: 'Converted to draft', label: 'Convert to draft'),
        ],
        onMenuSelected: _run,
      ),
      FortalText(
        _last,
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );

  Iterable<FortalButtonGroupItem> get _actions {
    final actions = [
      FortalButtonGroupItem(
        key: const ValueKey('merge'),
        label: 'Merge',
        icon: Icons.merge,
        onPressed: () => _run('Merged into main'),
      ),
      FortalButtonGroupItem(
        key: const ValueKey('rebase'),
        label: 'Rebase',
        onPressed: () => _run('Rebased onto main'),
      ),
    ];

    return widget.rebaseFirst ? actions.reversed : actions;
  }
}
