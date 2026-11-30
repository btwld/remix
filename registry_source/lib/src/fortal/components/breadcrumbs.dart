import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../theme/theme.dart';
import 'link.dart';
import 'text.dart';
import 'typography.dart';

/// The sizes a breadcrumb trail comes in. Pixel values are at 100% theme
/// scaling.
enum FortalBreadcrumbsSize {
  /// 12px text, about 15px chevrons 5.5px from the steps.
  size1,

  /// 13px text, 16px chevrons 6px from the steps. The default.
  size2,

  /// 15px text, about 18.5px chevrons 7px from the steps.
  size3,
}

/// One step of a [FortalBreadcrumbs] trail.
@immutable
class FortalBreadcrumbItem {
  const FortalBreadcrumbItem(this.label, {this.onPressed, this.semanticLabel})
    : assert(label != ''),
      assert(semanticLabel == null || semanticLabel != '');

  /// The step's text.
  final String label;

  /// Makes the step a link. The last step ignores it: it is the current page.
  final VoidCallback? onPressed;

  /// Replaces [label] for assistive technology.
  final String? semanticLabel;
}

/// Where the current page sits: a trail of steps separated by chevrons.
///
/// A step with an `onPressed` is a [FortalLink] in secondary text that turns
/// to the accent's text step, underlined, under the pointer, with the link's
/// focus ring and Enter activation. A step without one is muted text. The last
/// step is the current page in the accent's medium-weight text, and never a
/// link. Every step sits in a 2px by 4px inset with 7px corners, and the light
/// gray chevrons scale with the text. Under high contrast muted steps and
/// chevrons move to darker grays and the current page to accent step 12.
///
/// The trail keeps to one line. Every step keeps its full width while the
/// trail fits. Past that, the chevrons keep theirs and the steps share what
/// is left: a step shorter than its share stays whole, and the longer ones
/// ellipsize. Chevrons point toward the current page and mirror in
/// right-to-left text; assistive technology skips them.
class FortalBreadcrumbs extends StatelessWidget {
  const FortalBreadcrumbs({
    super.key,
    required this.items,
    this.size = .size2,
    this.semanticLabel,
  }) : assert(semanticLabel == null || semanticLabel != '');

  /// The steps, from the outermost to the current page.
  final List<FortalBreadcrumbItem> items;

  /// The text size, and the chevrons and space that go with it.
  final FortalBreadcrumbsSize size;

  /// Names the trail's navigation landmark. Defaults to "Breadcrumb"; give
  /// a localized name, and a distinct one when a page has more than one
  /// trail.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final text = switch (size) {
      .size1 => FortalTextSize.size1,
      .size2 => FortalTextSize.size2,
      .size3 => FortalTextSize.size3,
    };
    // The chevron and gap keep their 16px and 6px to 13px text at every size.
    final fontSize = fortalResolveTextToken(context, text).fontSize!;
    final highContrast = FortalTheme.of(context).highContrast;

    final trail = _Trail(
      gap: fontSize * 6 / 13,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0)
            _Chevron(size: fontSize * 16 / 13, highContrast: highContrast),
          _step(
            item,
            size: text,
            current: index == items.length - 1,
            highContrast: highContrast,
          ),
        ],
      ],
    );
    // A navigation landmark, as an HTML breadcrumb is a `<nav>`; its steps
    // stay their own nodes inside it.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: semanticLabel ?? 'Breadcrumb',
      child: trail,
    );
  }
}

/// A link when [item] is actionable, otherwise text: muted for a step on the
/// way, the accent's for the [current] page.
Widget _step(
  FortalBreadcrumbItem item, {
  required FortalTextSize size,
  required bool current,
  required bool highContrast,
}) {
  if (!current && item.onPressed != null) {
    return FortalLink(
      item.label,
      size: size,
      truncate: true,
      underline: .hover,
      onPressed: item.onPressed,
      semanticLabel: item.semanticLabel,
      style: LinkStyler()
          .animate(
            AnimationConfig.curve(
              duration: FortalMotion.fast,
              curve: FortalMotion.easeStandard,
            ),
          )
          .padding(EdgeInsetsGeometryMix.value(_inset))
          .borderRadius(.all(_corner()))
          .label(.color(FortalTokens.gray11()))
          .onHovered(
            .label(.color(_accentInk()).decorationColor(_hoverUnderline())),
          ),
    );
  }

  final text = Padding(
    padding: _inset,
    child: StyledText(
      item.label,
      style: current
          ? fortalTextStyle(
              size: size,
              weight: .medium,
              truncate: true,
            ).color(_accentInk())
          : fortalTextStyle(size: size, truncate: true).color(
              highContrast ? FortalTokens.gray11() : FortalTokens.gray10(),
            ),
    ),
  );
  if (item.semanticLabel == null) return text;

  return Semantics(
    label: item.semanticLabel,
    excludeSemantics: true,
    child: text,
  );
}

const _inset = EdgeInsets.symmetric(horizontal: 2, vertical: 4);

/// The 6px step plus one: the 7px corner of a step's focus outline.
final _corner = ContextToken<Radius>(
  (context) => Radius.circular(FortalTokens.radius1.resolve(context).x + 1),
);

final _accentInk = ContextToken<Color>(
  (context) => FortalTheme.of(context).highContrast
      ? FortalTokens.accent12.resolve(context)
      : FortalTokens.accent11.resolve(context),
);

/// The hovered step's own colour at 45%.
final _hoverUnderline = ContextToken<Color>(
  (context) => _accentInk.resolve(context).withValues(alpha: 0.45),
);

/// The separator: a light gray chevron toward the current page, mirrored in
/// right-to-left text and hidden from assistive technology.
class _Chevron extends StatelessWidget {
  const _Chevron({required this.size, required this.highContrast});

  final double size;
  final bool highContrast;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.flip(
      flipX: Directionality.of(context) == TextDirection.rtl,
      child: StyledIcon(
        icon: RemixIcons.chevronRight,
        style: IconStyler()
            .size(size)
            .color(highContrast ? FortalTokens.gray10() : FortalTokens.gray8()),
      ),
    ),
  );
}

/// Lays out alternating steps and chevrons on one centered line, [gap]
/// apart.
///
/// A [Row] of flexible steps would split the width evenly and ellipsize a
/// long step beside a short one even when the whole trail fits. This keeps
/// every child at its natural width while they fit, and otherwise shares the
/// space left after the chevrons fairly: the shortest steps stay whole, and
/// the rest split what remains.
class _Trail extends MultiChildRenderObjectWidget {
  const _Trail({required this.gap, required super.children});

  final double gap;

  @override
  _RenderTrail createRenderObject(BuildContext context) =>
      _RenderTrail(gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTrail renderObject) =>
      renderObject
        ..gap = gap
        ..textDirection = Directionality.of(context);
}

class _TrailParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTrail extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TrailParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TrailParentData> {
  _RenderTrail(this._gap, this._textDirection);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TrailParentData) {
      child.parentData = _TrailParentData();
    }
  }

  List<RenderBox> get _children => [
    for (var child = firstChild; child != null; child = childAfter(child))
      child,
  ];

  double get _gaps => _gap * math.max(0, childCount - 1);

  /// Steps can ellipsize to nothing; the chevrons and gaps cannot shrink.
  @override
  double computeMinIntrinsicWidth(double height) => _children.indexed
      .where((entry) => entry.$1.isOdd)
      .fold(_gaps, (sum, entry) => sum + entry.$2.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) => _children.fold(
    _gaps,
    (sum, child) => sum + child.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _children.fold(
    0,
    (tallest, child) =>
        math.max(tallest, child.getMaxIntrinsicHeight(double.infinity)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final children = _children;
    final childConstraints = _childConstraints(constraints);
    return _sizeAround(constraints, [
      for (final (index, child) in children.indexed)
        child.getDryLayout(childConstraints[index]),
    ]);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final children = _children;
    final childConstraints = _childConstraints(constraints);
    final sizes = [
      for (final (index, child) in children.indexed)
        child.getDryLayout(childConstraints[index]),
    ];
    final height = _sizeAround(constraints, sizes).height;
    for (final (index, child) in children.indexed) {
      final distance = child.getDryBaseline(childConstraints[index], baseline);
      if (distance != null) {
        return (height - sizes[index].height) / 2 + distance;
      }
    }

    return null;
  }

  @override
  void performLayout() {
    final children = _children;
    final childConstraints = _childConstraints(constraints);
    for (final (index, child) in children.indexed) {
      child.layout(childConstraints[index], parentUsesSize: true);
    }
    size = _sizeAround(constraints, [for (final child in children) child.size]);

    var start = 0.0;
    for (final child in children) {
      final width = child.size.width;
      (child.parentData! as _TrailParentData).offset = Offset(
        _textDirection == TextDirection.ltr
            ? start
            : size.width - start - width,
        (size.height - child.size.height) / 2,
      );
      start += width + _gap;
    }
    // Chevrons and gaps never shrink, so a narrow enough box overflows.
    _overflows = start - _gap > size.width;
  }

  /// Each child's share of the width, at most the trail's height.
  List<BoxConstraints> _childConstraints(BoxConstraints constraints) => [
    for (final width in _fit([
      for (final child in _children)
        child.getMaxIntrinsicWidth(double.infinity),
    ], constraints.maxWidth - _gaps))
      BoxConstraints(maxWidth: width, maxHeight: constraints.maxHeight),
  ];

  /// The trail around children of [sizes]: their widths and gaps, and the
  /// tallest of them.
  Size _sizeAround(BoxConstraints constraints, List<Size> sizes) =>
      constraints.constrain(
        Size(
          sizes.fold(_gaps, (sum, size) => sum + size.width),
          sizes.fold(0, (tallest, size) => math.max(tallest, size.height)),
        ),
      );

  /// The width of each child: [natural] while the children fit [available];
  /// otherwise the chevrons, at odd indices, keep theirs, and the steps take
  /// fair shares of the rest, shortest first.
  static List<double> _fit(List<double> natural, double available) {
    final total = natural.fold(0.0, (sum, width) => sum + width);
    if (total <= available) return natural;

    final widths = [...natural];
    var remaining = available;
    for (var index = 1; index < natural.length; index += 2) {
      remaining -= natural[index];
    }
    final steps = [
      for (var index = 0; index < natural.length; index += 2) index,
    ]..sort((a, b) => natural[a].compareTo(natural[b]));
    for (final (order, index) in steps.indexed) {
      final share = math.max(0.0, remaining) / (steps.length - order);
      widths[index] = math.min(natural[index], share);
      remaining -= widths[index];
    }

    return widths;
  }

  /// The first step's baseline, as a row's first baseline is its first
  /// item's: the chevron glyphs sit on their own.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  /// Whether the children are wider than the box.
  bool _overflows = false;

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_overflows) {
      _clip.layer = null;
      defaultPaint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      defaultPaint,
      oldLayer: _clip.layer,
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _overflows ? Offset.zero & size : null;

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
