part of 'bottom_sheet.dart';

/// Shows [builder]'s sheet as a modal route anchored to the bottom edge.
///
/// The route is [showRemixDialog]'s: the barrier blocks the page, focus moves
/// into the sheet and stays there, Escape and a barrier tap dismiss it while
/// [barrierDismissible] (which then needs a localized [barrierLabel]), and
/// focus returns to the opener when it closes.
///
/// The sheet rises from below the edge by its own height on [curve] over
/// [transitionDuration], and leaves on [reverseCurve] (the flipped [curve]
/// when null) over [reverseTransitionDuration] (the entrance duration when
/// null). Closing during entry retraces the entrance curve to avoid a jump.
/// [transitionBuilder] wraps the whole page around that, for a scrim
/// or other effects. Motion is skipped while the user asks to reduce it.
///
/// ## Example
///
/// ```dart
/// await showRemixBottomSheet<void>(
///   context: context,
///   barrierLabel: 'Dismiss',
///   builder: (context) => RemixBottomSheet(
///     title: 'Share',
///     onClose: () => Navigator.pop(context),
///     closeLabel: 'Close',
///     child: const Text('Send a copy to your team.'),
///   ),
/// );
/// ```
Future<T?> showRemixBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? barrierColor,
  bool barrierDismissible = true,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Duration transitionDuration = const Duration(milliseconds: 300),
  Duration? reverseTransitionDuration,
  Curve curve = Curves.easeOutCubic,
  Curve? reverseCurve,
  RouteTransitionsBuilder? transitionBuilder,
  bool requestFocus = true,
}) {
  return showRemixDialog<T>(
    context: context,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    transitionDuration: transitionDuration,
    reverseTransitionDuration: reverseTransitionDuration,
    transitionBuilder: transitionBuilder ?? _pageAsIs,
    requestFocus: requestFocus,
    builder: (context) => _BottomSheetPlacement(
      animation: ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation,
      curve: curve,
      reverseCurve: reverseCurve ?? FlippedCurve(curve),
      child: Builder(builder: builder),
    ),
  );
}

// The route's default transition fades the whole page; the sheet slides
// instead.
Widget _pageAsIs(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) => child;

/// Anchors the sheet to the bottom edge, above the keyboard, and slides it
/// by its own height with the route's animation.
class _BottomSheetPlacement extends StatefulWidget {
  const _BottomSheetPlacement({
    required this.animation,
    required this.curve,
    required this.reverseCurve,
    required this.child,
  });

  final Animation<double> animation;
  final Curve curve;
  final Curve reverseCurve;
  final Widget child;

  @override
  State<_BottomSheetPlacement> createState() => _BottomSheetPlacementState();
}

class _BottomSheetPlacementState extends State<_BottomSheetPlacement> {
  /// Extra travel past the sheet's height, so a floating shadow leaves the
  /// screen with the sheet.
  static const _closedGap = 40.0;

  // CurvedAnimation keeps the current curve when a route reverses mid-flight.
  late final _progress = CurvedAnimation(
    parent: widget.animation,
    curve: widget.curve,
    reverseCurve: widget.reverseCurve,
  );

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final hidden = 1 - _progress.value;

        return FractionalTranslation(
          translation: Offset(0, hidden),
          child: Transform.translate(
            offset: Offset(0, _closedGap * hidden),
            child: child,
          ),
        );
      },
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Align(alignment: Alignment.bottomCenter, child: sheet),
    );
  }
}

/// A modal sheet panel: an optional grabber bar, a header with the title,
/// description and close button, and a scrolling body.
///
/// Show it with [showRemixBottomSheet], which places it on the bottom edge
/// and slides it in. The sheet itself only lays out the panel, between
/// [BottomSheetSpec.minHeightFactor] and [BottomSheetSpec.maxHeightFactor] of
/// the height it is given.
///
/// The sheet does not drag. The grabber bar is drawn only; [onClose], Escape
/// and the barrier dismiss it.
///
/// ## Example
///
/// ```dart
/// RemixBottomSheet(
///   title: 'Trip details',
///   description: 'Lisbon to Porto, Friday',
///   onClose: () => Navigator.pop(context),
///   closeLabel: 'Close',
///   child: const Text('Departs 09:10 from Santa Apolonia.'),
/// )
/// ```
class RemixBottomSheet extends StatefulWidget {
  const RemixBottomSheet({
    super.key,
    this.child,
    this.title,
    this.description,
    this.onClose,
    this.closeLabel,
    this.showHandle = true,
    this.modal = true,
    this.semanticLabel,
    this.style = const BottomSheetStyler.create(),
    this.styleSpec,
  }) : assert(
         child != null || title != null || description != null,
         'Either child, title, or description must be provided',
       ),
       assert(
         onClose == null || closeLabel != null,
         'A RemixBottomSheet with onClose needs a localized closeLabel.',
       );

  /// The body, in a vertical scroll region below the header. While the
  /// keyboard is visible the header scrolls with it to leave room for input.
  final Widget? child;

  /// Sheet title text, also its accessible name unless [semanticLabel] is set.
  final String? title;

  /// Sheet description text, below the title.
  final String? description;

  /// Called by the close button at the end of the header. The button is
  /// shown only when non-null.
  ///
  /// The sheet does not pop its route; the callback decides, typically with
  /// `Navigator.pop(context)`.
  final VoidCallback? onClose;

  /// The close button's localized accessible name. Required with [onClose].
  final String? closeLabel;

  /// Whether to draw the grabber bar ([BottomSheetSpec.handle]).
  final bool showHandle;

  /// Whether to hide background semantics and announce a dialog route.
  ///
  /// Pointer blocking is supplied by the route barrier in
  /// [showRemixBottomSheet].
  final bool modal;

  /// Semantic label for accessibility.
  ///
  /// A standalone sheet requires this or a nonblank [title]. A sheet nested
  /// under a caller-owned [NakedDialog] inherits that ancestor's dialog role
  /// and accessible name.
  final String? semanticLabel;

  /// The style configuration for the sheet.
  final BottomSheetStyler style;

  /// Optional raw style spec that bypasses fluent style resolution.
  final BottomSheetSpec? styleSpec;

  static final styleFrom = BottomSheetStyler.new;

  @override
  State<RemixBottomSheet> createState() => _RemixBottomSheetState();
}

class _RemixBottomSheetState extends State<RemixBottomSheet> {
  final _states = WidgetStatesController();
  // The header moves into the scroll view while the keyboard is visible.
  // Retain the close button’s focus when it changes parent.
  final _headerKey = GlobalKey();

  static String? _nonblank(String? value) =>
      value == null || value.trim().isEmpty ? null : value;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0) {
      _states.update(.scrolledUnder, notification.metrics.pixels > 1);
    }

    return false;
  }

  Widget? _header(BottomSheetSpec spec) {
    final title = widget.title;
    final description = widget.description;
    final titleText = title == null
        ? null
        : StyledText(title, styleSpec: spec.title);
    final descriptionText = description == null
        ? null
        : StyledText(description, styleSpec: spec.description);
    final heading = titleText == null && descriptionText == null
        ? null
        : Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [?titleText, ?descriptionText],
          );

    Widget? closeButton;
    if (widget.onClose case final onClose?) {
      closeButton = RemixIconButton(
        icon: null,
        iconBuilder: (context, iconSpec, _) => RemixPathIcon(
          glyph: RemixPathGlyph.cross,
          styleSpec: StyleSpec(spec: iconSpec),
        ),
        semanticLabel: widget.closeLabel!,
        onPressed: onClose,
      );
      if (spec.closeButton case final style?) {
        closeButton = StyleProvider<IconButtonSpec>(
          style: style,
          child: closeButton,
        );
      }
    }
    if (heading == null && closeButton == null) return null;

    return RowBox(
      styleSpec: spec.header,
      children: [
        // The close button keeps the end of the row however short the title.
        Expanded(child: heading ?? const SizedBox.shrink()),
        ?closeButton,
      ],
    );
  }

  Widget? _head(BottomSheetSpec spec) {
    final handle = widget.showHandle
        ? ExcludeSemantics(
            child: Center(child: Box(styleSpec: spec.handle)),
          )
        : null;
    final header = _header(spec);
    if (handle == null && header == null) return null;

    return Stack(
      key: _headerKey,
      children: [
        Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [?handle, ?header],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Box(styleSpec: spec.divider),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedSemanticLabel =
        _nonblank(widget.semanticLabel) ?? _nonblank(widget.title);
    final hasDialogAncestor =
        context.findAncestorWidgetOfExactType<NakedDialog>() != null;
    if (!hasDialogAncestor && resolvedSemanticLabel == null) {
      throw ArgumentError(
        'A standalone RemixBottomSheet requires a nonblank semanticLabel or '
        'title.',
      );
    }

    final content = RemixStyleSpecBuilder<BottomSheetSpec>(
      style: widget.style,
      styleSpec: widget.styleSpec,
      controller: _states,
      builder: (context, spec) => LayoutBuilder(
        builder: (context, constraints) {
          final bounded = constraints.hasBoundedHeight;
          final head = _head(spec);
          final child = widget.child;
          // Keep the editor in the same scroll view as the keyboard opens.
          // Move only the header so it cannot squeeze the viewport to zero.
          final scrollHead =
              child == null || MediaQuery.viewInsetsOf(context).bottom > 0;
          final body = NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                children: [
                  if (scrollHead && head != null) head,
                  if (child != null) Box(styleSpec: spec.body, child: child),
                ],
              ),
            ),
          );

          Widget sheet = RemixBoxAdapter(
            styleSpec: spec.container,
            containerEffects: spec.containerEffects,
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                if (!scrollHead && head != null) head,
                bounded ? Flexible(child: body) : body,
                SizedBox(height: MediaQuery.paddingOf(context).bottom),
              ],
            ),
          );
          if (bounded) {
            final height = constraints.maxHeight;
            final maxHeight = (spec.maxHeightFactor ?? 1) * height;
            sheet = ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: ((spec.minHeightFactor ?? 0) * height).clamp(
                  0,
                  maxHeight,
                ),
                maxHeight: maxHeight,
              ),
              child: sheet,
            );
          }

          return sheet;
        },
      ),
    );

    if (hasDialogAncestor) return content;

    return NakedDialog(
      modal: widget.modal,
      semanticLabel: resolvedSemanticLabel,
      child: content,
    );
  }
}
