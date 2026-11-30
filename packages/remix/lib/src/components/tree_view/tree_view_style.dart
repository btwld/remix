part of 'tree_view.dart';

final _onExpandedTreeItemVariant = ContextVariant(
  'onExpanded',
  (context) => NakedTreeItemState.maybeOf(context)?.isExpanded ?? false,
);

final _onBranchTreeItemVariant = ContextVariant(
  'onBranch',
  (context) => NakedTreeItemState.maybeOf(context)?.isBranch ?? false,
);

extension RemixTreeViewItemStylerRemixHelpers on TreeViewItemStyler {
  /// Applies [value] to branches that show their children.
  TreeViewItemStyler onExpanded(TreeViewItemStyler value) {
    return variant(_onExpandedTreeItemVariant, value);
  }

  /// Applies [value] to rows that have children, expanded or not.
  TreeViewItemStyler onBranch(TreeViewItemStyler value) {
    return variant(_onBranchTreeItemVariant, value);
  }
}
