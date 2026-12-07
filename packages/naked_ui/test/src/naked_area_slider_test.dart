import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart';

void main() {
  const areaKey = Key('area');
  const verticalLabels = (
    increase: 'Increase brightness',
    decrease: 'Decrease brightness',
  );

  String speak(Offset value) =>
      'Saturation ${(value.dx * 100).round()}%, '
      'brightness ${(value.dy * 100).round()}%';

  Widget harness({
    required Offset value,
    required List<Offset> requests,
    List<String>? log,
    bool enabled = true,
    bool readOnly = false,
    bool acceptChanges = true,
    bool autofocus = true,
    TextDirection textDirection = TextDirection.ltr,
    FocusNode? focusNode,
    bool excludeSemantics = false,
    String? verticalSemanticLabel,
    ValueChanged<NakedAreaSliderState>? onBuild,
    Widget Function(Widget area)? wrap,
  }) {
    var current = value;

    final area = SizedBox(
      width: 200,
      height: 100,
      child: StatefulBuilder(
        builder: (context, setState) => NakedAreaSlider(
          key: areaKey,
          value: current,
          enabled: enabled,
          autofocus: autofocus,
          focusNode: focusNode,
          excludeSemantics: excludeSemantics,
          semanticLabel: 'Saturation and brightness',
          semanticFormatterCallback: speak,
          verticalSemanticActionLabels: verticalLabels,
          verticalSemanticLabel: verticalSemanticLabel,
          onChanged: readOnly
              ? null
              : (next) {
                  requests.add(next);
                  log?.add('changed');
                  if (acceptChanges) setState(() => current = next);
                },
          onChangeStart: (v) => log?.add('start $v'),
          onChangeEnd: (v) => log?.add('end $v'),
          onDragChange: (dragging) => log?.add('drag $dragging'),
          onFocusChange: (focused) => log?.add('focus $focused'),
          builder: (context, state, child) {
            onBuild?.call(state);

            return const SizedBox.expand();
          },
        ),
      ),
    );

    return WidgetsApp(
      color: const Color(0xFF000000),
      builder: (context, _) => Directionality(
        textDirection: textDirection,
        child: Align(
          alignment: Alignment.topLeft,
          child: wrap?.call(area) ?? area,
        ),
      ),
    );
  }

  Offset rounded(Offset value) => Offset(
    (value.dx * 1000).round() / 1000,
    (value.dy * 1000).round() / 1000,
  );

  group('keyboard', () {
    Future<List<Offset>> press(
      WidgetTester tester,
      List<LogicalKeyboardKey> keys, {
      Offset from = const Offset(0.4, 0.8),
      bool shift = false,
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      final requests = <Offset>[];
      await tester.pumpWidget(
        harness(value: from, requests: requests, textDirection: textDirection),
      );
      await tester.pump();
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      for (final key in keys) {
        await tester.sendKeyEvent(key);
        await tester.pump();
      }
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      return requests.map(rounded).toList();
    }

    testWidgets('arrows move one step on their own axis', (tester) async {
      expect(
        await press(tester, [
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.arrowDown,
        ]),
        const [
          Offset(0.41, 0.8),
          Offset(0.41, 0.81),
          Offset(0.4, 0.81),
          Offset(0.4, 0.8),
        ],
      );
    });

    testWidgets('Shift with an arrow moves a large step', (tester) async {
      expect(
        await press(tester, [
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowDown,
        ], shift: true),
        const [Offset(0.5, 0.8), Offset(0.5, 0.7)],
      );
    });

    testWidgets('Page keys move a large vertical step', (tester) async {
      expect(
        await press(tester, [
          LogicalKeyboardKey.pageUp,
          LogicalKeyboardKey.pageDown,
          LogicalKeyboardKey.pageDown,
        ]),
        const [Offset(0.4, 0.9), Offset(0.4, 0.8), Offset(0.4, 0.7)],
      );
    });

    testWidgets('Home and End move to the horizontal bounds', (tester) async {
      expect(
        await press(tester, [LogicalKeyboardKey.home, LogicalKeyboardKey.end]),
        const [Offset(0, 0.8), Offset(1, 0.8)],
      );
    });

    testWidgets('right-to-left mirrors the horizontal keys only', (
      tester,
    ) async {
      expect(
        await press(tester, [
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.home,
        ], textDirection: TextDirection.rtl),
        const [Offset(0.39, 0.8), Offset(0.39, 0.81), Offset(0, 0.81)],
      );
    });

    testWidgets('steps clamp at the bounds and request nothing there', (
      tester,
    ) async {
      expect(
        await press(tester, [
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.pageUp,
        ], from: const Offset(1, 0.95)),
        const [Offset(1, 0.96), Offset(1, 1)],
      );
    });

    testWidgets('an off-grid value lands on the step grid', (tester) async {
      expect(
        await press(tester, [
          LogicalKeyboardKey.arrowRight,
        ], from: const Offset(0.403, 0.8)),
        const [Offset(0.41, 0.8)],
      );
    });

    testWidgets('modified and unrelated keys bubble', (tester) async {
      final requests = <Offset>[];
      final bubbled = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          wrap: (area) => Focus(
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) bubbled.add(event.logicalKey);

              return KeyEventResult.handled;
            },
            child: area,
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);

      expect(requests, hasLength(1));
      expect(bubbled, [
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.arrowRight,
      ]);
    });

    testWidgets('a declined request keeps the caller value', (tester) async {
      final requests = <Offset>[];
      late NakedAreaSliderState state;
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          acceptChanges: false,
          onBuild: (s) => state = s,
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(requests.map(rounded), const [
        Offset(0.41, 0.8),
        Offset(0.41, 0.8),
      ]);
      expect(state.value, const Offset(0.4, 0.8));
    });
  });

  group('pointer', () {
    testWidgets('down sets the value, moves follow, callbacks fire in order', (
      tester,
    ) async {
      final requests = <Offset>[];
      final log = <String>[];
      late NakedAreaSliderState state;
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          log: log,
          autofocus: false,
          onBuild: (s) => state = s,
        ),
      );

      final gesture = await tester.startGesture(const Offset(50, 25));
      await tester.pump();
      expect(requests, const [Offset(0.25, 0.75)]);
      expect(state.isDragging, isTrue);
      expect(state.isPressed, isTrue);
      expect(state.isFocused, isTrue);

      await gesture.moveTo(const Offset(150, 90));
      await tester.pump();
      expect(rounded(requests.last), const Offset(0.75, 0.1));

      await gesture.moveTo(const Offset(400, -40));
      await tester.pump();
      expect(requests.last, const Offset(1, 1));

      await gesture.up();
      await tester.pump();
      expect(state.isDragging, isFalse);
      expect(log, [
        'drag true',
        'start Offset(0.4, 0.8)',
        'changed',
        'focus true',
        'changed',
        'changed',
        'drag false',
        'end Offset(1.0, 1.0)',
      ]);
    });

    testWidgets('right-to-left mirrors the horizontal position', (
      tester,
    ) async {
      final requests = <Offset>[];
      late NakedAreaSliderState state;
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          textDirection: TextDirection.rtl,
          onBuild: (s) => state = s,
        ),
      );
      expect(state.thumbAlignment.x, closeTo(0.2, 1e-9));
      expect(state.thumbAlignment.y, closeTo(-0.6, 1e-9));

      await tester.tapAt(const Offset(50, 25));
      expect(requests, const [Offset(0.75, 0.75)]);
    });

    testWidgets('the area wins a drag inside a scrollable', (tester) async {
      final requests = <Offset>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          wrap: (area) => SizedBox(
            width: 200,
            height: 300,
            child: ListView(
              controller: controller,
              children: [area, const SizedBox(height: 900)],
            ),
          ),
        ),
      );

      await tester.dragFrom(const Offset(100, 80), const Offset(0, -60));
      await tester.pump();

      expect(controller.offset, 0);
      expect(rounded(requests.last), const Offset(0.5, 0.8));
    });

    testWidgets('a track marker maps positions across the inset area', (
      tester,
    ) async {
      final requests = <Offset>[];
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              height: 100,
              child: NakedAreaSlider(
                value: const Offset(0.4, 0.8),
                onChanged: requests.add,
                child: const Padding(
                  padding: EdgeInsets.fromLTRB(20, 10, 80, 40),
                  child: NakedAreaSliderTrack(child: SizedBox.expand()),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tapAt(const Offset(70, 35));
      expect(requests.last, const Offset(0.5, 0.5));
      await tester.tapAt(const Offset(5, 95));
      expect(requests.last, Offset.zero);
      await tester.tapAt(const Offset(195, 5));
      expect(requests.last, const Offset(1, 1));
    });

    testWidgets('a secondary mouse button does nothing', (tester) async {
      final requests = <Offset>[];
      await tester.pumpWidget(
        harness(value: const Offset(0.4, 0.8), requests: requests),
      );
      final gesture = await tester.startGesture(
        const Offset(50, 25),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await gesture.up();

      expect(requests, isEmpty);
    });

    testWidgets('disabling mid-drag ends the gesture once', (tester) async {
      final requests = <Offset>[];
      final log = <String>[];
      await tester.pumpWidget(
        harness(value: const Offset(0.4, 0.8), requests: requests, log: log),
      );
      await tester.pump();
      log.clear();
      final gesture = await tester.startGesture(const Offset(50, 25));
      await tester.pumpWidget(
        harness(
          value: const Offset(0.25, 0.75),
          requests: requests,
          log: log,
          enabled: false,
        ),
      );
      await tester.pump();
      await gesture.moveTo(const Offset(150, 90));
      await gesture.up();
      await tester.pump();

      expect(requests, hasLength(1));
      expect(log.where((entry) => entry.startsWith('end')), hasLength(1));
      expect(log.where((entry) => entry == 'drag false'), hasLength(1));
    });
  });

  group('focus', () {
    testWidgets('one tab stop; a read-only or disabled area takes none', (
      tester,
    ) async {
      for (final (enabled, readOnly, focusable) in [
        (true, false, true),
        (false, false, false),
        (true, true, false),
      ]) {
        final node = FocusNode();
        await tester.pumpWidget(
          harness(
            value: const Offset(0.4, 0.8),
            requests: [],
            enabled: enabled,
            readOnly: readOnly,
            autofocus: false,
            focusNode: node,
            wrap: (area) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Focus(
                  autofocus: true,
                  child: SizedBox.square(dimension: 8),
                ),
                area,
              ],
            ),
          ),
        );
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(node.hasFocus, focusable, reason: '$enabled $readOnly');
        await tester.pumpWidget(const SizedBox());
        node.dispose();
      }
    });

    testWidgets('a supplied focus node survives the widget', (tester) async {
      final node = FocusNode();
      await tester.pumpWidget(
        harness(value: const Offset(0.4, 0.8), requests: [], focusNode: node),
      );
      await tester.pump();
      expect(node.hasFocus, isTrue);
      await tester.pumpWidget(const SizedBox());

      expect(node.dispose, returnsNormally);
    });
  });

  group('semantics', () {
    testWidgets('one slider node with a two-axis value and actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final requests = <Offset>[];
      await tester.pumpWidget(
        harness(value: const Offset(0.4, 0.8), requests: requests),
      );
      await tester.pump();

      final finder = find.semantics.byLabel('Saturation and brightness');
      expect(finder, findsOne);
      final node = finder.evaluate().single;
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isSlider, isTrue);
      expect(data.flagsCollection.isFocused.toBoolOrNull(), isTrue);
      expect(data.flagsCollection.isEnabled.toBoolOrNull(), isTrue);
      expect(data.value, 'Saturation 40%, brightness 80%');
      expect(data.increasedValue, 'Saturation 41%, brightness 80%');
      expect(data.decreasedValue, 'Saturation 39%, brightness 80%');
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      expect(data.hasAction(SemanticsAction.decrease), isTrue);
      expect(
        data.customSemanticsActionIds!
            .map((id) => CustomSemanticsAction.getAction(id)!.label)
            .toSet(),
        {'Increase brightness', 'Decrease brightness'},
      );

      node.owner!.performAction(node.id, SemanticsAction.increase);
      await tester.pump();
      node.owner!.performAction(node.id, SemanticsAction.decrease);
      await tester.pump();
      final up = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Increase brightness'),
      );
      node.owner!.performAction(node.id, SemanticsAction.customAction, up);
      await tester.pump();

      expect(requests.map(rounded), const [
        Offset(0.41, 0.8),
        Offset(0.4, 0.8),
        Offset(0.4, 0.81),
      ]);
      expect(
        finder.evaluate().single.getSemanticsData().value,
        'Saturation 40%, brightness 81%',
      );
      handle.dispose();
    });

    testWidgets('bounds drop the action that cannot move', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(harness(value: const Offset(1, 0), requests: []));
      final data = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single
          .getSemanticsData();

      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isTrue);
      expect(
        data.customSemanticsActionIds!.map(
          (id) => CustomSemanticsAction.getAction(id)!.label,
        ),
        ['Increase brightness'],
      );
      handle.dispose();
    });

    testWidgets('a disabled area keeps its value and loses its actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(value: const Offset(0.4, 0.8), requests: [], enabled: false),
      );
      final data = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single
          .getSemanticsData();

      expect(data.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
      expect(data.value, 'Saturation 40%, brightness 80%');
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.customSemanticsActionIds ?? const [], isEmpty);
      handle.dispose();
    });

    testWidgets('a vertical label adds an unfocusable slider for that axis', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final requests = <Offset>[];
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          verticalSemanticLabel: 'Brightness',
        ),
      );
      await tester.pump();

      final finder = find.semantics.byLabel('Brightness');
      expect(finder, findsOne);
      final node = finder.evaluate().single;
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isSlider, isTrue);
      expect(data.flagsCollection.isEnabled.toBoolOrNull(), isTrue);
      expect(data.flagsCollection.isFocused.toBoolOrNull(), isNull);
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.value, '80%');
      expect(data.increasedValue, '81%');
      expect(data.decreasedValue, '79%');
      expect(data.customSemanticsActionIds ?? const [], isEmpty);
      expect(node.rect.size, const Size(200, 100));

      node.owner!.performAction(node.id, SemanticsAction.increase);
      await tester.pump();
      node.owner!.performAction(node.id, SemanticsAction.decrease);
      await tester.pump();
      expect(requests.map(rounded), const [
        Offset(0.4, 0.81),
        Offset(0.4, 0.8),
      ]);

      // The main node is still the one focus stop and still speaks both axes.
      final main = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single
          .getSemanticsData();
      expect(main.flagsCollection.isFocused.toBoolOrNull(), isTrue);
      expect(main.value, 'Saturation 40%, brightness 80%');
      expect(main.hasAction(SemanticsAction.increase), isTrue);
      expect(tester.getSize(find.byKey(areaKey)), const Size(200, 100));
      handle.dispose();
    });

    testWidgets('the vertical slider drops actions at a bound or disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      SemanticsData vertical() => find.semantics
          .byLabel('Brightness')
          .evaluate()
          .single
          .getSemanticsData();

      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 1),
          requests: [],
          verticalSemanticLabel: 'Brightness',
        ),
      );
      expect(vertical().hasAction(SemanticsAction.increase), isFalse);
      expect(vertical().hasAction(SemanticsAction.decrease), isTrue);
      expect(vertical().increasedValue, isEmpty);

      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.5),
          requests: [],
          enabled: false,
          verticalSemanticLabel: 'Brightness',
        ),
      );
      expect(vertical().flagsCollection.isEnabled.toBoolOrNull(), isFalse);
      expect(vertical().value, '50%');
      expect(vertical().hasAction(SemanticsAction.increase), isFalse);
      expect(vertical().hasAction(SemanticsAction.decrease), isFalse);
      handle.dispose();
    });

    testWidgets('excludeSemantics removes the node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: [],
          excludeSemantics: true,
          verticalSemanticLabel: 'Brightness',
        ),
      );

      expect(find.semantics.byLabel('Saturation and brightness'), findsNothing);
      expect(find.semantics.byLabel('Brightness'), findsNothing);
      handle.dispose();
    });
  });

  testWidgets('the default spoken value is two percentages', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => NakedAreaSlider(
          value: const Offset(0.4, 0.8),
          onChanged: (_) {},
          semanticLabel: 'Area',
          child: const SizedBox.expand(),
        ),
      ),
    );

    expect(
      find.semantics.byLabel('Area').evaluate().single.getSemanticsData().value,
      '40%, 80%',
    );
    handle.dispose();
  });
}
