import 'dart:math' as math;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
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
/// ellipsize. Where a share would leave no room for a glyph and an ellipsis,
/// the leading steps give way to one "…" mark, and the current page always
/// shows. The mark takes no press; the steps behind it still read to
/// assistive technology and still take keyboard focus, which rings the
/// mark. Chevrons point toward the current page and mirror in right-to-left
/// text; assistive technology skips them.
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
    final highContrast = fortalThemeHighContrast(context);

    final trail = _Trail(
      gap: fontSize * 6 / 13,
      glyph: MediaQuery.textScalerOf(context).scale(fontSize),
      mark: ExcludeSemantics(
        child: Padding(
          padding: _inset,
          child: StyledText(
            '…',
            style: fortalTextStyle(size: text).color(_mutedInk(highContrast)),
          ),
        ),
      ),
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
          : fortalTextStyle(
              size: size,
              truncate: true,
            ).color(_mutedInk(highContrast)),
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

/// The ink of a step on the way, and of the mark that stands for several.
Color _mutedInk(bool highContrast) =>
    highContrast ? FortalTokens.gray11() : FortalTokens.gray10();

/// The 6px step plus one: the 7px corner of a step's focus outline.
final _corner = ContextToken<Radius>(
  (context) => Radius.circular(FortalTokens.radius1.resolve(context).x + 1),
);

final _accentInk = fortalContrastLift(
  FortalTokens.accent11,
  FortalTokens.accent12,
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

/// How a trail fits a width.
///
/// `widths` has one entry per slot of the trail: steps at even indices, and
/// at odd ones the separators between them, each a chevron with the space
/// on both its sides. `collapsed` counts the steps one mark stands for.
/// Their widths are 0, and so are the separators between them; the separator
/// after the last of them stays, and follows the mark. `lead` counts the
/// steps that stay ahead of the mark, and is 0 when nothing collapses.
@visibleForTesting
typedef TrailFit = ({List<double> widths, int lead, int collapsed});

/// Fits the [natural] slot widths of a trail into [available].
///
/// A trail that fits keeps [natural]. Past that the separators keep their
/// widths and the steps take fair shares of the rest, shortest first. A step
/// cut narrower than [floor], the least that shows a glyph and an ellipsis,
/// would paint nothing, so where a share falls under it the steps collapse
/// one by one, from the start, into a mark [mark] wide, until every step
/// still showing reaches [floor] or none is left to collapse.
///
/// A leading step no wider than the mark stays ahead of it: the mark in its
/// place would take as much room. The last step, the current page, never
/// collapses: when nothing else can, it takes what is left, however little.
/// The widths and the mark stay within [available] unless what cannot shrink
/// is wider.
@visibleForTesting
TrailFit fitTrail(
  List<double> natural,
  double available, {
  required double floor,
  required double mark,
}) {
  final total = natural.fold(0.0, (sum, width) => sum + width);
  if (total <= available) return (widths: natural, lead: 0, collapsed: 0);

  final last = natural.length ~/ 2;
  var lead = 0;
  while (lead < last && natural[2 * lead] <= mark) {
    lead++;
  }
  for (var collapsed = 0; ; collapsed++) {
    final widths = [
      for (final (index, width) in natural.indexed)
        _shows(index, lead, collapsed) ? width : 0.0,
    ];
    var remaining = available - (collapsed > 0 ? mark : 0);
    for (var index = 1; index < widths.length; index += 2) {
      remaining -= widths[index];
    }
    final steps = [
      for (var index = 0; index < natural.length; index += 2)
        if (_shows(index, lead, collapsed)) index,
    ]..sort((a, b) => natural[a].compareTo(natural[b]));
    for (final (order, index) in steps.indexed) {
      final share = math.max(0.0, remaining) / (steps.length - order);
      widths[index] = math.min(natural[index], share);
      remaining -= widths[index];
    }

    final legible = steps.every(
      (index) => widths[index] >= math.min(natural[index], floor),
    );
    if (legible || lead + collapsed == last) {
      return (
        widths: widths,
        lead: collapsed > 0 ? lead : 0,
        collapsed: collapsed,
      );
    }
  }
}

/// Whether the step or separator at [index] keeps its place in the line when
/// the mark follows [lead] steps and stands for the next [collapsed]: those
/// leading steps with their separators, and everything from the separator
/// after the last collapsed step on.
bool _shows(int index, int lead, int collapsed) =>
    index < 2 * lead || index >= 2 * (lead + collapsed) - 1;

/// Lays out alternating steps and chevrons on one centered line, [gap]
/// apart, with [mark] among them when steps collapse.
///
/// A [Row] of flexible steps would split the width evenly and ellipsize a
/// long step beside a short one even when the whole trail fits. This keeps
/// every child at its natural width while they fit, and otherwise fits them
/// as [fitTrail] says.
class _Trail extends MultiChildRenderObjectWidget {
  _Trail({
    required this.gap,
    required this.glyph,
    required Widget mark,
    required List<Widget> children,
  }) : super(children: [...children, mark]);

  final double gap;

  /// The width one glyph of a step needs: its font size, text scaling
  /// included.
  final double glyph;

  @override
  MultiChildRenderObjectElement createElement() => _TrailElement(this);

  @override
  _RenderTrail createRenderObject(BuildContext context) =>
      _RenderTrail(gap, glyph, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTrail renderObject) =>
      renderObject
        ..gap = gap
        ..glyph = glyph
        ..textDirection = Directionality.of(context);
}

class _TrailElement extends MultiChildRenderObjectElement {
  _TrailElement(_Trail super.widget);

  /// Finders and the widget inspector pass over what the trail leaves out.
  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    final trail = renderObject as _RenderTrail;
    for (final (index, child) in children.indexed) {
      if (!trail._leftOut(index)) visitor(child);
    }
  }
}

class _TrailParentData extends ContainerBoxParentData<RenderBox> {}

/// Its last child is the mark; the ones before it alternate steps and
/// chevrons.
///
/// A mark that does not show and a chevron between collapsed steps are left
/// out of layout, painting, hit testing and semantics, as an overlay leaves
/// out the routes under an opaque one: with a size they would still read as
/// text on the page to anything that walks the render tree.
class _RenderTrail extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TrailParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TrailParentData> {
  _RenderTrail(this._gap, this._glyph, this._textDirection);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _glyph;
  set glyph(double value) {
    if (value == _glyph) return;
    _glyph = value;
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

  /// The steps and chevrons, without the mark.
  List<RenderBox> get _links => getChildrenAsList()..removeLast();

  RenderBox get _mark => lastChild!;

  /// A trail of several steps narrows to the mark, one chevron and a current
  /// page ellipsized to nothing. A single step ellipsizes to nothing alone.
  /// Steps narrower than the mark never collapse into it, so their whole
  /// trail can be narrower than that: its full width is then the least.
  @override
  double computeMinIntrinsicWidth(double height) {
    final links = _links;
    if (links.length < 2) return 0;

    return math.min(
      _mark.getMinIntrinsicWidth(height) +
          links[1].getMinIntrinsicWidth(height) +
          2 * _gap,
      computeMaxIntrinsicWidth(height),
    );
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final links = _links;

    return links.fold(
      _gap * math.max(0, links.length - 1),
      (sum, child) => sum + child.getMaxIntrinsicWidth(height),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _links.fold(
    0,
    (tallest, child) =>
        math.max(tallest, child.getMaxIntrinsicHeight(double.infinity)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final plan = _plan(constraints);
    return _sizeAround(constraints, plan.fit, [
      for (final (index, child) in getChildrenAsList().indexed)
        _dryLayout(child, plan.constraints[index]),
    ]);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final children = getChildrenAsList();
    final plan = _plan(constraints);
    final sizes = [
      for (final (index, child) in children.indexed)
        _dryLayout(child, plan.constraints[index]),
    ];
    final height = _sizeAround(constraints, plan.fit, sizes).height;
    for (final (index, child) in children.indexed) {
      final childConstraints = plan.constraints[index];
      if (childConstraints == null) continue;
      final distance = child.getDryBaseline(childConstraints, baseline);
      if (distance != null) {
        return (height - sizes[index].height) / 2 + distance;
      }
    }

    return null;
  }

  static Size _dryLayout(RenderBox child, BoxConstraints? constraints) =>
      constraints == null ? Size.zero : child.getDryLayout(constraints);

  @override
  void performLayout() {
    final children = getChildrenAsList();
    final plan = _plan(constraints);
    for (final (index, child) in children.indexed) {
      final childConstraints = plan.constraints[index];
      if (childConstraints != null) {
        child.layout(childConstraints, parentUsesSize: true);
      }
    }
    _lead = plan.fit.lead;
    _collapsed = plan.fit.collapsed;
    size = _sizeAround(constraints, plan.fit, [
      for (final (index, child) in children.indexed)
        plan.constraints[index] == null ? Size.zero : child.size,
    ]);

    void place(RenderBox child, double start) =>
        (child.parentData! as _TrailParentData).offset = Offset(
          _textDirection == TextDirection.ltr
              ? start
              : size.width - start - child.size.width,
          (size.height - child.size.height) / 2,
        );

    var start = 0.0;
    for (final (index, child) in _links.indexed) {
      if (_collapsed > 0 && index == 2 * _lead) {
        // The mark and the steps it stands for share one place.
        place(_mark, start);
        for (var step = 0; step < _collapsed; step++) {
          place(children[index + 2 * step], start);
        }
        start += _mark.size.width + _gap;
      }
      if (_shows(index, _lead, _collapsed)) {
        place(child, start);
        start += child.size.width + _gap;
      }
    }
    // Chevrons and gaps never shrink, so a narrow enough box overflows.
    // Shares that fill the trail can add up a float's last digit over it.
    _overflows = start - _gap > size.width + precisionErrorTolerance;
  }

  /// How many steps stay ahead of the mark and how many it stands for, as of
  /// the last layout.
  int _lead = 0;
  int _collapsed = 0;

  /// Whether the child at [index] is left out of the trail: a mark that does
  /// not show, or a chevron between collapsed steps.
  bool _leftOut(int index) => index == childCount - 1
      ? _collapsed == 0
      : index.isOdd && !_shows(index, _lead, _collapsed);

  /// How the trail fits [constraints], and each child's constraints then, at
  /// most the trail's height: none for a child left out of layout.
  ({TrailFit fit, List<BoxConstraints?> constraints}) _plan(
    BoxConstraints constraints,
  ) {
    final mark = _mark.getMaxIntrinsicWidth(double.infinity);
    final natural = [
      for (final child in _links) child.getMaxIntrinsicWidth(double.infinity),
    ];
    final fit = fitTrail(
      [
        for (final (index, width) in natural.indexed)
          index.isEven ? width : width + 2 * _gap,
      ],
      constraints.maxWidth,
      // One glyph beside the ellipsis, in a step's inset: the mark is the
      // ellipsis in that inset.
      floor: mark + _glyph,
      mark: mark,
    );
    final height = constraints.maxHeight;

    return (
      fit: fit,
      constraints: [
        for (final (index, width) in natural.indexed)
          if (_shows(index, fit.lead, fit.collapsed))
            BoxConstraints(
              maxWidth: index.isOdd ? width : fit.widths[index],
              maxHeight: height,
            )
          else if (index.isOdd)
            null
          else
            // As wide as the mark, a collapsed step keeps a place for its
            // focus ring and its semantics node: on the mark.
            BoxConstraints(minWidth: mark, maxWidth: mark, maxHeight: height),
        fit.collapsed > 0 ? BoxConstraints(maxHeight: height) : null,
      ],
    );
  }

  /// The trail around children of [sizes]: the widths and gaps of the ones
  /// that show, and the tallest step or chevron.
  Size _sizeAround(BoxConstraints constraints, TrailFit fit, List<Size> sizes) {
    final shown = [
      if (fit.collapsed > 0) sizes.last,
      for (final (index, size) in sizes.indexed.take(sizes.length - 1))
        if (_shows(index, fit.lead, fit.collapsed)) size,
    ];

    return constraints.constrain(
      Size(
        shown.fold(
          _gap * math.max(0, shown.length - 1),
          (sum, size) => sum + size.width,
        ),
        sizes
            .take(sizes.length - 1)
            .fold(0, (tallest, size) => math.max(tallest, size.height)),
      ),
    );
  }

  /// The first step's baseline, as a row's first baseline is its first
  /// item's: the chevron glyphs sit on their own. A child left out of layout
  /// has none to ask for, so an empty trail, whose only child is the hidden
  /// mark, has no baseline.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    for (final (index, child) in getChildrenAsList().indexed) {
      if (_leftOut(index)) continue;
      final distance = child.getDistanceToActualBaseline(baseline);
      if (distance != null) {
        return (child.parentData! as _TrailParentData).offset.dy + distance;
      }
    }

    return null;
  }

  /// The mark and the steps under it take no pointer.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final (index, child) in _links.indexed.toList().reversed) {
      if (!_shows(index, _lead, _collapsed)) continue;
      final offset = (child.parentData! as _TrailParentData).offset;
      final hit = result.addWithPaintOffset(
        offset: offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }

    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (final (index, child) in getChildrenAsList().indexed) {
      if (!_leftOut(index)) visitor(child);
    }
  }

  /// Whether the children are wider than the box.
  bool _overflows = false;

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_overflows) {
      _clip.layer = null;
      _paintChildren(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      _paintChildren,
      oldLayer: _clip.layer,
    );
  }

  /// Paints what shows. A collapsed step paints only outside its own box,
  /// where its focus ring draws around the mark: a label short enough to fit
  /// the mark's width would otherwise show over it.
  void _paintChildren(PaintingContext context, Offset offset) {
    for (final (index, child) in getChildrenAsList().indexed) {
      if (_leftOut(index)) continue;
      final at = offset + (child.parentData! as _TrailParentData).offset;
      if (index.isOdd || _shows(index, _lead, _collapsed)) {
        context.paintChild(child, at);
        continue;
      }
      final box = Offset.zero & child.size;
      final around = box.inflate(box.height);
      context.pushClipPath(
        needsCompositing,
        at,
        around,
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(around)
          ..addRect(box),
        (context, offset) => context.paintChild(child, offset),
      );
    }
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
