// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resizable_panels.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal resizable panels recipe: panes divided by a 1px `gray7` line.
///
/// Under the pointer the line turns `gray8` and a 4 by 32 `gray8` grip fades
/// and grows in over it; keyboard focus shows the grip inside the focus ring.
/// While the handle is pressed or dragged the grip is `gray12`. Next to a
/// hidden pane the line clears and an 18 by 40 `gray2` tab with a `gray11`
/// chevron sits 5px inside the shown pane, pointing the way the pane comes
/// back. A drag follows the pointer. Arrow keys glide the panes on the
/// snappy spring; hiding and showing a pane glides on the smooth spring
/// while the pane's content fades and slides out under its edge.
///
/// [highContrast], or the theme's switch, moves the line and the tab's edge
/// to `gray10` and the hovered line and the grip to `gray12`.
class FortalResizablePanels extends StatelessWidget {
  const FortalResizablePanels({
    super.key,
    this.highContrast = false,
    this.style = const ResizablePanelsStyler.create(),
    required this.panels,
    this.sizes,
    this.initialSizes,
    this.onSizesChanged,
    this.direction = Axis.horizontal,
    this.enabled = true,
    this.onResizeStart,
    this.onResizeEnd,
    this.semanticLabel,
    this.semanticFormatter,
  });

  final bool highContrast;

  final ResizablePanelsStyler style;

  final List<RemixResizablePanel> panels;

  final List<double>? sizes;

  final List<double>? initialSizes;

  final ValueChanged<List<double>>? onSizesChanged;

  final Axis direction;

  final bool enabled;

  final ValueChanged<int>? onResizeStart;

  final ValueChanged<int>? onResizeEnd;

  final String? semanticLabel;

  final NakedResizableSemanticFormatter? semanticFormatter;

  @override
  Widget build(BuildContext _) {
    return RemixResizablePanels(
      style: fortalResizablePanelsStyle(
        highContrast: highContrast,
        style: style,
      ),
      panels: panels,
      sizes: sizes,
      initialSizes: initialSizes,
      onSizesChanged: onSizesChanged,
      direction: direction,
      enabled: enabled,
      onResizeStart: onResizeStart,
      onResizeEnd: onResizeEnd,
      semanticLabel: semanticLabel,
      semanticFormatter: semanticFormatter,
    );
  }
}
