import 'dart:ui' show PointerDeviceKind, SemanticsAction;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart' show NakedResizablePanels;
import 'package:remix/remix.dart';
import 'package:remix/src/rendering/remix_box_effects.dart';

const _frame = Color(0xFF101010);
const _line = Color(0xFF202020);
const _lineHover = Color(0xFF303030);
const _lineFocus = Color(0xFF404040);
const _linePressed = Color(0xFF505050);
const _lineCollapsed = Color(0xFF606060);
const _grip = Color(0xFF707070);
const _tab = Color(0xFF808080);

const _linear200 = CurveAnimationConfig(
  duration: Duration(milliseconds: 200),
  curve: Curves.linear,
);
const _linear400 = CurveAnimationConfig(
  duration: Duration(milliseconds: 400),
  curve: Curves.linear,
);

ResizablePanelsStyler _style({
  AnimationConfig? resizeMotion,
  AnimationConfig? collapseMotion,
  double? handleExtent,
}) {
  var style = ResizablePanelsStyler()
      .color(_frame)
      .handle(
        ResizableHandleStyler()
            .color(_line)
            .grip(BoxStyler().width(4).height(32).color(_grip))
            .restore(BoxStyler().width(18).height(40).color(_tab))
            .restoreGap(5)
            .restoreIcon(IconStyler().size(14))
            .onHovered(ResizableHandleStyler().color(_lineHover))
            .onFocusVisible(ResizableHandleStyler().color(_lineFocus))
            .onPressed(ResizableHandleStyler().color(_linePressed))
            .onCollapsed(ResizableHandleStyler().color(_lineCollapsed)),
      );
  if (resizeMotion != null) style = style.resizeMotion(resizeMotion);
  if (collapseMotion != null) style = style.collapseMotion(collapseMotion);
  if (handleExtent != null) style = style.handleExtent(handleExtent);

  return style;
}

Key _paneKey(int index) => ValueKey('pane-$index');

RemixResizablePanel _panel(
  int index, {
  double min = 0,
  bool collapsible = false,
  Widget? child,
}) => RemixResizablePanel(
  semanticLabel: 'Pane $index',
  minSize: min,
  collapsible: collapsible,
  child: KeyedSubtree(key: _paneKey(index), child: child ?? const SizedBox()),
);

class _Harness extends StatefulWidget {
  const _Harness({
    super.key,
    required this.panels,
    this.style,
    this.sizes,
    this.initialSizes,
    this.acceptChanges = true,
    this.enabled = true,
    this.axis = Axis.horizontal,
    this.direction = TextDirection.ltr,
    this.reduceMotion = false,
    this.size = const Size(401, 200),
  });

  final List<RemixResizablePanel> panels;
  final ResizablePanelsStyler? style;
  final List<double>? sizes;
  final List<double>? initialSizes;
  final bool acceptChanges;
  final bool enabled;
  final Axis axis;
  final TextDirection direction;
  final bool reduceMotion;
  final Size size;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late List<double>? sizes = widget.sizes;
  final calls = <String>[];

  void setSizes(List<double> next) => setState(() => sizes = next);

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
          child: Center(
            child: SizedBox.fromSize(
              size: widget.size,
              child: RemixResizablePanels(
                semanticLabel: 'Workspace',
                style: widget.style ?? _style(),
                panels: widget.panels,
                sizes: sizes,
                initialSizes: widget.initialSizes,
                enabled: widget.enabled,
                direction: widget.axis,
                onResizeStart: (handle) => calls.add('start $handle'),
                onResizeEnd: (handle) => calls.add('end $handle'),
                onSizesChanged: (next) {
                  calls.add(
                    'sizes ${next.map((s) => (s * 400).round()).join(',')}',
                  );
                  if (widget.sizes != null && widget.acceptChanges) {
                    setState(() => sizes = next);
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final _group = find.byType(NakedResizablePanels);

/// The extent of each pane along the group's axis, to a thousandth.
List<double> _extents(WidgetTester tester, {Axis axis = Axis.horizontal}) => [
  for (final box in tester.renderObjectList<RenderBox>(
    find.descendant(of: _group, matching: find.byType(ClipRect)),
  ))
    ((axis == Axis.horizontal ? box.size.width : box.size.height) * 1000)
            .round() /
        1000,
];

/// Where a linear glide of [totalMs] from [from] to [to] is, [ms] after its
/// first tick. A glide starts one frame in.
double _linear(double from, double to, double ms, double totalMs) =>
    from + (to - from) * ((ms + 1000 / 60) / totalMs).clamp(0, 1);

final _lineFinder = find.descendant(
  of: _group,
  matching: find.byType(RemixBoxAdapter),
);

Color? _lineColor(WidgetTester tester) =>
    (tester.widget<RemixBoxAdapter>(_lineFinder).styleSpec.spec.decoration
            as BoxDecoration?)
        ?.color;

Finder _boxColored(Color color) => find.descendant(
  of: _group,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Box &&
        (widget.styleSpec?.spec.decoration as BoxDecoration?)?.color == color,
  ),
);

Future<void> _tabToHandle(WidgetTester tester) async {
  Focus.of(tester.element(_lineFinder.first)).requestFocus();
  await tester.pump();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  final panels = [_panel(0), _panel(1)];
  List<RemixResizablePanel> collapsiblePanels() => [
    _panel(
      0,
      min: 80,
      collapsible: true,
      child: Semantics(label: 'Inbox', child: const SizedBox.expand()),
    ),
    _panel(1, min: 80),
  ];

  testWidgets('draws the frame, a one pixel line and a centred grip', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(panels: panels, initialSizes: const [1, 3]),
    );

    expect(_extents(tester), [100, 300]);
    final frame = tester.widget<RemixBoxAdapter>(
      find.byType(RemixBoxAdapter).first,
    );
    expect((frame.styleSpec.spec.decoration! as BoxDecoration).color, _frame);

    expect(
      tester.getRect(_lineFinder),
      const Rect.fromLTWH(199.5 + 100, 200, 1, 200),
    );
    expect(_lineColor(tester), _line);
    expect(
      tester.getRect(_boxColored(_grip)),
      const Rect.fromLTWH(199.5 + 100.5 - 2, 300 - 16, 4, 32),
    );
    expect(_boxColored(_tab), findsNothing);
  });

  testWidgets('the pointer target is 24 wide and handleExtent sets the gap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        panels: panels,
        style: _style(handleExtent: 5),
        size: const Size(405, 200),
      ),
    );

    expect(_extents(tester), [200, 200]);
    expect(tester.getSize(_lineFinder).width, 5);
    expect(
      tester.getSize(
        find.descendant(of: _group, matching: find.byType(GestureDetector)),
      ),
      const Size(24, 200),
    );
  });

  testWidgets('a handle resolves hover, focus and drag styles', (tester) async {
    await tester.pumpWidget(_Harness(panels: panels));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    await gesture.moveTo(tester.getCenter(_lineFinder));
    await tester.pump();
    expect(_lineColor(tester), _lineHover);

    // A press alone is not a drag.
    await gesture.down(tester.getCenter(_lineFinder));
    await tester.pump();
    expect(_lineColor(tester), _lineHover);

    await gesture.moveBy(const Offset(10, 0));
    await tester.pump();
    expect(_lineColor(tester), _linePressed);

    // Far outside the handle, the drag still owns the pressed look.
    await gesture.moveBy(const Offset(50, 120));
    await tester.pump();
    expect(_lineColor(tester), _linePressed);
    expect(_extents(tester), [260, 140]);

    await gesture.up();
    await gesture.moveTo(Offset.zero);
    await tester.pump();
    expect(_lineColor(tester), _line);
  });

  testWidgets('Tab shows the focus-visible style on the handle', (
    tester,
  ) async {
    final inside = FocusNode();
    addTearDown(inside.dispose);
    await tester.pumpWidget(
      _Harness(
        panels: [
          _panel(
            0,
            child: Focus(focusNode: inside, child: const SizedBox()),
          ),
          _panel(1),
        ],
      ),
    );
    inside.requestFocus();
    await tester.pump();
    await _press(tester, LogicalKeyboardKey.tab);

    expect(_lineColor(tester), _lineFocus);

    // A click keeps focus on the handle without the keyboard indicator.
    await tester.tapAt(tester.getCenter(_lineFinder));
    await tester.pump();
    expect(_lineColor(tester), _line);
  });

  testWidgets('a drag follows the pointer without gliding', (tester) async {
    final harness = GlobalKey<_HarnessState>();
    await tester.pumpWidget(
      _Harness(
        key: harness,
        panels: panels,
        style: _style(resizeMotion: _linear200),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(_lineFinder),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(_extents(tester), [240, 160]);

    await gesture.up();
    await tester.pump();
    expect(harness.currentState!.calls, ['start 0', 'sizes 240,160', 'end 0']);
    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final (change, updated) in [
    ('disabling the group', _Harness(panels: panels, enabled: false)),
    ('removing the handle', _Harness(panels: [_panel(0)])),
  ]) {
    testWidgets('$change ends an active drag once', (tester) async {
      await tester.pumpWidget(_Harness(panels: panels));
      final calls = tester.state<_HarnessState>(find.byType(_Harness)).calls;
      final gesture = await tester.startGesture(tester.getCenter(_lineFinder));
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(10, 0));
      await tester.pump();
      expect(calls, ['start 0', 'sizes 230,170', 'sizes 240,160']);
      expect(_extents(tester), [240, 160]);

      await tester.pumpWidget(updated);
      final error = tester.takeException();
      final afterUpdate = List.of(calls);

      await gesture.moveBy(const Offset(40, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(error, isNull);
      expect(afterUpdate, [
        'start 0',
        'sizes 230,170',
        'sizes 240,160',
        'end 0',
      ]);
      expect(calls, afterUpdate);
      expect(_extents(tester), updated.enabled ? [401] : [240, 160]);
    });
  }

  testWidgets('an arrow key glides the panes on resizeMotion', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _Harness(
        panels: panels,
        style: _style(resizeMotion: _linear200),
      ),
    );
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);

    // The value a screen reader hears is where the handle is heading.
    expect(find.semantics.byLabel('Pane 0').evaluate().single.value, '54%');
    expect(
      _extents(tester)[0],
      moreOrLessEquals(_linear(200, 216, 0, 200), epsilon: 0.01),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(
      _extents(tester)[0],
      moreOrLessEquals(_linear(200, 216, 100, 200), epsilon: 0.01),
    );
    expect(
      _extents(tester)[1],
      moreOrLessEquals(_linear(200, 184, 100, 200), epsilon: 0.01),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(_extents(tester), [216, 184]);
    expect(tester.hasRunningAnimations, isFalse);
    semantics.dispose();
  });

  testWidgets('a second key press retargets from where the panes are', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        panels: panels,
        style: _style(resizeMotion: _linear200),
      ),
    );
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 100));
    final turn = _linear(200, 216, 100, 200);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(
      _extents(tester)[0],
      moreOrLessEquals(_linear(turn, 232, 0, 200), epsilon: 0.01),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(
      _extents(tester)[0],
      moreOrLessEquals(_linear(turn, 232, 100, 200), epsilon: 0.01),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(_extents(tester), [232, 168]);
  });

  testWidgets('a spring keeps its velocity when it is retargeted', (
    tester,
  ) async {
    const description = SpringDescription(
      mass: 1,
      stiffness: 300,
      damping: 34.641016,
    );
    const lead = 1 / 60;
    await tester.pumpWidget(
      _Harness(
        panels: panels,
        style: _style(
          resizeMotion: const SpringAnimationConfig(spring: description),
        ),
      ),
    );
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 80));
    final first = SpringSimulation(description, 200, 216, 0);
    expect(
      _extents(tester)[0],
      moreOrLessEquals(first.x(lead + 0.08), epsilon: 0.01),
    );

    // The second spring starts where the first one is, at its speed. One
    // restarted from rest would trail this by more than a pixel.
    await _press(tester, LogicalKeyboardKey.arrowRight);
    final second = SpringSimulation(
      description,
      first.x(lead + 0.08),
      232,
      first.dx(lead + 0.08),
    );
    expect(
      _extents(tester)[0],
      moreOrLessEquals(second.x(lead), epsilon: 0.01),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      _extents(tester)[0],
      moreOrLessEquals(second.x(lead + 0.016), epsilon: 0.01),
    );

    await tester.pumpAndSettle();
    expect(_extents(tester)[0], moreOrLessEquals(232, epsilon: 0.01));
  });

  testWidgets('reduced motion moves the panes at once', (tester) async {
    await tester.pumpWidget(
      _Harness(
        panels: collapsiblePanels(),
        style: _style(resizeMotion: _linear200, collapseMotion: _linear400),
        reduceMotion: true,
      ),
    );
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(_extents(tester), [216, 184]);

    await _press(tester, LogicalKeyboardKey.enter);
    expect(_extents(tester), [0, 400]);
  });

  testWidgets('without motion in the style the panes move at once', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(panels: panels));
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);

    expect(_extents(tester), [216, 184]);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('hiding a pane glides on collapseMotion and fades its content '
      'with the room left', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _Harness(
        panels: collapsiblePanels(),
        style: _style(resizeMotion: _linear200, collapseMotion: _linear400),
      ),
    );
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.enter);

    double opacity() => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.byKey(_paneKey(0)),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;

    await tester.pump(const Duration(milliseconds: 200));
    final wide = _linear(200, 0, 200, 400);
    expect(wide, greaterThan(80));
    expect(_extents(tester)[0], moreOrLessEquals(wide, epsilon: 0.01));
    expect(opacity(), 1);

    await tester.pump(const Duration(milliseconds: 120));
    final squeezed = _linear(200, 0, 320, 400);
    expect(_extents(tester)[0], moreOrLessEquals(squeezed, epsilon: 0.01));
    expect(opacity(), moreOrLessEquals(squeezed / 80, epsilon: 0.001));
    // The content keeps its minimum width and slides out under the clip.
    expect(tester.getSize(find.byKey(_paneKey(0))).width, 80);
    expect(
      tester.getTopRight(find.byKey(_paneKey(0))).dx,
      moreOrLessEquals(199.5 + squeezed, epsilon: 0.01),
    );

    await tester.pump(const Duration(milliseconds: 80));
    expect(_extents(tester), [0, 400]);
    expect(opacity(), 0);
    expect(find.semantics.byLabel('Inbox'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a pane coming back is in the semantics tree from the first '
      'frame of its fade', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final reduceMotion in [false, true]) {
      await tester.pumpWidget(
        _Harness(
          key: ValueKey(reduceMotion),
          panels: collapsiblePanels(),
          initialSizes: const [0, 1],
          style: _style(collapseMotion: _linear400),
          reduceMotion: reduceMotion,
        ),
      );
      expect(find.semantics.byLabel('Inbox'), findsNothing);

      tester.semantics.performAction(
        find.semantics.byLabel('Pane 0'),
        SemanticsAction.expand,
      );
      await tester.pump();

      expect(find.semantics.byLabel('Inbox'), findsOne);
      expect(
        _extents(tester)[0],
        reduceMotion
            ? 80
            : moreOrLessEquals(_linear(0, 80, 0, 400), epsilon: 0.01),
      );
      await tester.pumpAndSettle();
      expect(_extents(tester), [80, 320]);
    }
    semantics.dispose();
  });

  testWidgets('a hidden pane swaps the grip for a restore tab on the shown '
      'side', (tester) async {
    await tester.pumpWidget(
      _Harness(panels: collapsiblePanels(), initialSizes: const [0, 1]),
    );

    expect(_lineColor(tester), _lineCollapsed);
    expect(_boxColored(_grip), findsNothing);
    expect(tester.getRect(_lineFinder).left, 199.5);
    // 5 from the line, 18 wide: inside the 24 pixel target.
    expect(
      tester.getRect(_boxColored(_tab)),
      const Rect.fromLTWH(199.5 + 5, 300 - 20, 18, 40),
    );
    final flip = tester.widget<Transform>(
      find.descendant(of: _boxColored(_tab), matching: find.byType(Transform)),
    );
    // Points toward the end, where the handle goes when the pane returns.
    expect(flip.transform.storage[0], 1);

    await tester.tap(_boxColored(_tab));
    await tester.pump();
    expect(_extents(tester), [80, 320]);
    expect(_boxColored(_tab), findsNothing);
    expect(_boxColored(_grip), findsOneWidget);
  });

  testWidgets('the restore tab mirrors in right-to-left and for the pane '
      'after', (tester) async {
    await tester.pumpWidget(
      _Harness(
        panels: collapsiblePanels(),
        initialSizes: const [0, 1],
        direction: TextDirection.rtl,
      ),
    );
    expect(
      tester.getRect(_boxColored(_tab)),
      const Rect.fromLTWH(199.5 + 401 - 5 - 18, 300 - 20, 18, 40),
    );
    Transform flip() => tester.widget<Transform>(
      find.descendant(of: _boxColored(_tab), matching: find.byType(Transform)),
    );
    expect(flip().transform.storage[0], -1);

    await tester.pumpWidget(
      _Harness(
        key: UniqueKey(),
        panels: [_panel(0, min: 80), _panel(1, min: 80, collapsible: true)],
        initialSizes: const [1, 0],
      ),
    );
    expect(
      tester.getRect(_boxColored(_tab)),
      const Rect.fromLTWH(199.5 + 401 - 5 - 18, 300 - 20, 18, 40),
    );
    expect(flip().transform.storage[0], -1);
  });

  testWidgets('caller-owned sizes glide when the caller changes them and '
      'stay when it declines', (tester) async {
    final harness = GlobalKey<_HarnessState>();
    await tester.pumpWidget(
      _Harness(
        key: harness,
        panels: panels,
        sizes: const [1, 1],
        acceptChanges: false,
        style: _style(resizeMotion: _linear200),
      ),
    );
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 200));
    expect(harness.currentState!.calls, ['sizes 216,184']);
    expect(_extents(tester), [200, 200]);

    harness.currentState!.setSizes(const [3, 1]);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      _extents(tester)[0],
      moreOrLessEquals(_linear(200, 300, 100, 200), epsilon: 0.01),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(_extents(tester), [300, 100]);
  });

  testWidgets('a vertical group turns the handle and uses Up and Down', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        panels: collapsiblePanels(),
        axis: Axis.vertical,
        size: const Size(200, 401),
      ),
    );
    expect(_extents(tester, axis: Axis.vertical), [200, 200]);
    expect(
      tester.getRect(_lineFinder),
      const Rect.fromLTWH(300, 99.5 + 200, 200, 1),
    );
    expect(tester.getRect(_boxColored(_grip)).size, const Size(32, 4));

    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_extents(tester, axis: Axis.vertical), [216, 184]);

    await _press(tester, LogicalKeyboardKey.enter);
    expect(
      tester.getRect(_boxColored(_tab)),
      const Rect.fromLTWH(400 - 20, 99.5 + 5, 40, 18),
    );
  });

  testWidgets('in right-to-left the first pane and its arrows mirror', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        panels: panels,
        initialSizes: const [1, 3],
        direction: TextDirection.rtl,
      ),
    );
    expect(tester.getRect(_lineFinder).left, 199.5 + 300);
    expect(tester.getTopLeft(find.byKey(_paneKey(0))).dx, 199.5 + 301);

    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowLeft);
    expect(_extents(tester), [116, 284]);
  });

  testWidgets('one adjustable node per handle under the named group', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _Harness(
        panels: [_panel(0), _panel(1), _panel(2)],
        size: const Size(302, 100),
      ),
    );

    expect(find.semantics.byLabel('Workspace'), findsOne);
    final handles = find.semantics.byFlag(SemanticsFlag.isSlider);
    expect(handles, findsNWidgets(2));
    expect(
      find.semantics.byLabel('Pane 1').evaluate().single,
      matchesSemantics(
        isSlider: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        label: 'Pane 1',
        value: '33%',
        increasedValue: '39%',
        decreasedValue: '28%',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('a formatter from the public library words the value', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    String format(NakedResizableHandleState handle) =>
        handle.collapsed == NakedResizablePanelSide.before
        ? 'Hidden'
        : '${(handle.value * 400).round()} pixels';
    final NakedResizableSemanticFormatter formatter = format;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (context, _) => Center(
          child: SizedBox(
            width: 401,
            height: 200,
            child: RemixResizablePanels(
              panels: collapsiblePanels(),
              semanticFormatter: formatter,
              style: _style(),
            ),
          ),
        ),
      ),
    );
    expect(
      find.semantics.byLabel('Pane 0').evaluate().single.value,
      '200 pixels',
    );

    tester.semantics.performAction(
      find.semantics.byLabel('Pane 0'),
      SemanticsAction.collapse,
    );
    await tester.pump();
    expect(find.semantics.byLabel('Pane 0').evaluate().single.value, 'Hidden');
    semantics.dispose();
  });

  testWidgets('removing the group mid-glide stops its ticker', (tester) async {
    await tester.pumpWidget(
      _Harness(
        panels: panels,
        style: _style(resizeMotion: _linear200),
      ),
    );
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a changed pane count restarts from equal shares', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(panels: panels));
    await _tabToHandle(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(_extents(tester), [216, 184]);

    await tester.pumpWidget(
      _Harness(
        panels: [_panel(0), _panel(1), _panel(2)],
        size: const Size(302, 200),
      ),
    );
    expect(_extents(tester), [100, 100, 100]);
  });
}
