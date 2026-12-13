part of 'resizable_panels.dart';

final _onCollapsedHandleVariant = ContextVariant(
  'onCollapsed',
  (context) =>
      NakedState.maybeOf<NakedResizableHandleState>(context)?.collapsed != null,
);

extension RemixResizableHandleStylerRemixHelpers on ResizableHandleStyler {
  /// Applies [value] while a pane next to the handle is hidden.
  ResizableHandleStyler onCollapsed(ResizableHandleStyler value) {
    return variant(_onCollapsedHandleVariant, value);
  }
}
