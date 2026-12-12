import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'utilities/focus_in_view.dart';

/// One node of a [NakedTree]: a value, its accessible name, and its children.
///
/// A node with children is a branch; a node without children is a leaf.
@immutable
class NakedTreeNode<T extends Object> {
  /// Creates a node. Leave [children] empty for a leaf.
  const NakedTreeNode({
    required this.value,
    required this.semanticLabel,
    this.children = const [],
    this.enabled = true,
  }) : assert(semanticLabel != '');

  /// Unique in the tree, with stable equality and hash code across updates.
  final T value;

  /// Localized accessible name, replacing the row's presentation semantics.
  /// Type-ahead also matches against it.
  final String semanticLabel;

  /// The child nodes in visual and keyboard order.
  final List<NakedTreeNode<T>> children;

  /// Whether this node can receive focus, be selected, and be toggled.
  /// Its children keep their own [enabled] value.
  final bool enabled;

  /// Whether this node has children and can expand.
  bool get isBranch => children.isNotEmpty;
}

/// The position and state of one row of a [NakedTree].
///
/// Descendants of a row read it with [NakedTreeItemState.maybeOf], which is
/// how a styling layer resolves expanded or branch-only styles.
@immutable
class NakedTreeItemState<T extends Object> {
  /// Creates an immutable snapshot of a row's current state.
  const NakedTreeItemState({
    required this.node,
    required this.depth,
    required this.position,
    required this.setSize,
    required this.parent,
    required this.isExpanded,
    required this.isSelected,
    required this.isFocused,
    required this.isDisabled,
  });

  /// The nearest row state above [context], or null outside a tree row.
  static NakedTreeItemState<Object>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NakedTreeItemScope>()?.state;

  /// The node this row shows.
  final NakedTreeNode<T> node;

  /// The nesting level, starting at 1 for root nodes.
  final int depth;

  /// The 1-based index among the node's siblings.
  final int position;

  /// The number of siblings, this node included.
  final int setSize;

  /// The parent node's value, or null for a root node.
  final T? parent;

  /// Whether this branch shows its children. Always false for a leaf.
  final bool isExpanded;

  /// Whether this node is the caller's selected value.
  final bool isSelected;

  /// Whether this row holds keyboard focus.
  final bool isFocused;

  /// Whether this row is unavailable for interaction.
  final bool isDisabled;

  /// The value identifying the node.
  T get value => node.value;

  /// Whether the node has children.
  bool get isBranch => node.isBranch;

  @override
  bool operator ==(Object other) =>
      other is NakedTreeItemState<T> &&
      other.node == node &&
      other.depth == depth &&
      other.position == position &&
      other.setSize == setSize &&
      other.parent == parent &&
      other.isExpanded == isExpanded &&
      other.isSelected == isSelected &&
      other.isFocused == isFocused &&
      other.isDisabled == isDisabled;

  @override
  int get hashCode => Object.hash(
    node,
    depth,
    position,
    setSize,
    parent,
    isExpanded,
    isSelected,
    isFocused,
    isDisabled,
  );
}

/// The branch whose children a [NakedTreeGroupBuilder] wraps.
@immutable
class NakedTreeGroupState<T extends Object> {
  /// Creates an immutable snapshot of a branch's child group.
  const NakedTreeGroupState({
    required this.parent,
    required this.depth,
    required this.isExpanded,
  });

  /// The value of the branch that owns the group.
  final T parent;

  /// The depth of the rows inside the group.
  final int depth;

  /// Whether the group's rows are shown and interactive.
  final bool isExpanded;

  @override
  bool operator ==(Object other) =>
      other is NakedTreeGroupState<T> &&
      other.parent == parent &&
      other.depth == depth &&
      other.isExpanded == isExpanded;

  @override
  int get hashCode => Object.hash(parent, depth, isExpanded);
}

/// Builds the visuals of one tree row. Do not nest interactive controls.
typedef NakedTreeItemBuilder<T extends Object> =
    Widget Function(BuildContext context, NakedTreeItemState<T> state);

/// Wraps the child rows of a branch.
///
/// [children] is built for collapsed branches too. Its rows are inert while
/// [NakedTreeGroupState.isExpanded] is false: they take no focus, no pointer
/// input, and no semantics. A builder that animates the collapse keeps
/// [children] painted until the animation ends, then drops it.
typedef NakedTreeGroupBuilder<T extends Object> =
    Widget Function(
      BuildContext context,
      NakedTreeGroupState<T> state,
      Widget children,
    );

/// A hierarchical list with roving focus, controlled expansion, and
/// controlled single selection. The caller supplies the row visuals.
///
/// The tree is one Tab stop: the focused row, else the selected row when it
/// is visible, else the first enabled row. Up and Down move between visible
/// rows, Home and End go to the first and last. Right expands a collapsed
/// branch or moves into an expanded one; Left collapses an expanded branch or
/// moves to the parent. Right and Left swap under right-to-left text. Enter,
/// Space, a tap, or the semantic tap select the row and toggle a branch. A
/// printable character moves focus to the next row whose
/// [NakedTreeNode.semanticLabel] starts with it.
///
/// Semantics nest: the tree is a list named by [semanticLabel], each node a
/// list item, and an expanded branch holds its children in a nested list.
/// Each row carries its name, selected and expanded state, and tap, expand
/// and collapse actions.
class NakedTree<T extends Object> extends StatefulWidget {
  /// Creates a tree over [nodes].
  const NakedTree({
    super.key,
    required this.nodes,
    required this.semanticLabel,
    required this.itemBuilder,
    this.groupBuilder,
    this.expanded = const {},
    this.onExpandedChanged,
    this.selected,
    this.onSelected,
    this.enabled = true,
    this.excludeSemantics = false,
  }) : assert(semanticLabel != '');

  /// The root nodes. Rebuild with a new list to edit the tree.
  final List<NakedTreeNode<T>> nodes;

  /// The localized accessible name of the tree.
  final String semanticLabel;

  /// Builds each row from its current state.
  final NakedTreeItemBuilder<T> itemBuilder;

  /// Wraps each branch's child rows, for example to animate them in and out.
  /// When null, collapsed groups are not built.
  final NakedTreeGroupBuilder<T>? groupBuilder;

  /// The values of the expanded branches, owned by the caller. Values that
  /// are not branches are ignored.
  final Set<T> expanded;

  /// Receives an unmodifiable proposed set once per expand or collapse.
  /// When null, branches stay as [expanded] says.
  final ValueChanged<Set<T>>? onExpandedChanged;

  /// The selected value, owned by the caller, or null for none.
  final T? selected;

  /// Receives a value the user selects. It is not called for the value that
  /// is already selected. When null, rows cannot be selected.
  final ValueChanged<T>? onSelected;

  /// Whether the tree accepts input.
  final bool enabled;

  /// Whether to hide the entire tree from accessibility services.
  final bool excludeSemantics;

  @override
  State<NakedTree<T>> createState() => _NakedTreeState<T>();
}

class _Entry<T extends Object> {
  _Entry(this.node, this.depth, this.position, this.setSize, this.parent);

  final NakedTreeNode<T> node;
  final int depth;
  final int position;
  final int setSize;
  final T? parent;
}

class _NakedTreeState<T extends Object> extends State<NakedTree<T>> {
  Map<T, FocusNode> _nodes = {};
  Map<T, _Entry<T>> _entries = {};
  List<_Entry<T>> _visible = const [];
  Set<T> _visibleValues = const {};
  T? _focused;
  FocusNode? _tabStop;

  bool get _interactive => widget.enabled;

  bool _isExpanded(NakedTreeNode<T> node) =>
      node.isBranch && widget.expanded.contains(node.value);

  bool _isFocusable(T value) =>
      _interactive &&
      _visibleValues.contains(value) &&
      _entries[value]!.node.enabled;

  @override
  void initState() {
    super.initState();
    _sync();
    FocusManager.instance.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant NakedTree<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_handleFocusChange);
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _sync() {
    final entries = <T, _Entry<T>>{};
    final visible = <_Entry<T>>[];
    void walk(List<NakedTreeNode<T>> nodes, int depth, T? parent, bool shown) {
      for (var i = 0; i < nodes.length; i++) {
        final node = nodes[i];
        assert(
          !entries.containsKey(node.value),
          'NakedTree node values must be unique: ${node.value}',
        );
        final entry = _Entry(node, depth, i + 1, nodes.length, parent);
        entries[node.value] = entry;
        if (shown) visible.add(entry);
        walk(node.children, depth + 1, node.value, shown && _isExpanded(node));
      }
    }

    walk(widget.nodes, 1, null, true);
    final previousEntries = _entries;
    _entries = entries;
    _visible = visible;
    _visibleValues = {for (final entry in visible) entry.node.value};

    final previous = _nodes;
    _nodes = {
      for (final value in entries.keys)
        value: previous.remove(value) ?? FocusNode(skipTraversal: true),
    };

    final focused = _focused;
    if (focused != null && !_isFocusable(focused)) {
      final target = _repairTarget(focused, previousEntries);
      final lost = previous[focused] ?? _nodes[focused];
      _focused = null;
      for (final entry in _nodes.entries) {
        entry.value.canRequestFocus = _isFocusable(entry.key);
      }
      lost?.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
      if (target != null) _nodes[target]!.requestFocus();
    } else {
      for (final entry in _nodes.entries) {
        entry.value.canRequestFocus = _isFocusable(entry.key);
      }
    }
    _updateTabStop();

    if (previous.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final node in previous.values) {
          node.dispose();
        }
      });
    }
  }

  /// Where focus goes when the focused row disappears or is disabled: the
  /// nearest focusable ancestor, else the tree's entry row.
  T? _repairTarget(T lost, Map<T, _Entry<T>> previous) {
    // A removed row and its parents may all be missing from the new tree.
    final path = _entries.containsKey(lost) ? _entries : previous;
    for (
      var parent = path[lost]?.parent;
      parent != null;
      parent = path[parent]?.parent
    ) {
      if (_isFocusable(parent)) return parent;
    }
    return _entryValue;
  }

  T? get _entryValue {
    final selected = widget.selected;
    if (selected != null && _isFocusable(selected)) return selected;
    for (final entry in _visible) {
      if (_isFocusable(entry.node.value)) return entry.node.value;
    }
    return null;
  }

  void _handleFocusChange() {
    final primary = FocusManager.instance.primaryFocus;
    T? focused;
    if (primary != null) {
      for (final entry in _nodes.entries) {
        if (identical(entry.value, primary)) {
          focused = entry.key;
          break;
        }
      }
    }
    if (_focused == focused) return;
    setState(() {
      _focused = focused;
      _updateTabStop();
    });
  }

  void _updateTabStop() {
    final value = _focused ?? _entryValue;
    final next = value == null ? null : _nodes[value];
    if (_tabStop == next) return;
    _tabStop?.skipTraversal = true;
    next?.skipTraversal = false;
    _tabStop = next;
  }

  void _focus(T value) => requestFocusInView(_nodes[value]!);

  void _setExpanded(NakedTreeNode<T> node, bool expand) {
    final onChanged = widget.onExpandedChanged;
    if (onChanged == null || !node.isBranch) return;
    if (_isExpanded(node) == expand) return;
    final next = Set<T>.of(widget.expanded);
    if (expand) {
      next.add(node.value);
    } else {
      next.remove(node.value);
    }
    onChanged(Set<T>.unmodifiable(next));
  }

  void _activate(NakedTreeNode<T> node) {
    if (!_isFocusable(node.value)) return;
    _focus(node.value);
    if (widget.selected != node.value) widget.onSelected?.call(node.value);
    _setExpanded(node, !_isExpanded(node));
  }

  int get _focusedIndex =>
      _visible.indexWhere((entry) => entry.node.value == _focused);

  void _moveFrom(int start, int step) {
    for (var i = start; i >= 0 && i < _visible.length; i += step) {
      final value = _visible[i].node.value;
      if (_isFocusable(value)) {
        _focus(value);
        return;
      }
    }
  }

  bool _typeAhead(String character) {
    final query = character.toLowerCase();
    final start = _focusedIndex;
    for (var offset = 1; offset <= _visible.length; offset++) {
      final entry = _visible[(start + offset) % _visible.length];
      final value = entry.node.value;
      if (_isFocusable(value) &&
          entry.node.semanticLabel.toLowerCase().startsWith(query)) {
        _focus(value);
        return true;
      }
    }
    return false;
  }

  KeyEventResult _handleKey(_Entry<T> entry, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (!_isFocusable(entry.node.value) ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final node = entry.node;
    final isDown = event is KeyDownEvent;
    var key = event.logicalKey;
    if (Directionality.maybeOf(context) == TextDirection.rtl) {
      if (key == LogicalKeyboardKey.arrowLeft) {
        key = LogicalKeyboardKey.arrowRight;
      } else if (key == LogicalKeyboardKey.arrowRight) {
        key = LogicalKeyboardKey.arrowLeft;
      }
    }
    final index = _visible.indexOf(entry);

    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (isDown) _activate(node);
      return KeyEventResult.handled;
    }
    if (keyboard.isShiftPressed &&
        (key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp ||
            key == LogicalKeyboardKey.home ||
            key == LogicalKeyboardKey.end)) {
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveFrom(index + 1, 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _moveFrom(index - 1, -1);
    } else if (key == LogicalKeyboardKey.home) {
      _moveFrom(0, 1);
    } else if (key == LogicalKeyboardKey.end) {
      _moveFrom(_visible.length - 1, -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      if (!node.isBranch) return KeyEventResult.handled;
      if (!_isExpanded(node)) {
        if (isDown) _setExpanded(node, true);
      } else {
        final first = node.children.first.value;
        if (_isFocusable(first)) _focus(first);
      }
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      if (_isExpanded(node)) {
        if (isDown) _setExpanded(node, false);
      } else {
        final parent = entry.parent;
        if (parent != null && _isFocusable(parent)) _focus(parent);
      }
    } else {
      final character = event.character;
      if (character == null ||
          character.length != 1 ||
          character.trim().isEmpty ||
          character.codeUnitAt(0) < 0x20) {
        return KeyEventResult.ignored;
      }
      return _typeAhead(character)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _buildLevel(List<NakedTreeNode<T>> nodes) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final node in nodes) _buildItem(_entries[node.value]!)],
    );
  }

  Widget _buildItem(_Entry<T> entry) {
    final node = entry.node;
    final value = node.value;
    final focusNode = _nodes[value]!;
    final shown = _visibleValues.contains(value);
    final interactive = _isFocusable(value);
    final expanded = _isExpanded(node);
    final isTabStop = interactive && focusNode == _tabStop;
    final focused = interactive && _focused == value;
    final selectable = widget.onSelected != null;
    final canToggle = interactive && widget.onExpandedChanged != null;
    final state = NakedTreeItemState<T>(
      node: node,
      depth: entry.depth,
      position: entry.position,
      setSize: entry.setSize,
      parent: entry.parent,
      isExpanded: expanded,
      isSelected: widget.selected == value,
      isFocused: focused,
      isDisabled: !(_interactive && node.enabled),
    );
    final activate = interactive ? () => _activate(node) : null;

    Widget row = Focus(
      focusNode: focusNode,
      includeSemantics: false,
      descendantsAreFocusable: false,
      onKeyEvent: (_, event) => _handleKey(entry, event),
      child: Semantics(
        container: true,
        label: node.semanticLabel,
        selected: selectable || state.isSelected ? state.isSelected : null,
        expanded: node.isBranch ? expanded : null,
        enabled: interactive,
        focusable: isTabStop || focused,
        focused: isTabStop || focused ? focused : null,
        onFocus: interactive && defaultTargetPlatform != TargetPlatform.iOS
            ? focusNode.requestFocus
            : null,
        onTap: activate,
        onExpand: canToggle && node.isBranch && !expanded
            ? () => _setExpanded(node, true)
            : null,
        onCollapse: canToggle && expanded
            ? () => _setExpanded(node, false)
            : null,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: activate,
          child: _NakedTreeItemScope(
            state: state,
            child: Builder(
              builder: (context) => widget.itemBuilder(context, state),
            ),
          ),
        ),
      ),
    );
    if (!shown) row = IgnorePointer(child: row);

    Widget? group;
    if (node.isBranch && (expanded || widget.groupBuilder != null)) {
      final children = _buildLevel(node.children);
      final groupState = NakedTreeGroupState<T>(
        parent: value,
        depth: entry.depth + 1,
        isExpanded: shown && expanded,
      );
      group = ExcludeSemantics(
        excluding: !groupState.isExpanded,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.list,
          child:
              widget.groupBuilder?.call(context, groupState, children) ??
              children,
        ),
      );
    }

    return KeyedSubtree(
      key: ValueKey(value),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.listItem,
        child: group == null
            ? row
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [row, group],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      excluding: widget.excludeSemantics,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.list,
        label: widget.semanticLabel,
        child: _buildLevel(widget.nodes),
      ),
    );
  }
}

class _NakedTreeItemScope extends InheritedWidget {
  const _NakedTreeItemScope({required this.state, required super.child});

  final NakedTreeItemState<Object> state;

  @override
  bool updateShouldNotify(_NakedTreeItemScope oldWidget) =>
      state != oldWidget.state;
}
