part of 'tree_view.dart';

/// One node of a [RemixTreeView].
@immutable
class RemixTreeNode<T extends Object> {
  /// Creates a node. Leave [children] empty for a leaf.
  const RemixTreeNode({
    required this.value,
    required this.label,
    this.icon,
    this.children = const [],
    this.enabled = true,
    this.semanticLabel,
  });

  /// Unique in the tree, with stable equality and hash code across updates.
  final T value;

  /// The visible text of the row.
  final String label;

  /// The row icon. When null, the item style's icon is used.
  final IconData? icon;

  /// The child nodes in visual and keyboard order.
  final List<RemixTreeNode<T>> children;

  /// Whether this node can receive focus, be selected, and be toggled.
  final bool enabled;

  /// The accessible name. Defaults to [label]. Type-ahead matches it.
  final String? semanticLabel;
}

/// A hierarchical list of rows that expand, collapse, and select.
///
/// The caller owns [expanded] and [selected]. Behavior, keyboard, and
/// semantics come from [NakedTree]: one Tab stop, Up and Down between rows,
/// Right and Left to expand, collapse, and move between parents and
/// children, Enter and Space to select and toggle, and type-ahead. This
/// widget adds the frame, the rows with their indent, disclosure glyph,
/// icon, label and branch guide, the gliding selection fill, and the motion
/// of rows entering and leaving.
///
/// ## Example
///
/// ```dart
/// RemixTreeView<String>(
///   semanticLabel: 'Files',
///   nodes: const [
///     RemixTreeNode(
///       value: 'lib',
///       label: 'lib',
///       children: [RemixTreeNode(value: 'lib/main.dart', label: 'main.dart')],
///     ),
///   ],
///   expanded: expanded,
///   onExpandedChanged: (next) => setState(() => expanded = next),
///   selected: selected,
///   onSelected: (value) => setState(() => selected = value),
/// )
/// ```
class RemixTreeView<T extends Object> extends StatefulWidget {
  const RemixTreeView({
    super.key,
    required this.nodes,
    required this.semanticLabel,
    this.expanded = const {},
    this.onExpandedChanged,
    this.selected,
    this.onSelected,
    this.enabled = true,
    this.style = const TreeViewStyler.create(),
    this.styleSpec,
  });

  static final styleFrom = TreeViewStyler.new;

  /// The root nodes. Rebuild with a new list to edit the tree.
  final List<RemixTreeNode<T>> nodes;

  /// The localized accessible name of the tree.
  final String semanticLabel;

  /// The values of the expanded branches, owned by the caller.
  final Set<T> expanded;

  /// Receives the proposed expanded set once per expand or collapse. When
  /// null, branches stay as [expanded] says.
  final ValueChanged<Set<T>>? onExpandedChanged;

  /// The selected value, owned by the caller.
  final T? selected;

  /// Receives a value the user selects. When null, rows cannot be selected.
  final ValueChanged<T>? onSelected;

  final bool enabled;

  final TreeViewStyler style;

  /// Optional raw spec that bypasses fluent style resolution.
  final TreeViewSpec? styleSpec;

  @override
  State<RemixTreeView<T>> createState() => _RemixTreeViewState<T>();
}

class _RemixTreeViewState<T extends Object> extends State<RemixTreeView<T>> {
  final _selection = _TreeSelectionRegistry();
  late List<NakedTreeNode<T>> _nakedNodes;
  final Map<T, RemixTreeNode<T>> _nodes = {};
  final Map<T, int> _visibleIndex = {};

  @override
  void initState() {
    super.initState();
    _syncNodes();
  }

  @override
  void didUpdateWidget(RemixTreeView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.nodes, oldWidget.nodes) ||
        !setEquals(widget.expanded, oldWidget.expanded)) {
      _syncNodes();
    }
  }

  void _syncNodes() {
    _nodes.clear();
    _visibleIndex.clear();
    NakedTreeNode<T> convert(RemixTreeNode<T> node, bool shown) {
      _nodes[node.value] = node;
      if (shown) _visibleIndex[node.value] = _visibleIndex.length;
      final open = shown && widget.expanded.contains(node.value);
      return NakedTreeNode<T>(
        value: node.value,
        semanticLabel: node.semanticLabel ?? node.label,
        enabled: node.enabled,
        children: [for (final child in node.children) convert(child, open)],
      );
    }

    _nakedNodes = [for (final node in widget.nodes) convert(node, true)];
  }

  int _delaySteps(T row, Object opened) {
    final rowIndex = _visibleIndex[row];
    final openedIndex = _visibleIndex[opened];
    if (rowIndex == null || openedIndex == null) return 0;
    return math.max(0, rowIndex - openedIndex - 1);
  }

  Widget _buildTree(TreeViewSpec spec, bool reduced) {
    return NakedTree<T>(
      nodes: _nakedNodes,
      semanticLabel: widget.semanticLabel,
      expanded: widget.expanded,
      onExpandedChanged: widget.onExpandedChanged,
      selected: widget.selected,
      onSelected: widget.onSelected,
      enabled: widget.enabled,
      groupBuilder: (context, group, children) => _TreeGroupPresence(
        branch: group.parent,
        expanded: widget.expanded.contains(group.parent),
        shown: group.isExpanded,
        motion: spec.rowMotion,
        reduced: reduced,
        child: children,
      ),
      itemBuilder: (context, row) {
        final group = _TreeGroupScope.maybeOf(context);
        Widget item = _TreeRow(
          row: row,
          node: _nodes[row.value]!,
          style: spec.item,
          indent: spec.indent ?? 0,
          disclosureMotion: spec.disclosureMotion,
          reduced: reduced,
        );
        item = _TreeSelectionAnchor(
          registry: _selection,
          value: row.value,
          active: group?.chainShown ?? true,
          child: item,
        );
        if (group == null) return item;
        return _TreeRowPresence(
          group: group,
          motion: spec.rowMotion,
          delaySteps: (opened) => _delaySteps(row.value, opened),
          child: item,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return RemixStyleSpecBuilder<TreeViewSpec>(
      style: widget.style,
      styleSpec: widget.styleSpec,
      builder: (context, spec) => RemixReducedMotionBuilder(
        builder: (context, reduced) => RemixBoxAdapter(
          styleSpec: spec.container,
          child: _TreeSelectionLayer(
            registry: _selection,
            selected: widget.selected,
            fill: spec.selection?.spec,
            motion: spec.selectionMotion,
            reduced: reduced,
            child: _buildTree(spec, reduced),
          ),
        ),
      ),
    );
  }
}

class _TreeRow<T extends Object> extends StatefulWidget {
  const _TreeRow({
    required this.row,
    required this.node,
    required this.style,
    required this.indent,
    required this.disclosureMotion,
    required this.reduced,
  });

  final NakedTreeItemState<T> row;
  final RemixTreeNode<T> node;
  final Style<TreeViewItemSpec>? style;
  final double indent;
  final AnimationConfig? disclosureMotion;
  final bool reduced;

  @override
  State<_TreeRow<T>> createState() => _TreeRowState<T>();
}

class _TreeRowState<T extends Object> extends State<_TreeRow<T>> {
  late final WidgetStatesController _states = WidgetStatesController({
    if (widget.row.isSelected) .selected,
    if (widget.row.isFocused) .focused,
    if (widget.row.isDisabled) .disabled,
  });

  @override
  void didUpdateWidget(_TreeRow<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final row = widget.row;
    _states
      ..update(.selected, row.isSelected)
      ..update(.focused, row.isFocused)
      ..update(.disabled, row.isDisabled);
    if (row.isDisabled) _states.update(.hovered, false);
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  Widget _content(BuildContext context, TreeViewItemSpec spec) {
    final row = widget.row;
    final spacing = spec.spacing ?? 0;
    final disclosureSize = spec.disclosure.spec.size ?? 0;
    final disclosureIcon = spec.disclosure.spec.icon;
    Widget disclosure = SizedBox.square(
      dimension: disclosureSize,
      child: row.isBranch
          ? _TreeDisclosure(
              expanded: row.isExpanded,
              motion: widget.disclosureMotion,
              reduced: widget.reduced,
              child: disclosureIcon == null
                  ? RemixPathIcon(
                      glyph: RemixPathGlyph.chevronRight,
                      styleSpec: spec.disclosure,
                    )
                  : StyledIcon(
                      icon: disclosureIcon,
                      styleSpec: spec.disclosure,
                    ),
            )
          : null,
    );
    final depthInset = widget.indent * (row.depth - 1);
    if (depthInset > 0) {
      disclosure = Padding(
        padding: EdgeInsetsDirectional.only(start: depthInset),
        child: disclosure,
      );
    }
    final icon = widget.node.icon ?? spec.icon.spec.icon;
    final content = Row(
      children: [
        disclosure,
        if (icon != null) ...[
          SizedBox(width: spacing),
          StyledIcon(icon: icon, styleSpec: spec.icon),
        ],
        SizedBox(width: spacing),
        Flexible(child: StyledText(widget.node.label, styleSpec: spec.label)),
      ],
    );
    return content;
  }

  /// The row box, with the guide beside rows below the first level. The
  /// guide spans the whole row slot, margin included, so its own margin
  /// insets it.
  Widget _row(BuildContext context, TreeViewItemSpec spec) {
    final row = widget.row;
    final box = RemixBoxAdapter(
      styleSpec: spec.container,
      containerEffects: spec.containerEffects,
      child: _content(context, spec),
    );
    if (row.depth < 2) return box;
    final direction = Directionality.of(context);
    final padding = spec.container.spec.padding?.resolve(direction);
    final paddingStart =
        (direction == TextDirection.rtl ? padding?.right : padding?.left) ?? 0;
    return Stack(
      children: [
        box,
        PositionedDirectional(
          start: paddingStart + widget.indent * (row.depth - 2),
          top: 0,
          bottom: 0,
          width: spec.disclosure.spec.size ?? 0,
          child: IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Box(styleSpec: spec.guide)],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = switch (widget.style) {
      final TreeViewItemStyler style => _baseItemStyle.merge(style),
      final Style<TreeViewItemSpec> style => style,
      null => _baseItemStyle,
    };
    return MouseRegion(
      onEnter: (_) {
        if (!widget.row.isDisabled) _states.update(.hovered, true);
      },
      onExit: (_) => _states.update(.hovered, false),
      cursor: widget.row.isDisabled
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      child: FocusVisibilityScope(
        child: StyleBuilder<TreeViewItemSpec>(
          style: style,
          controller: _states,
          builder: _row,
        ),
      ),
    );
  }
}

final TreeViewItemStyler _baseItemStyle = TreeViewItemStyler(
  container: BoxStyler().alignment(.centerStart),
  label: TextStyler().maxLines(1).softWrap(false).overflow(.ellipsis),
);
