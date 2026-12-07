import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

void main() {
  runApp(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) =>
          const Center(child: SizedBox(width: 280, child: TreeViewExample())),
    ),
  );
}

class TreeViewExample extends StatefulWidget {
  const TreeViewExample({super.key});

  @override
  State<TreeViewExample> createState() => _TreeViewExampleState();
}

class _TreeViewExampleState extends State<TreeViewExample> {
  Set<String> _expanded = {'lib'};
  String? _selected = 'lib/main.dart';

  static const _nodes = [
    RemixTreeNode(
      value: 'lib',
      label: 'lib',
      children: [
        RemixTreeNode(value: 'lib/main.dart', label: 'main.dart'),
        RemixTreeNode(value: 'lib/app.dart', label: 'app.dart'),
      ],
    ),
    RemixTreeNode(value: 'pubspec.yaml', label: 'pubspec.yaml'),
  ];

  @override
  Widget build(BuildContext context) {
    return RemixTreeView<String>(
      semanticLabel: 'Project files',
      nodes: _nodes,
      expanded: _expanded,
      onExpandedChanged: (next) => setState(() => _expanded = next),
      selected: _selected,
      onSelected: (value) => setState(() => _selected = value),
      style: TreeViewStyler()
          .indent(16)
          .item(
            TreeViewItemStyler()
                .container(BoxStyler().height(32).padding(.horizontal(8)))
                .spacing(6)
                .disclosure(IconStyler().size(12))
                .onHovered(
                  TreeViewItemStyler().container(
                    BoxStyler().color(const Color(0xFFF2F2F2)),
                  ),
                ),
          )
          .selection(
            BoxStyler()
                .color(const Color(0xFFE6E6E6))
                .borderRadius(.circular(6)),
          ),
    );
  }
}
