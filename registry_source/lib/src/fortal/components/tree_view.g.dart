// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tree_view.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal tree view recipe: 36px rows in a `gray2` frame with a 1px
/// `gray7` edge and a 16px radius.
///
/// Each level indents a row by 18px. Rows rest with `gray11` labels and take
/// `gray12` and a `gray3` fill under the pointer. The selected row keeps a
/// `gray12` label over one `gray3` fill that glides between rows on the
/// morph spring. Chevrons and file icons are `gray10`; folder icons are
/// `gray11` and turn `gray12` when open or selected. A 1px `gray7` guide runs
/// beside rows below the first level. Opening a branch grows its rows on the
/// smooth spring while they fade in and slide 6px into place, 35ms apart;
/// closing one shrinks them as they fade and slide 4px out over 100ms. The
/// chevron turns on the snappy spring.
///
/// [highContrast], or the theme's switch, moves the frame edge to `gray8`,
/// the guides to `gray10`, and outlines the selection fill in `gray10`.
class FortalTreeView<T extends Object> extends StatelessWidget {
  const FortalTreeView({
    super.key,
    this.highContrast = false,
    this.style = const TreeViewStyler.create(),
    required this.nodes,
    required this.semanticLabel,
    this.expanded = const {},
    this.onExpandedChanged,
    this.selected,
    this.onSelected,
    this.enabled = true,
  });

  final bool highContrast;

  final TreeViewStyler style;

  final List<RemixTreeNode<T>> nodes;

  final String semanticLabel;

  final Set<T> expanded;

  final ValueChanged<Set<T>>? onExpandedChanged;

  final T? selected;

  final ValueChanged<T>? onSelected;

  final bool enabled;

  @override
  Widget build(BuildContext _) {
    return RemixTreeView<T>(
      style: fortalTreeViewStyle(highContrast: highContrast, style: style),
      nodes: nodes,
      semanticLabel: semanticLabel,
      expanded: expanded,
      onExpandedChanged: onExpandedChanged,
      selected: selected,
      onSelected: onSelected,
      enabled: enabled,
    );
  }
}
