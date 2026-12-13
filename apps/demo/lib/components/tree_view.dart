import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Tree View Component', type: RemixTreeView)
Widget buildTreeViewUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: 300,
    child: _TreeViewStory(
      enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
      highContrast: context.knobs.boolean(label: 'highContrast'),
    ),
  ),
);

RemixTreeNode<String> _folder(
  String path,
  List<RemixTreeNode<String>> children,
) => RemixTreeNode(
  value: path,
  label: path.split('/').last,
  icon: Icons.folder_outlined,
  children: children,
);

RemixTreeNode<String> _file(String path) => RemixTreeNode(
  value: path,
  label: path.split('/').last,
  icon: Icons.description_outlined,
);

final _nodes = [
  _folder('lib', [
    _folder('lib/screens', [
      _file('lib/screens/home.dart'),
      _file('lib/screens/settings.dart'),
    ]),
    _folder('lib/widgets', [
      _file('lib/widgets/avatar.dart'),
      _file('lib/widgets/order_card.dart'),
    ]),
    _file('lib/main.dart'),
  ]),
  _folder('test', [_file('test/home_test.dart')]),
  _file('pubspec.yaml'),
  _file('README.md'),
];

class _TreeViewStory extends StatefulWidget {
  const _TreeViewStory({required this.enabled, required this.highContrast});

  final bool enabled;
  final bool highContrast;

  @override
  State<_TreeViewStory> createState() => _TreeViewStoryState();
}

class _TreeViewStoryState extends State<_TreeViewStory> {
  var _expanded = const {'lib'};
  var _selected = 'lib/main.dart';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      FortalTreeView<String>(
        semanticLabel: 'Project files',
        nodes: _nodes,
        expanded: _expanded,
        onExpandedChanged: (next) => setState(() => _expanded = next),
        selected: _selected,
        onSelected: (value) => setState(() => _selected = value),
        enabled: widget.enabled,
        highContrast: widget.highContrast,
      ),
      FortalText(
        _selected,
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}
