import 'dart:ui' show PointerDeviceKind, SemanticsAction, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart';

const _group = Key('group');

Key _handleKey(int index) => ValueKey('handle-$index');
Key _paneKey(int index) => ValueKey('pane-$index');

// The keyed SizedBox marks the handle's bounds. Its parent handles gestures.
Finder _handleTarget(int index) => find.ancestor(
  of: find.byKey(_handleKey(index)),
  matching: find.byType(GestureDetector),
);

NakedResizablePanel _panel(
  int index, {
  double min = 0,
  double max = double.infinity,
  bool collapsible = false,
  Widget? child,
}) => NakedResizablePanel(
  semanticLabel: 'Pane $index',
  minSize: min,
  maxSize: max,
  collapsible: collapsible,
  child: KeyedSubtree(key: _paneKey(index), child: child ?? const SizedBox()),
);

class _Host extends StatefulWidget {
  const _Host({
    super.key,
    required this.panels,
    this.sizes,
    this.initialSizes,
    this.acceptChanges = true,
    this.direction = Axis.horizontal,
    this.textDirection = TextDirection.ltr,
    this.size = const Size(401, 200),
    this.enabled = true,
    this.log,
    this.layoutSizes,
    this.excludeSemantics = false,
    this.onState,
    this.onBubbledKey,
  });

  final List<NakedResizablePanel> panels;
  final List<double>? sizes;
  final List<double>? initialSizes;
  final bool acceptChanges;
  final Axis direction;
  final TextDirection textDirection;
  final Size size;
  final bool enabled;
  final List<String>? log;
  final List<double>? layoutSizes;
  final bool excludeSemantics;
  final void Function(NakedResizableHandleState state)? onState;
  final ValueChanged<LogicalKeyboardKey>? onBubbledKey;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<double>? sizes = widget.sizes;
  List<double>? last;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFF000000),
      builder: (context, _) => Directionality(
        textDirection: widget.textDirection,
        child: Focus(
          canRequestFocus: false,
          onKeyEvent: (_, event) {
            if (widget.onBubbledKey == null) return KeyEventResult.ignored;
            if (event is KeyDownEvent) widget.onBubbledKey!(event.logicalKey);

            return KeyEventResult.handled;
          },
          child: Center(
            child: SizedBox.fromSize(
              size: widget.size,
              child: NakedResizablePanels(
                key: _group,
                semanticLabel: 'Workspace',
                panels: widget.panels,
                sizes: sizes,
                initialSizes: widget.initialSizes,
                layoutSizes: widget.layoutSizes,
                direction: widget.direction,
                enabled: widget.enabled,
                excludeSemantics: widget.excludeSemantics,
                onResizeStart: (handle) => widget.log?.add('start $handle'),
                onResizeEnd: (handle) => widget.log?.add('end $handle'),
                onSizesChanged: (next) {
                  last = next;
                  widget.log?.add(
                    'sizes ${next.map((s) => (s * 400).round()).join(',')}',
                  );
                  if (widget.sizes != null && widget.acceptChanges) {
                    setState(() => sizes = next);
                  }
                },
                handleBuilder: (context, state) {
                  widget.onState?.call(state);

                  return SizedBox.expand(key: _handleKey(state.index));
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The extent of each pane along the group's axis, rounded.
List<int> _extents(WidgetTester tester, {Axis direction = Axis.horizontal}) => [
  for (final box in tester.renderObjectList<RenderBox>(
    find.descendant(of: find.byKey(_group), matching: find.byType(ClipRect)),
  ))
    (direction == Axis.horizontal ? box.size.width : box.size.height).round(),
];

Future<void> _focusHandle(WidgetTester tester, int index) async {
  Focus.of(tester.element(find.byKey(_handleKey(index)))).requestFocus();
  await tester.pump();
}

Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  LogicalKeyboardKey? modifier,
}) async {
  if (modifier != null) await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  if (modifier != null) await tester.sendKeyUpEvent(modifier);
  await tester.pump();
}

void main() {
  group('layout', () {
    testWidgets('shares fill the group around a one pixel gap', (tester) async {
      await tester.pumpWidget(
        _Host(panels: [_panel(0), _panel(1)], initialSizes: const [1, 3]),
      );

      expect(_extents(tester), [100, 300]);
      expect(tester.getTopLeft(find.byKey(_paneKey(1))).dx, 199.5 + 101);
    });

    testWidgets('panes default to equal shares', (tester) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1), _panel(2)],
          size: const Size(302, 100),
        ),
      );

      expect(_extents(tester), [100, 100, 100]);
    });

    testWidgets('a share below the minimum or above the maximum is fitted', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 120), _panel(1, max: 150), _panel(2)],
          initialSizes: const [1, 6, 1],
          size: const Size(402, 100),
        ),
      );

      expect(_extents(tester), [125, 150, 125]);
    });

    testWidgets('minimums shrink in proportion when the group is too small', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 300), _panel(1, min: 100)],
          size: const Size(201, 100),
        ),
      );

      expect(_extents(tester), [150, 50]);
    });

    testWidgets('shares survive a change of the group size', (tester) async {
      Widget host(double width) => _Host(
        panels: [_panel(0), _panel(1)],
        sizes: const [1, 3],
        size: Size(width, 100),
      );
      await tester.pumpWidget(host(401));
      await tester.pumpWidget(host(601));

      expect(_extents(tester), [150, 450]);
    });

    testWidgets('lays out vertically', (tester) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1)],
          initialSizes: const [1, 3],
          direction: Axis.vertical,
          size: const Size(200, 401),
        ),
      );

      expect(_extents(tester, direction: Axis.vertical), [100, 300]);
      expect(tester.getSize(find.byKey(_handleKey(0))), const Size(200, 24));
    });

    testWidgets('the first pane sits on the right in right-to-left', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1)],
          initialSizes: const [1, 3],
          textDirection: TextDirection.rtl,
        ),
      );

      expect(tester.getTopLeft(find.byKey(_paneKey(0))).dx, 199.5 + 301);
      expect(tester.getCenter(find.byKey(_handleKey(0))).dx, 199.5 + 300.5);
    });

    testWidgets('layoutSizes place the panes while sizes drive the handles', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 80), _panel(1)],
          sizes: const [1, 1],
          layoutSizes: const [1, 9],
          log: log,
        ),
      );

      expect(_extents(tester), [40, 360]);
      // The content keeps its minimum and clips.
      expect(tester.getSize(find.byKey(_paneKey(0))).width, 80);

      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(log, ['sizes 216,184']);
    });

    testWidgets('an unbounded main axis is reported', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: NakedResizablePanels(
              panels: [_panel(0), _panel(1)],
              handleBuilder: (_, _) => const SizedBox(),
            ),
          ),
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (e) => e.message,
          'message',
          contains('needs a bounded width'),
        ),
      );
    });

    testWidgets('one pane has no handle and fills the group', (tester) async {
      await tester.pumpWidget(_Host(panels: [_panel(0)]));

      expect(_extents(tester), [401]);
      expect(find.byKey(_handleKey(0)), findsNothing);
    });

    testWidgets('a changed pane count starts again from the initial shares', (
      tester,
    ) async {
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)]));
      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_extents(tester), [216, 184]);

      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1), _panel(2)],
          size: const Size(302, 200),
        ),
      );
      expect(_extents(tester), [100, 100, 100]);
    });
  });

  group('pointer', () {
    testWidgets('a drag moves the handle with the pointer, between limits', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(
        _Host(panels: [_panel(0, min: 80), _panel(1, min: 120)], log: log),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_handleKey(0))),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(_extents(tester), [230, 170]);

      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(_extents(tester), [150, 250]);

      await gesture.moveBy(const Offset(-200, 0));
      await tester.pump();
      expect(_extents(tester), [80, 320]);

      await gesture.moveBy(const Offset(500, 0));
      await tester.pump();
      expect(_extents(tester), [280, 120]);

      await gesture.up();
      await tester.pump();
      expect(log, [
        'start 0',
        'sizes 230,170',
        'sizes 150,250',
        'sizes 80,320',
        'sizes 280,120',
        'end 0',
      ]);
    });

    testWidgets('the hit area is 24 wide around the one pixel gap', (
      tester,
    ) async {
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)]));
      expect(tester.getSize(find.byKey(_handleKey(0))).width, 24);

      final line = tester.getCenter(find.byKey(_handleKey(0)));
      final gesture = await tester.startGesture(
        line + const Offset(-11, 0),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(20, 0));
      await gesture.up();
      await tester.pump();

      expect(_extents(tester), [220, 180]);
    });

    testWidgets('a drag only trades room between the two panes it separates', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1, min: 40), _panel(2)],
          size: const Size(302, 100),
        ),
      );
      await tester.drag(
        _handleTarget(0),
        const Offset(200, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();

      expect(_extents(tester), [160, 40, 100]);
    });

    testWidgets('a drag is mirrored in right-to-left', (tester) async {
      await tester.pumpWidget(
        _Host(panels: [_panel(0), _panel(1)], textDirection: TextDirection.rtl),
      );
      await tester.drag(
        _handleTarget(0),
        const Offset(-30, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();

      expect(_extents(tester), [230, 170]);
    });

    testWidgets('a vertical group follows vertical drags', (tester) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1)],
          direction: Axis.vertical,
          size: const Size(200, 401),
        ),
      );
      await tester.drag(
        _handleTarget(0),
        const Offset(0, 30),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();

      expect(_extents(tester, direction: Axis.vertical), [230, 170]);
    });

    testWidgets('a touch drag follows the finger from where it went down', (
      tester,
    ) async {
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)]));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_handleKey(0))),
      );
      await gesture.moveBy(const Offset(40, 0));
      await gesture.moveBy(const Offset(10, 0));
      await gesture.up();
      await tester.pump();

      expect(_extents(tester), [250, 150]);
    });

    testWidgets('a declined update leaves the layout and does not drift', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1)],
          sizes: const [1, 1],
          acceptChanges: false,
          log: log,
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_handleKey(0))),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(30, 0));
      await gesture.up();
      await tester.pump();

      expect(_extents(tester), [200, 200]);
      expect(log, ['start 0', 'sizes 230,170', 'sizes 260,140', 'end 0']);
    });

    testWidgets('reports hover, press and drag to the handle builder', (
      tester,
    ) async {
      late NakedResizableHandleState state;
      await tester.pumpWidget(
        _Host(panels: [_panel(0), _panel(1)], onState: (s) => state = s),
      );
      expect(state.isHovered || state.isPressed || state.isDragging, isFalse);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byKey(_handleKey(0))));
      await tester.pump();
      expect(state.isHovered, isTrue);

      await gesture.down(tester.getCenter(find.byKey(_handleKey(0))));
      await tester.pump();
      expect(state.isPressed, isTrue);
      expect(state.isFocused, isTrue);
      expect(state.isDragging, isFalse);

      await gesture.moveBy(const Offset(10, 0));
      await tester.pump();
      expect(state.isDragging, isTrue);
      expect(state.states, contains(WidgetState.dragged));
      expect(state.value, closeTo(210 / 400, 1e-9));

      await gesture.up();
      await tester.pump();
      expect(state.isPressed || state.isDragging, isFalse);
    });

    testWidgets('a press that never moves is not a resize', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)], log: log));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_handleKey(0))),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(log, isEmpty);
    });

    testWidgets('pane content ignores the pointer while a handle moves', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _Host(
          panels: [
            _panel(0),
            _panel(
              1,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
              ),
            ),
          ],
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_handleKey(0))),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(10, 0));
      await tester.pump();
      await tester.tapAt(
        tester.getCenter(find.byKey(_group)) + const Offset(150, 0),
        pointer: 7,
      );
      expect(taps, 0);

      await gesture.up();
      await tester.pump();
      await tester.tapAt(
        tester.getCenter(find.byKey(_group)) + const Offset(150, 0),
        pointer: 8,
      );
      expect(taps, 1);
    });

    testWidgets('removing the group mid-drag raises nothing', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)], log: log));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_handleKey(0))),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(10, 0));
      await tester.pumpWidget(const SizedBox());
      await gesture.up();

      expect(log, ['start 0', 'sizes 210,190']);
      expect(tester.takeException(), isNull);
    });
  });

  group('keyboard', () {
    testWidgets('arrows step by 16, Shift by 64, each proposing once', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)], log: log));
      await _focusHandle(tester, 0);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      await _press(
        tester,
        LogicalKeyboardKey.arrowRight,
        modifier: LogicalKeyboardKey.shiftLeft,
      );

      expect(log, [
        'sizes 216,184',
        'sizes 200,200',
        'sizes 184,216',
        'sizes 248,152',
      ]);
      expect(_extents(tester), [248, 152]);
    });

    testWidgets('a held arrow keeps stepping', (tester) async {
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)]));
      await _focusHandle(tester, 0);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(_extents(tester), [232, 168]);
    });

    testWidgets('horizontal arrows are mirrored in right-to-left', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(panels: [_panel(0), _panel(1)], textDirection: TextDirection.rtl),
      );
      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(_extents(tester), [216, 184]);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_extents(tester), [184, 216]);
    });

    testWidgets('a vertical group uses Up and Down in either direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1)],
          direction: Axis.vertical,
          textDirection: TextDirection.rtl,
          size: const Size(200, 401),
        ),
      );
      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(_extents(tester, direction: Axis.vertical), [216, 184]);

      await _press(tester, LogicalKeyboardKey.arrowUp);
      await _press(tester, LogicalKeyboardKey.arrowUp);
      expect(_extents(tester, direction: Axis.vertical), [184, 216]);
    });

    testWidgets('Home and End move to the limits of the pair', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 80, max: 300), _panel(1, min: 60)],
          log: log,
        ),
      );
      await _focusHandle(tester, 0);

      await _press(tester, LogicalKeyboardKey.home);
      expect(_extents(tester), [80, 320]);

      await _press(tester, LogicalKeyboardKey.end);
      expect(_extents(tester), [300, 100]);
      expect(log, ['sizes 80,320', 'sizes 300,100']);

      // Already at the limit: nothing to hide, nothing changes.
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_extents(tester), [300, 100]);
    });

    testWidgets('keys it does not own bubble to the ancestors', (tester) async {
      final bubbled = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _Host(panels: [_panel(0), _panel(1)], onBubbledKey: bubbled.add),
      );
      await _focusHandle(tester, 0);

      await _press(tester, LogicalKeyboardKey.arrowUp);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.enter);
      await _press(tester, LogicalKeyboardKey.space);
      await _press(
        tester,
        LogicalKeyboardKey.arrowRight,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(
        bubbled.map((k) => k.debugName),
        [
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.arrowRight,
        ].map((k) => k.debugName),
      );
      expect(_extents(tester), [216, 184]);
    });

    testWidgets('Tab visits pane content and handles in reading order', (
      tester,
    ) async {
      final first = FocusNode(debugLabel: 'first');
      final second = FocusNode(debugLabel: 'second');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      late NakedResizableHandleState state;
      await tester.pumpWidget(
        _Host(
          panels: [
            _panel(
              0,
              child: Focus(focusNode: first, child: const SizedBox()),
            ),
            _panel(
              1,
              child: Focus(focusNode: second, child: const SizedBox()),
            ),
          ],
          onState: (s) => state = s,
        ),
      );
      first.requestFocus();
      await tester.pump();

      await _press(tester, LogicalKeyboardKey.tab);
      expect(state.isFocused, isTrue);

      await _press(tester, LogicalKeyboardKey.tab);
      expect(second.hasPrimaryFocus, isTrue);
      expect(state.isFocused, isFalse);

      await _press(
        tester,
        LogicalKeyboardKey.tab,
        modifier: LogicalKeyboardKey.shiftLeft,
      );
      expect(state.isFocused, isTrue);
    });

    testWidgets('a disabled group ignores keys, drags and focus', (
      tester,
    ) async {
      final log = <String>[];
      late NakedResizableHandleState state;
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1)],
          enabled: false,
          log: log,
          onState: (s) => state = s,
        ),
      );
      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.drag(
        _handleTarget(0),
        const Offset(30, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();

      expect(log, isEmpty);
      expect(state.isDisabled, isTrue);
      expect(state.isFocused, isFalse);
    });
  });

  group('collapse', () {
    List<NakedResizablePanel> panels() => [
      _panel(0, min: 80, collapsible: true),
      _panel(1, min: 80),
    ];

    for (final method in ['Enter', 'Right', 'tap', 'semantic expand']) {
      testWidgets('$method reopens a pane with no minimum or history', (
        tester,
      ) async {
        final log = <String>[];
        await tester.pumpWidget(
          _Host(
            panels: [_panel(0, collapsible: true), _panel(1)],
            initialSizes: const [0, 1],
            log: log,
          ),
        );
        await _focusHandle(tester, 0);
        SemanticsData handle() =>
            tester.getSemantics(find.byKey(_handleKey(0))).getSemanticsData();
        expect(handle().hasAction(SemanticsAction.expand), isTrue);
        expect(handle().increasedValue, '4%');

        switch (method) {
          case 'Enter':
            await _press(tester, LogicalKeyboardKey.enter);
          case 'Right':
            await _press(tester, LogicalKeyboardKey.arrowRight);
          case 'tap':
            await tester.tapAt(tester.getCenter(find.byKey(_handleKey(0))));
          case 'semantic expand':
            tester.semantics.performAction(
              find.semantics.byLabel('Pane 0'),
              SemanticsAction.expand,
            );
        }
        await tester.pump();

        final width = method == 'Right' ? 16 : 200;
        expect(log, ['sizes $width,${400 - width}']);
        final sizes = tester.state<_HostState>(find.byType(_Host)).last!;
        expect(sizes.first + sizes.last, closeTo(1, 1e-9));
        expect(_extents(tester), [width, 400 - width]);
        expect(handle().hasAction(SemanticsAction.collapse), isTrue);
        expect(handle().hasAction(SemanticsAction.expand), isFalse);
      });
    }

    testWidgets(
      'a declined restore keeps the pane hidden at its minimum of zero',
      (tester) async {
        final log = <String>[];
        await tester.pumpWidget(
          _Host(
            panels: [_panel(0, collapsible: true), _panel(1)],
            sizes: const [0, 1],
            acceptChanges: false,
            log: log,
          ),
        );
        await _focusHandle(tester, 0);
        await _press(tester, LogicalKeyboardKey.enter);
        expect(log, ['sizes 200,200']);
        expect(_extents(tester), [0, 400]);
        expect(tester.getSemantics(find.byKey(_handleKey(0))).value, '0%');
      },
    );

    testWidgets('a hidden trailing pane respects limits and restores in RTL', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 250), _panel(1, collapsible: true)],
          initialSizes: const [1, 0],
          textDirection: TextDirection.rtl,
          log: log,
        ),
      );
      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(_extents(tester), [250, 150]);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      await _press(tester, LogicalKeyboardKey.enter);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(_extents(tester), [266, 134]);
      expect(log, [
        'sizes 250,150',
        'sizes 266,134',
        'sizes 400,0',
        'sizes 266,134',
      ]);
    });

    testWidgets('Enter hides the pane and Enter brings it back as it was', (
      tester,
    ) async {
      final log = <String>[];
      late NakedResizableHandleState state;
      await tester.pumpWidget(
        _Host(
          panels: panels(),
          initialSizes: const [1, 3],
          log: log,
          onState: (s) => state = s,
        ),
      );
      await _focusHandle(tester, 0);

      await _press(tester, LogicalKeyboardKey.enter);
      expect(_extents(tester), [0, 400]);
      expect(state.collapsed, NakedResizablePanelSide.before);
      expect(state.value, 0);

      await _press(tester, LogicalKeyboardKey.enter);
      expect(_extents(tester), [100, 300]);
      expect(state.collapsed, isNull);
      expect(log, ['sizes 0,400', 'sizes 100,300']);
    });

    testWidgets('a held Enter toggles once', (tester) async {
      await tester.pumpWidget(_Host(panels: panels()));
      await _focusHandle(tester, 0);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(_extents(tester), [0, 400]);
    });

    testWidgets('Enter hides the pane after when only that one can hide', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(panels: [_panel(0), _panel(1, collapsible: true)]),
      );
      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.enter);

      expect(_extents(tester), [400, 0]);
    });

    testWidgets('an arrow past the minimum hides, the way back opens at the '
        'minimum', (tester) async {
      await tester.pumpWidget(
        _Host(panels: panels(), initialSizes: const [90, 310]),
      );
      await _focusHandle(tester, 0);

      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(_extents(tester), [80, 320]);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(_extents(tester), [0, 400]);

      // Hidden: Left, Home and End have nowhere to go.
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      await _press(tester, LogicalKeyboardKey.home);
      await _press(tester, LogicalKeyboardKey.end);
      expect(_extents(tester), [0, 400]);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_extents(tester), [80, 320]);
    });

    testWidgets('a hidden pane leaves focus traversal and semantics', (
      tester,
    ) async {
      final inside = FocusNode();
      addTearDown(inside.dispose);
      await tester.pumpWidget(
        _Host(
          panels: [
            _panel(
              0,
              min: 80,
              collapsible: true,
              child: Focus(
                focusNode: inside,
                child: Semantics(label: 'Inbox', child: const SizedBox()),
              ),
            ),
            _panel(1),
          ],
        ),
      );
      expect(find.semantics.byLabel('Inbox'), findsOne);

      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.enter);

      expect(find.semantics.byLabel('Inbox'), findsNothing);
      expect(inside.canRequestFocus, isFalse);
      // The content is kept alive at its minimum width behind the clip.
      expect(tester.getSize(find.byKey(_paneKey(0))).width, 80);
    });

    testWidgets('a pane on its way to hidden is already out of semantics', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [
            _panel(
              0,
              min: 80,
              collapsible: true,
              child: Semantics(label: 'Inbox', child: const SizedBox()),
            ),
            _panel(1),
          ],
          sizes: const [0, 1],
          layoutSizes: const [1, 1],
        ),
      );

      expect(_extents(tester), [200, 200]);
      expect(find.semantics.byLabel('Inbox'), findsNothing);
    });

    testWidgets('a tap on the handle of a hidden pane brings it back', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(panels: panels(), initialSizes: const [0, 1]),
      );
      expect(_extents(tester), [0, 400]);

      await tester.tap(_handleTarget(0));
      await tester.pump();

      expect(_extents(tester), [80, 320]);
    });

    testWidgets('the hit area of a hidden pane lies over the shown side', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [
            _panel(0, min: 80, collapsible: true),
            _panel(1, min: 80, collapsible: true),
          ],
          initialSizes: const [0, 1],
        ),
      );
      expect(
        tester.getRect(find.byKey(_handleKey(0))),
        const Rect.fromLTWH(199.5, 200, 24, 200),
      );

      await tester.pumpWidget(
        _Host(
          key: UniqueKey(),
          panels: [
            _panel(0, min: 80, collapsible: true),
            _panel(1, min: 80, collapsible: true),
          ],
          initialSizes: const [1, 0],
        ),
      );
      expect(
        tester.getRect(find.byKey(_handleKey(0))),
        const Rect.fromLTWH(199.5 + 401 - 24, 200, 24, 200),
      );
    });

    testWidgets('a drag opens a hidden pane once it reaches the minimum', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(panels: panels(), initialSizes: const [0, 1]),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_handleKey(0))),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(_extents(tester), [0, 400]);

      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(_extents(tester), [120, 280]);

      await gesture.moveBy(const Offset(-90, 0));
      await tester.pump();
      expect(_extents(tester), [0, 400]);
      await gesture.up();
    });

    testWidgets('a drag never hides an open pane', (tester) async {
      await tester.pumpWidget(_Host(panels: panels()));
      await tester.drag(
        _handleTarget(0),
        const Offset(-390, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();

      expect(_extents(tester), [80, 320]);
    });

    testWidgets('a pane whose neighbour cannot take the room stays', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 80, collapsible: true), _panel(1, max: 250)],
        ),
      );
      await _focusHandle(tester, 0);
      await _press(tester, LogicalKeyboardKey.enter);

      expect(_extents(tester), [200, 200]);
    });
  });

  group('semantics', () {
    testWidgets('a handle is an adjustable control named by the pane before '
        'it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 80), _panel(1, min: 100)],
          initialSizes: const [1, 3],
        ),
      );

      final node = tester.getSemantics(find.byKey(_handleKey(0)));
      expect(
        node,
        matchesSemantics(
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          label: 'Pane 0',
          value: '25%',
          increasedValue: '29%',
          decreasedValue: '21%',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          hasFocusAction: true,
        ),
      );
      final data = node.getSemanticsData();
      expect(data.minValue, '20');
      expect(data.maxValue, '75');
      expect(find.semantics.byLabel('Workspace'), findsOne);
      handle.dispose();
    });

    testWidgets('assistive increase and decrease move one step', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(_Host(panels: [_panel(0), _panel(1)], log: log));

      tester.semantics.performAction(
        find.semantics.byLabel('Pane 0'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(_extents(tester), [216, 184]);
      expect(tester.getSemantics(find.byKey(_handleKey(0))).value, '54%');

      tester.semantics.performAction(
        find.semantics.byLabel('Pane 0'),
        SemanticsAction.decrease,
      );
      await tester.pump();
      expect(log, ['sizes 216,184', 'sizes 200,200']);
      handle.dispose();
    });

    testWidgets('a limit removes the action that would cross it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0, min: 100), _panel(1)],
          initialSizes: const [1, 3],
        ),
      );

      expect(
        tester.getSemantics(find.byKey(_handleKey(0))),
        matchesSemantics(
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          label: 'Pane 0',
          value: '25%',
          increasedValue: '29%',
          hasIncreaseAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a collapsible pane adds expanded state and its actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _Host(panels: [_panel(0, min: 80, collapsible: true), _panel(1)]),
      );
      SemanticsNode node() => tester.getSemantics(find.byKey(_handleKey(0)));

      expect(
        node(),
        matchesSemantics(
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasExpandedState: true,
          isExpanded: true,
          label: 'Pane 0',
          value: '50%',
          increasedValue: '54%',
          decreasedValue: '46%',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        node().getSemanticsData().hasAction(SemanticsAction.collapse),
        isTrue,
      );
      expect(
        node().getSemanticsData().hasAction(SemanticsAction.expand),
        isFalse,
      );

      tester.semantics.performAction(
        find.semantics.byLabel('Pane 0'),
        SemanticsAction.collapse,
      );
      await tester.pump();
      expect(_extents(tester), [0, 400]);
      expect(
        node(),
        matchesSemantics(
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasExpandedState: true,
          label: 'Pane 0',
          value: '0%',
          hasIncreaseAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        node().getSemanticsData().hasAction(SemanticsAction.expand),
        isTrue,
      );
      expect(
        node().getSemanticsData().hasAction(SemanticsAction.collapse),
        isFalse,
      );

      tester.semantics.performAction(
        find.semantics.byLabel('Pane 0'),
        SemanticsAction.expand,
      );
      await tester.pump();
      expect(_extents(tester), [200, 200]);
      handle.dispose();
    });

    testWidgets('focus is announced on the handle that holds it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _Host(
          panels: [_panel(0), _panel(1), _panel(2)],
          size: const Size(302, 100),
        ),
      );
      tester.semantics.performAction(
        find.semantics.byLabel('Pane 1'),
        SemanticsAction.focus,
      );
      await tester.pump();
      // The focus change lands after the first frame and rebuilds the handle.
      await tester.pump();

      expect(
        tester
            .getSemantics(find.byKey(_handleKey(1)))
            .flagsCollection
            .isFocused,
        Tristate.isTrue,
      );
      expect(
        tester
            .getSemantics(find.byKey(_handleKey(0)))
            .flagsCollection
            .isFocused,
        Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('a disabled handle keeps its value and offers no actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _Host(panels: [_panel(0), _panel(1)], enabled: false),
      );

      expect(
        tester.getSemantics(find.byKey(_handleKey(0))),
        matchesSemantics(
          isSlider: true,
          hasEnabledState: true,
          label: 'Pane 0',
          value: '50%',
          increasedValue: '54%',
          decreasedValue: '46%',
        ),
      );
      handle.dispose();
    });

    testWidgets('a formatter replaces the percentage', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => Center(
            child: SizedBox(
              width: 401,
              height: 100,
              child: NakedResizablePanels(
                panels: [_panel(0, collapsible: true), _panel(1)],
                initialSizes: const [0, 1],
                semanticFormatter: (state) => state.collapsed == null
                    ? '${(state.value * 400).round()} pixels'
                    : 'Hidden',
                handleBuilder: (context, state) =>
                    SizedBox.expand(key: _handleKey(state.index)),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSemantics(find.byKey(_handleKey(0))).value, 'Hidden');
      handle.dispose();
    });

    testWidgets('excludeSemantics drops the handles and keeps the panes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _Host(
          panels: [
            _panel(
              0,
              child: Semantics(label: 'Inbox', child: const SizedBox()),
            ),
            _panel(1),
          ],
          excludeSemantics: true,
        ),
      );

      expect(find.semantics.byLabel('Inbox'), findsOne);
      expect(find.semantics.byLabel('Pane 0'), findsNothing);
      expect(find.semantics.byLabel('Workspace'), findsNothing);
      handle.dispose();
    });
  });
}
