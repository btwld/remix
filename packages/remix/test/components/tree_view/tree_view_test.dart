import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';

const _rest = Color(0xFF101010);
const _hover = Color(0xFF202020);
const _selected = Color(0xFF303030);
const _focus = Color(0xFF404040);
const _fill = Color(0xFF00C800);
const _folder = Color(0xFF0000C8);
const _open = Color(0xFFC80000);
const _guide = Color(0xFFC8C800);

const _nodes = [
  RemixTreeNode(
    value: 'src',
    label: 'src',
    children: [
      RemixTreeNode(
        value: 'components',
        label: 'components',
        children: [RemixTreeNode(value: 'button', label: 'button.dart')],
      ),
      RemixTreeNode(value: 'app', label: 'app.dart'),
    ],
  ),
  RemixTreeNode(value: 'readme', label: 'README.md'),
  RemixTreeNode(value: 'secret', label: 'secret.env', enabled: false),
];

const _rowMotion = TreeViewRowMotion(
  size: CurveAnimationConfig(
    duration: Duration(milliseconds: 300),
    curve: Curves.linear,
  ),
  enter: CurveAnimationConfig(
    duration: Duration(milliseconds: 100),
    curve: Curves.linear,
  ),
  exit: CurveAnimationConfig(
    duration: Duration(milliseconds: 100),
    curve: Curves.linear,
  ),
  enterOffset: -6,
  exitOffset: -4,
  stagger: Duration(milliseconds: 40),
);

TreeViewStyler _style({
  bool withFill = false,
  TreeViewRowMotion? rowMotion,
  AnimationConfig? disclosureMotion,
}) {
  var style = TreeViewStyler()
      .indent(18)
      .item(
        TreeViewItemStyler()
            .container(
              BoxStyler().height(36).padding(.horizontal(10)).color(_rest),
            )
            .spacing(8)
            .disclosure(IconStyler().size(14))
            .icon(IconStyler().icon(const IconData(0xe001)).size(16))
            .guide(BoxStyler().width(1).color(_guide).margin(.vertical(4)))
            .onBranch(TreeViewItemStyler().icon(IconStyler().color(_folder)))
            .onExpanded(TreeViewItemStyler().icon(IconStyler().color(_open)))
            .onHovered(
              TreeViewItemStyler().container(BoxStyler().color(_hover)),
            )
            .onSelected(
              TreeViewItemStyler().container(BoxStyler().color(_selected)),
            )
            .onFocused(
              TreeViewItemStyler().container(BoxStyler().color(_focus)),
            ),
      );
  if (withFill) {
    style = TreeViewStyler()
        .item(TreeViewItemStyler().container(BoxStyler().height(36)))
        .selection(BoxStyler().color(_fill).margin(.only(top: 2)))
        .selectionMotion(
          const CurveAnimationConfig(
            duration: Duration(milliseconds: 200),
            curve: Curves.linear,
          ),
        );
  }
  if (rowMotion != null) style = style.rowMotion(rowMotion);
  if (disclosureMotion != null)
    style = style.disclosureMotion(disclosureMotion);
  return style;
}

final _boundary = GlobalKey();

class _Harness extends StatefulWidget {
  const _Harness({
    this.style,
    this.expanded = const {},
    this.selected,
    this.direction = TextDirection.ltr,
    this.reduceMotion = false,
  });

  final TreeViewStyler? style;
  final Set<String> expanded;
  final String? selected;
  final TextDirection direction;
  final bool reduceMotion;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late Set<String> expanded = widget.expanded;
  late String? selected = widget.selected;
  final calls = <String>[];

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: widget.reduceMotion),
        child: Directionality(
          textDirection: widget.direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: _boundary,
              child: SizedBox(
                width: 300,
                child: RemixTreeView<String>(
                  nodes: _nodes,
                  semanticLabel: 'Files',
                  style: widget.style ?? _style(),
                  expanded: expanded,
                  onExpandedChanged: (next) {
                    calls.add('expanded ${(next.toList()..sort())}');
                    setState(() => expanded = next);
                  },
                  selected: selected,
                  onSelected: (value) {
                    calls.add('selected $value');
                    setState(() => selected = value);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

_HarnessState _state(WidgetTester tester) =>
    tester.state<_HarnessState>(find.byType(_Harness));

Finder _row(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(Box)).first;

Color? _rowColor(WidgetTester tester, String label) {
  final box = tester.widget<Box>(_row(label));
  return (box.styleSpec!.spec.decoration as BoxDecoration?)?.color;
}

Color? _iconColor(WidgetTester tester, String label) {
  final icon = find.descendant(
    of: _row(label),
    matching: find.byWidgetPredicate(
      (widget) => widget is StyledIcon && widget.icon != null,
    ),
  );
  return tester.widget<StyledIcon>(icon).styleSpec!.spec.color;
}

/// The bounding box, in global coordinates, of the pixels [color] paints.
Future<Rect?> _paintedRect(WidgetTester tester, Color color) async {
  final origin = tester.getTopLeft(find.byKey(_boundary));
  final result = await tester.runAsync(() async {
    final render =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 2);
    final data = (await image.toByteData())!;
    var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
    final r = (color.r * 255).round(), g = (color.g * 255).round();
    final b = (color.b * 255).round();
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final i = (y * image.width + x) * 4;
        if (data.getUint8(i) == r &&
            data.getUint8(i + 1) == g &&
            data.getUint8(i + 2) == b &&
            data.getUint8(i + 3) == 255) {
          minX = math.min(minX, x);
          minY = math.min(minY, y);
          maxX = math.max(maxX, x);
          maxY = math.max(maxY, y);
        }
      }
    }
    return maxX < 0
        ? null
        : Rect.fromLTRB(minX / 2, minY / 2, (maxX + 1) / 2, (maxY + 1) / 2);
  });
  return result?.shift(origin);
}

final _growing = find.byWidgetPredicate(
  (widget) => widget is Align && widget.heightFactor != null,
);

double _rowHeight(WidgetTester tester, String label) => tester
    .getSize(find.ancestor(of: _row(label), matching: _growing).first)
    .height;

void main() {
  testWidgets('rows resolve hovered, selected, focused and disabled', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(selected: 'readme'));
    expect(_rowColor(tester, 'src'), _rest);
    expect(_rowColor(tester, 'README.md'), _selected);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('src')));
    await tester.pump();
    expect(_rowColor(tester, 'src'), _hover);

    await mouse.moveTo(tester.getCenter(find.text('secret.env')));
    await tester.pump();
    expect(_rowColor(tester, 'src'), _rest);
    expect(_rowColor(tester, 'secret.env'), _rest, reason: 'disabled');
    await mouse.removePointer();

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    Focus.of(tester.element(find.text('README.md'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_rowColor(tester, 'src'), _focus);
    expect(_rowColor(tester, 'README.md'), _selected);
  });

  testWidgets('branch and expanded variants restyle the icon', (tester) async {
    await tester.pumpWidget(const _Harness(expanded: {'src'}));
    expect(_iconColor(tester, 'src'), _open);
    expect(_iconColor(tester, 'components'), _folder);
    expect(_iconColor(tester, 'app.dart'), isNull);
  });

  testWidgets('content indents per level and mirrors under RTL', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(expanded: {'src', 'components'}));
    final src = tester.getTopLeft(find.text('src')).dx;
    expect(tester.getTopLeft(find.text('components')).dx - src, 18);
    expect(tester.getTopLeft(find.text('button.dart')).dx - src, 36);
    // 10 padding + 14 disclosure + 8 + 16 icon + 8.
    expect(src, 56);

    await tester.pumpWidget(
      const _Harness(
        expanded: {'src', 'components'},
        direction: TextDirection.rtl,
      ),
    );
    final end = tester.getTopRight(find.text('src')).dx;
    expect(300 - end, 56);
    expect(end - tester.getTopRight(find.text('button.dart')).dx, 36);
  });

  testWidgets('guides sit under the parent disclosure glyph', (tester) async {
    await tester.pumpWidget(const _Harness(expanded: {'src', 'components'}));
    await tester.pump();
    final guides = await _paintedRect(tester, _guide);
    expect(guides, isNotNull);
    // Depth 2 centers on x = 10 + 7; depth 3 on x = 10 + 18 + 7.
    expect(guides!.left, 16.5);
    expect(guides.right, 35.5);
    final components = tester.getRect(_row('components'));
    expect(guides.top, components.top + 4);

    final guide = find.descendant(
      of: _row('src'),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Box &&
            (widget.styleSpec?.spec.decoration as BoxDecoration?)?.color ==
                _guide,
      ),
    );
    expect(guide, findsNothing, reason: 'root rows draw no guide');
  });

  testWidgets('the disclosure glyph turns a quarter turn on its motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        style: _style(
          disclosureMotion: const CurveAnimationConfig(
            duration: Duration(milliseconds: 200),
            curve: Curves.linear,
          ),
        ),
      ),
    );
    double angle() {
      final transform = tester.widget<Transform>(
        find
            .descendant(of: _row('src'), matching: find.byType(Transform))
            .first,
      );
      return math.atan2(transform.transform[1], transform.transform[0]);
    }

    expect(angle(), 0);
    await tester.tap(find.text('src'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(angle(), closeTo(math.pi / 4, 0.01));
    await tester.pumpAndSettle();
    expect(angle(), closeTo(math.pi / 2, 0.001));

    await tester.pumpWidget(
      const _Harness(expanded: {'src'}, direction: TextDirection.rtl),
    );
    await tester.pumpAndSettle();
    expect(
      angle(),
      closeTo(-math.pi / 2, 0.001),
      reason: 'turns the other way',
    );
    expect(
      find.descendant(
        of: _row('src'),
        matching: find.byWidgetPredicate(
          (widget) => widget is Transform && widget.transform[0] == -1,
        ),
      ),
      findsOneWidget,
      reason: 'the glyph is mirrored',
    );
  });

  testWidgets('the selection fill glides between rows', (tester) async {
    await tester.pumpWidget(
      _Harness(style: _style(withFill: true), selected: 'src'),
    );
    await tester.pump();
    final src = tester.getRect(_row('src'));
    final first = await _paintedRect(tester, _fill);
    expect(first, Rect.fromLTRB(0, src.top + 2, 300, src.bottom));

    await tester.tap(find.text('README.md'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final readme = tester.getRect(_row('README.md'));
    final middle = await _paintedRect(tester, _fill);
    expect(middle!.top, closeTo((src.top + readme.top) / 2 + 2, 1));

    await tester.pumpAndSettle();
    final last = await _paintedRect(tester, _fill);
    expect(last, Rect.fromLTRB(0, readme.top + 2, 300, readme.bottom));
  });

  testWidgets('rows grow in with semantics from the first frame', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_Harness(style: _style(rowMotion: _rowMotion)));
    await tester.tap(find.text('src'));
    await tester.pump();
    expect(_rowHeight(tester, 'app.dart'), lessThan(0.1));
    expect(find.semantics.byLabel('app.dart'), findsOne);
    expect(find.semantics.byLabel('components'), findsOne);

    await tester.pump(const Duration(milliseconds: 50));
    double opacityOf(String label) => tester
        .widget<Opacity>(
          find.ancestor(of: _row(label), matching: find.byType(Opacity)).first,
        )
        .opacity;
    expect(opacityOf('components'), closeTo(0.5, 0.01));
    expect(opacityOf('app.dart'), closeTo(0.1, 0.01), reason: 'one step');

    await tester.pump(const Duration(milliseconds: 100));
    expect(_rowHeight(tester, 'app.dart'), closeTo(18, 0.5));
    final components = tester.widget<Opacity>(
      find
          .ancestor(of: _row('components'), matching: find.byType(Opacity))
          .first,
    );
    final app = tester.widget<Opacity>(
      find.ancestor(of: _row('app.dart'), matching: find.byType(Opacity)).first,
    );
    expect(components.opacity, 1);
    expect(app.opacity, closeTo(1.0, 0.01), reason: 'delayed 40 ms');
    expect(components.alwaysIncludeSemantics, isTrue);

    await tester.pumpAndSettle();
    expect(_growing, findsNothing);
    expect(tester.getSize(_row('app.dart')).height, 36);
    handle.dispose();
  });

  testWidgets('rows stay painted while they leave, then drop', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _Harness(
        style: _style(rowMotion: _rowMotion),
        expanded: const {'src'},
      ),
    );
    final readmeTop = tester.getTopLeft(find.text('README.md')).dy;
    await tester.tap(find.text('src'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('app.dart'), findsOneWidget);
    expect(find.semantics.byLabel('app.dart'), findsNothing);
    expect(_rowHeight(tester, 'app.dart'), closeTo(18, 0.5));
    expect(tester.getTopLeft(find.text('README.md')).dy, lessThan(readmeTop));

    await tester.pumpAndSettle();
    expect(find.text('app.dart'), findsNothing);
    expect(tester.getTopLeft(_row('README.md')).dy, 36);
    handle.dispose();
  });

  testWidgets('reduced motion shows rows at once with semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _Harness(style: _style(rowMotion: _rowMotion), reduceMotion: true),
    );
    await tester.tap(find.text('src'));
    await tester.pump();
    expect(find.semantics.byLabel('app.dart'), findsOne);
    expect(tester.getSize(_row('app.dart')).height, 36);
    expect(_growing, findsNothing);

    await tester.tap(find.text('src'));
    await tester.pump();
    expect(find.text('app.dart'), findsNothing);
    handle.dispose();
  });

  testWidgets('one semantics node per row, under a named list', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const _Harness(expanded: {'src'}, selected: 'app'));
    final tree = tester.getSemantics(find.bySemanticsLabel('Files'));
    expect(tree.role, SemanticsRole.list);
    final app = tester.getSemantics(find.bySemanticsLabel('app.dart'));
    expect(app.label, 'app.dart');
    expect(app.childrenCount, 0, reason: 'icon and label are excluded');
    expect(app.parent!.role, SemanticsRole.listItem);

    Focus.of(tester.element(find.text('app.dart'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(_state(tester).calls, ['expanded []']);
    handle.dispose();
  });
}
