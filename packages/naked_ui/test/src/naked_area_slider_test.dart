import 'dart:ui' as ui;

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

  // Doubles print differently on the web, where 1.0 prints as 1.
  String fixed(Offset v) =>
      '${v.dx.toStringAsFixed(3)}, ${v.dy.toStringAsFixed(3)}';

  Widget harness({
    required Offset value,
    required List<Offset> requests,
    List<Offset>? endValues,
    ValueChanged<Offset>? onChangeStart,
    ValueGetter<Offset>? readInputValue,
    List<String>? log,
    double step = 0.01,
    double largeStep = 0.1,
    bool enabled = true,
    bool readOnly = false,
    bool Function(Offset next)? accept,
    bool autofocus = true,
    TextDirection textDirection = TextDirection.ltr,
    FocusNode? focusNode,
    bool excludeSemantics = false,
    ValueChanged<NakedAreaSliderState>? onBuild,
    ValueChanged<bool>? onHoverChange,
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
          readInputValue: readInputValue,
          step: step,
          largeStep: largeStep,
          enabled: enabled,
          autofocus: autofocus,
          focusNode: focusNode,
          excludeSemantics: excludeSemantics,
          semanticLabel: 'Saturation and brightness',
          semanticFormatterCallback: speak,
          verticalSemanticActionLabels: verticalLabels,
          onChanged: readOnly
              ? null
              : (next) {
                  requests.add(next);
                  log?.add('changed');
                  if (accept?.call(next) ?? true) {
                    setState(() => current = next);
                  }
                },
          onChangeStart: onChangeStart ?? (v) => log?.add('start ${fixed(v)}'),
          onChangeEnd: (v) {
            endValues?.add(v);
            log?.add('end ${fixed(v)}');
          },
          onDragChange: (dragging) => log?.add('drag $dragging'),
          onFocusChange: (focused) => log?.add('focus $focused'),
          onHoverChange: onHoverChange,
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
      double step = 0.01,
      double largeStep = 0.1,
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      final requests = <Offset>[];
      await tester.pumpWidget(
        harness(
          value: from,
          requests: requests,
          step: step,
          largeStep: largeStep,
          textDirection: textDirection,
        ),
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

    testWidgets('step and largeStep set the arrow and Page distances', (
      tester,
    ) async {
      expect(
        await press(
          tester,
          [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.pageDown],
          step: 0.05,
          largeStep: 0.25,
        ),
        const [Offset(0.45, 0.8), Offset(0.45, 0.55)],
      );
    });

    testWidgets('unrepresentably small steps leave the value alone', (
      tester,
    ) async {
      for (final step in [double.minPositive, 1e-20]) {
        expect(
          await press(tester, [LogicalKeyboardKey.arrowDown], step: step),
          isEmpty,
        );
      }

      final handle = tester.ensureSemantics();
      expect(
        await press(
          tester,
          [LogicalKeyboardKey.arrowRight],
          from: const Offset(1, 0.8),
          step: 1e-18,
        ),
        isEmpty,
      );
      final data = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      handle.dispose();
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
          accept: (_) => false,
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
    void sendTouchPacket(
      WidgetTester tester,
      ui.PointerChange end, {
      List<double> moves = const [],
    }) {
      final ratio = tester.view.devicePixelRatio;
      ui.PointerData data(ui.PointerChange change, double x) => ui.PointerData(
        viewId: tester.view.viewId,
        change: change,
        kind: ui.PointerDeviceKind.touch,
        pointerIdentifier: 1,
        physicalX: x * ratio,
        physicalY: 25 * ratio,
        buttons: change == end ? 0 : kPrimaryButton,
      );
      tester.binding.platformDispatcher.onPointerDataPacket!(
        ui.PointerDataPacket(
          data: [
            data(ui.PointerChange.down, 50),
            for (final x in moves) data(ui.PointerChange.move, x),
            data(end, moves.isEmpty ? 50 : moves.last),
          ],
        ),
      );
    }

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
        'start 0.400, 0.800',
        'changed',
        'focus true',
        'changed',
        'changed',
        'drag false',
        'end 1.000, 1.000',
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

    testWidgets('disabling mid-drag ends the gesture once, before up', (
      tester,
    ) async {
      final requests = <Offset>[];
      final enabledLog = <String>[];
      final disabledLog = <String>[];
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          log: enabledLog,
          autofocus: false,
        ),
      );
      final gesture = await tester.startGesture(const Offset(50, 25));
      await tester.pump();
      await tester.pumpWidget(
        harness(
          value: const Offset(0.25, 0.75),
          requests: requests,
          log: disabledLog,
          enabled: false,
          autofocus: false,
        ),
      );

      expect(enabledLog, [
        'drag true',
        'start 0.400, 0.800',
        'changed',
        'focus true',
        'drag false',
        'end 0.250, 0.750',
      ]);
      expect(disabledLog, ['focus false']);

      await gesture.moveTo(const Offset(150, 90));
      await gesture.up();
      await tester.pump();

      expect(requests, const [Offset(0.25, 0.75)]);
      expect(enabledLog, hasLength(6));
      expect(disabledLog, ['focus false']);
    });

    testWidgets('cancel ends an off-grid drag with the last request', (
      tester,
    ) async {
      final requests = <Offset>[];
      final endValues = <Offset>[];
      final log = <String>[];
      late NakedAreaSliderState state;
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          endValues: endValues,
          log: log,
          autofocus: false,
          onBuild: (s) => state = s,
        ),
      );
      final gesture = await tester.startGesture(const Offset(50, 25));
      await tester.pump();
      await gesture.moveTo(const Offset(53, 25));
      await tester.pump();
      await tester.pumpWidget(
        harness(
          value: const Offset(0.27, 0.75),
          requests: requests,
          log: log,
          autofocus: false,
          onBuild: (s) => state = s,
        ),
      );
      await gesture.cancel();
      await tester.pump();

      expect(requests, const [Offset(0.25, 0.75), Offset(0.265, 0.75)]);
      expect(endValues, [requests.last]);
      expect(state.isDragging, isFalse);
      expect(state.value, const Offset(0.27, 0.75));
      expect(log, [
        'drag true',
        'start 0.400, 0.800',
        'changed',
        'focus true',
        'changed',
        'drag false',
        'end 0.265, 0.750',
      ]);
    });

    for (final end in [ui.PointerChange.up, ui.PointerChange.cancel]) {
      testWidgets('a whole drag in one pointer packet ending in ${end.name} '
          'is kept', (tester) async {
        final requests = <Offset>[];
        final log = <String>[];
        await tester.pumpWidget(
          harness(
            value: const Offset(0.4, 0.8),
            requests: requests,
            log: log,
            autofocus: false,
          ),
        );
        sendTouchPacket(tester, end, moves: [100, 150]);
        await tester.pump();

        expect(requests, const [
          Offset(0.25, 0.75),
          Offset(0.5, 0.75),
          Offset(0.75, 0.75),
        ]);
        expect(log.where((event) => !event.startsWith('focus ')), [
          'drag true',
          'start 0.400, 0.800',
          'changed',
          'changed',
          'changed',
          'drag false',
          'end 0.750, 0.750',
        ]);
      });
    }

    testWidgets('a throwing start in a down-up packet releases the pointer', (
      tester,
    ) async {
      final requests = <Offset>[];
      final error = StateError('first start');
      var starts = 0;
      await tester.pumpWidget(
        harness(
          value: Offset.zero,
          requests: requests,
          onChangeStart: (_) {
            if (++starts == 1) throw error;
          },
        ),
      );
      sendTouchPacket(tester, ui.PointerChange.up);
      expect(tester.takeException(), same(error));
      await tester.pump();
      await tester.tapAt(const Offset(100, 50));
      expect(requests, const [Offset(0.5, 0.5)]);
      expect(starts, 2);
    });

    testWidgets('lifting the primary mouse button ends the drag', (
      tester,
    ) async {
      final requests = <Offset>[];
      final endValues = <Offset>[];
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          endValues: endValues,
          autofocus: false,
        ),
      );
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(mouse.down(const Offset(50, 25)));
      await tester.sendEventToBinding(
        mouse.move(
          const Offset(100, 25),
          buttons: kPrimaryButton | kSecondaryButton,
        ),
      );
      await tester.sendEventToBinding(
        mouse.move(const Offset(150, 25), buttons: kSecondaryButton),
      );
      expect(endValues, const [Offset(0.5, 0.75)]);
      await tester.sendEventToBinding(
        mouse.move(const Offset(190, 25), buttons: kSecondaryButton),
      );
      await tester.sendEventToBinding(mouse.up());
      await tester.pump();

      expect(requests, const [Offset(0.25, 0.75), Offset(0.5, 0.75)]);
      expect(endValues, const [Offset(0.5, 0.75)]);
    });
  });

  group('pointer regressions', () {
    testWidgets('ignores a collapsed track until it can map positions again', (
      tester,
    ) async {
      final requests = <Offset>[];
      Widget area(double scale) => WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 100,
            child: NakedAreaSlider(
              value: Offset.zero,
              onChanged: requests.add,
              child: Transform.scale(
                scale: scale,
                child: const NakedAreaSliderTrack(child: SizedBox.expand()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(area(1));
      final gesture = await tester.startGesture(const Offset(50, 25));
      await tester.pumpWidget(area(0));
      await gesture.moveTo(const Offset(100, 25));
      expect(requests, const [Offset(0.25, 0.75)]);

      await tester.pumpWidget(area(1));
      await gesture.moveTo(Offset.zero);
      await gesture.up();
      expect(requests, const [Offset(0.25, 0.75), Offset(0, 1)]);
    });

    testWidgets('a move maps through the area where it is now', (tester) async {
      final requests = <Offset>[];
      final shift = ValueNotifier<double>(0);
      addTearDown(shift.dispose);
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          wrap: (area) => ValueListenableBuilder<double>(
            valueListenable: shift,
            builder: (context, left, child) => Padding(
              padding: EdgeInsets.only(left: left),
              child: child,
            ),
            child: area,
          ),
        ),
      );

      final gesture = await tester.startGesture(const Offset(50, 25));
      await tester.pump();
      shift.value = 50;
      await tester.pump();
      await gesture.moveTo(const Offset(100, 50));
      await tester.pump();
      await gesture.up();

      expect(requests, const [Offset(0.25, 0.75), Offset(0.25, 0.5)]);
    });

    testWidgets('toggling excludeSemantics mid-drag keeps the gesture', (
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
      await tester.pumpWidget(
        harness(
          value: const Offset(0.25, 0.75),
          requests: requests,
          log: log,
          autofocus: false,
          excludeSemantics: true,
          onBuild: (s) => state = s,
        ),
      );
      expect(state.isDragging, isTrue);
      await gesture.moveTo(const Offset(100, 50));
      expect(requests, const [Offset(0.25, 0.75), Offset(0.5, 0.5)]);
      await gesture.up();
      await tester.pump();

      expect(state.isDragging, isFalse);
      expect(log, [
        'drag true',
        'start 0.400, 0.800',
        'changed',
        'focus true',
        'changed',
        'drag false',
        'end 0.500, 0.500',
      ]);
    });

    testWidgets('a declined key request mid-drag leaves the drag alone', (
      tester,
    ) async {
      final requests = <Offset>[];
      var declining = false;
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          accept: (_) => !declining,
        ),
      );
      await tester.pump();

      final gesture = await tester.startGesture(const Offset(50, 25));
      await tester.pump();
      declining = true;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      declining = false;
      await gesture.moveTo(const Offset(52, 25));
      await tester.pump();
      await gesture.up();

      expect(requests.map(rounded), const [
        Offset(0.25, 0.75),
        Offset(0.26, 0.75),
        Offset(0.26, 0.75),
      ]);
    });
  });

  group('hover', () {
    late List<bool> changes;
    late NakedAreaSliderState state;

    setUp(() => changes = []);

    Widget area({
      bool enabled = true,
      bool readOnly = false,
      bool moved = false,
    }) => StatefulBuilder(
      builder: (context, setState) => harness(
        value: const Offset(0.4, 0.8),
        requests: [],
        enabled: enabled,
        readOnly: readOnly,
        onBuild: (s) => state = s,
        onHoverChange: (hovered) => setState(() => changes.add(hovered)),
        wrap: (area) => Padding(
          padding: EdgeInsets.only(left: moved ? 300 : 0),
          child: area,
        ),
      ),
    );

    Future<TestGesture> enter(WidgetTester tester) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(100, 50));
      await tester.pump();

      return mouse;
    }

    testWidgets('a stationary pointer reports changes to interactivity', (
      tester,
    ) async {
      await tester.pumpWidget(area());
      await enter(tester);
      expect(state.isHovered, isTrue);

      await tester.pumpWidget(area(readOnly: true));
      expect(state.isHovered, isFalse);
      await tester.pumpWidget(area());
      expect(state.isHovered, isTrue);
      expect(changes, [true, false, true]);
    });

    testWidgets('entering and leaving while disabled track the pointer', (
      tester,
    ) async {
      await tester.pumpWidget(area(enabled: false));
      final mouse = await enter(tester);
      expect(changes, isEmpty);
      await tester.pumpWidget(area());
      expect(state.isHovered, isTrue);
      await tester.pumpWidget(area(enabled: false));
      expect(changes, [true, false]);

      await mouse.moveTo(const Offset(300, 50));
      await tester.pumpWidget(area());
      expect(state.isHovered, isFalse);
      expect(changes, [true, false]);
    });

    testWidgets('enabling an area that moves away never reports hover', (
      tester,
    ) async {
      await tester.pumpWidget(area(enabled: false));
      await enter(tester);
      await tester.pumpWidget(area(moved: true));
      await tester.pump();
      expect(state.isHovered, isFalse);
      expect(changes, isEmpty);
    });

    testWidgets('disabling and moving the area reports one exit', (
      tester,
    ) async {
      await tester.pumpWidget(area());
      await enter(tester);
      await tester.pumpWidget(area(enabled: false, moved: true));
      await tester.pump();
      expect(state.isHovered, isFalse);
      expect(changes, [true, false]);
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

    testWidgets('Tab and Shift+Tab enter and leave the area', (tester) async {
      final before = FocusNode();
      final node = FocusNode();
      final after = FocusNode();
      addTearDown(before.dispose);
      addTearDown(node.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: [],
          autofocus: false,
          focusNode: node,
          wrap: (area) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(
                focusNode: before,
                autofocus: true,
                child: const SizedBox.square(dimension: 8),
              ),
              area,
              Focus(
                focusNode: after,
                child: const SizedBox.square(dimension: 8),
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      final visited = <FocusNode?>[];
      Future<void> tab({bool shift = false}) async {
        if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();
        visited.add(FocusManager.instance.primaryFocus);
      }

      await tab();
      await tab();
      await tab(shift: true);
      await tab(shift: true);

      expect(visited, [node, after, node, before]);
    });

    testWidgets('a reused focus node no longer reaches the old area', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      final requests = <Offset>[];
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          focusNode: node,
        ),
      );
      await tester.pump();
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => Focus.withExternalFocusNode(
            focusNode: node,
            autofocus: true,
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);

      expect(tester.takeException(), isNull);
      expect(requests, isEmpty);
    });

    testWidgets('replacing the primary area node keeps keyboard focus', (
      tester,
    ) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      final log = <String>[];
      final requests = <Offset>[];
      for (final node in [first, second]) {
        await tester.pumpWidget(
          harness(
            value: const Offset(0.4, 0.8),
            requests: requests,
            log: log,
            focusNode: node,
          ),
        );
        await tester.pumpAndSettle();
        expect(node.hasPrimaryFocus, isTrue);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(requests.map(rounded), const [Offset(0.41, 0.8)]);
      expect(log, ['focus true', 'changed']);
    });

    for (final disable in [false, true]) {
      final change = disable ? 'a pending request on disable' : 'a node swap';
      testWidgets('Copy keeps focus across $change', (tester) async {
        final first = FocusNode();
        final second = FocusNode();
        final copy = FocusNode();
        for (final node in [first, second, copy]) {
          addTearDown(node.dispose);
        }
        final log = <String>[];
        Widget host({bool update = false}) => WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) {
            // Queue the request in the same build that disables the area.
            if (update && disable) first.requestFocus();

            return NakedAreaSlider(
              value: Offset.zero,
              focusNode: update && !disable ? second : first,
              enabled: !update || !disable,
              onChanged: (_) => log.add('changed'),
              onFocusChange: (focused) => log.add('focus $focused'),
              builder: (context, state, child) => NakedButton(
                focusNode: copy,
                onPressed: () => log.add('copy'),
                child: const Text('Copy color'),
              ),
            );
          },
        );
        await tester.pumpWidget(host());
        copy.requestFocus();
        await tester.pumpAndSettle();
        expect(first.hasFocus, isTrue);
        expect(copy.hasPrimaryFocus, isTrue);

        await tester.pumpWidget(host(update: true));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(log, ['copy']);
        expect(copy.hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('only interactive areas accept focus requested before mount', (
      tester,
    ) async {
      for (final (enabled, readOnly) in [
        (false, false),
        (true, true),
        (true, false),
      ]) {
        final node = FocusNode()..requestFocus();
        addTearDown(node.dispose);
        final log = <String>[];
        Widget area({bool activate = false}) => harness(
          value: const Offset(0.4, 0.8),
          requests: [],
          enabled: activate || enabled,
          readOnly: !activate && readOnly,
          autofocus: false,
          focusNode: node,
          log: log,
        );
        await tester.pumpWidget(area());
        await tester.pumpAndSettle();
        final focused = enabled && !readOnly;
        expect(node.hasPrimaryFocus, focused);
        await tester.pumpWidget(area(activate: true));
        await tester.pumpAndSettle();
        expect(node.hasPrimaryFocus, focused);
        expect(log, [if (focused) 'focus true']);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('replacing a focused node while disabling clears focus', (
      tester,
    ) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      final log = <String>[];
      late NakedAreaSliderState state;
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: [],
          log: log,
          focusNode: first,
          onBuild: (s) => state = s,
        ),
      );
      await tester.pump();
      expect(state.isFocused, isTrue);

      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: [],
          log: log,
          enabled: false,
          focusNode: second,
          onBuild: (s) => state = s,
        ),
      );
      await tester.pump();

      expect(first.hasFocus, isFalse);
      expect(second.hasFocus, isFalse);
      expect(state.isFocused, isFalse);
      expect(log, ['focus true', 'focus false']);
    });

    testWidgets('focus inside the builder is not the area\'s focus', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final inner = FocusNode();
      addTearDown(inner.dispose);
      final focusChanges = <bool>[];
      late NakedAreaSliderState state;
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => NakedAreaSlider(
            value: const Offset(0.4, 0.8),
            onChanged: (_) {},
            onFocusChange: focusChanges.add,
            semanticLabel: 'Area',
            builder: (context, s, child) {
              state = s;

              return Focus(focusNode: inner, child: const SizedBox.expand());
            },
          ),
        ),
      );
      inner.requestFocus();
      await tester.pump();

      expect(inner.hasPrimaryFocus, isTrue);
      expect(state.isFocused, isFalse);
      expect(focusChanges, isEmpty);
      expect(
        find.semantics
            .byLabel('Area')
            .evaluate()
            .single
            .getSemanticsData()
            .flagsCollection
            .isFocused
            .toBoolOrNull(),
        isFalse,
      );
      handle.dispose();
    });

    testWidgets('keys a focused builder child ignores bubble past the area', (
      tester,
    ) async {
      final inner = FocusNode();
      addTearDown(inner.dispose);
      final requests = <Offset>[];
      final bubbled = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => Focus(
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) bubbled.add(event.logicalKey);

              return KeyEventResult.handled;
            },
            child: NakedAreaSlider(
              value: const Offset(0.4, 0.8),
              onChanged: requests.add,
              builder: (context, state, child) =>
                  Focus(focusNode: inner, child: const SizedBox.expand()),
            ),
          ),
        ),
      );
      inner.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);

      expect(requests, isEmpty);
      expect(bubbled, [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.home]);
    });

    testWidgets('a read-only or disabled area leaves a supplied node as is', (
      tester,
    ) async {
      for (final (enabled, readOnly) in [(false, false), (true, true)]) {
        final node = FocusNode();
        await tester.pumpWidget(
          harness(
            value: const Offset(0.4, 0.8),
            requests: [],
            enabled: enabled,
            readOnly: readOnly,
            focusNode: node,
          ),
        );
        await tester.pump();
        expect(node.hasFocus, isFalse, reason: '$enabled $readOnly');

        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) => Focus.withExternalFocusNode(
              focusNode: node,
              child: const SizedBox.expand(),
            ),
          ),
        );
        node.requestFocus();
        await tester.pump();

        expect(node.hasPrimaryFocus, isTrue, reason: '$enabled $readOnly');
        expect(node.skipTraversal, isFalse, reason: '$enabled $readOnly');
        await tester.pumpWidget(const SizedBox());
        node.dispose();
      }
    });

    for (final readOnly in [true, false]) {
      final mode = readOnly ? 'read-only' : 'disabled';
      testWidgets('a $mode area leaves its builder button reachable', (
        tester,
      ) async {
        final areaNode = FocusNode();
        final buttonNode = FocusNode();
        addTearDown(areaNode.dispose);
        addTearDown(buttonNode.dispose);
        var copies = 0;
        Widget tree({required bool active}) => WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => Column(
            children: [
              const Focus(
                autofocus: true,
                child: SizedBox.square(dimension: 8),
              ),
              NakedAreaSlider(
                value: Offset.zero,
                focusNode: areaNode,
                enabled: active || readOnly,
                onChanged: !active && readOnly ? null : (_) {},
                builder: (context, state, child) => NakedButton(
                  focusNode: buttonNode,
                  onPressed: () => copies++,
                  child: const Text('Copy color'),
                ),
              ),
            ],
          ),
        );
        await tester.pumpWidget(tree(active: false));
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(buttonNode.hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        expect(copies, 1);

        expect(areaNode.canRequestFocus, isFalse);
        areaNode.requestFocus();
        await tester.pumpWidget(tree(active: true));
        await tester.pump();
        expect(buttonNode.hasPrimaryFocus, isTrue);
        expect(
          Focus.of(tester.element(find.byType(NakedButton))),
          same(areaNode),
        );
        await tester.pumpWidget(tree(active: false));
        await tester.pump();
        expect(buttonNode.hasPrimaryFocus, isTrue);
      });
    }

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
    testWidgets('only input reads pending values, even at a displayed bound', (
      tester,
    ) async {
      final requests = <Offset>[];
      var pending = const Offset(0.25, 0.75);
      var reads = 0;
      await tester.pumpWidget(
        harness(
          value: const Offset(1, 0),
          requests: requests,
          readInputValue: () {
            reads++;
            return pending;
          },
          accept: (next) {
            pending = next;
            return false;
          },
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      final node = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single;
      final data = node.getSemanticsData();
      expect(data.value, 'Saturation 100%, brightness 0%');
      expect(data.decreasedValue, 'Saturation 99%, brightness 0%');
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(reads, 0);

      node.owner!.performAction(node.id, SemanticsAction.decrease);
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Increase brightness'),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(requests.map(rounded), const [
        Offset(0.24, 0.75),
        Offset(0.24, 0.76),
        Offset(1, 0.76),
      ]);
      expect(reads, 3);
      expect(node.getSemanticsData().value, data.value);
    });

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

    testWidgets('a disabled area leaves focus semantics to its builder child', (
      tester,
    ) async {
      final copy = FocusNode();
      addTearDown(copy.dispose);
      Widget host(bool enabled) => WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => NakedAreaSlider(
          value: Offset.zero,
          enabled: enabled,
          onChanged: (_) {},
          semanticLabel: 'Area',
          builder: (context, state, child) =>
              Focus(focusNode: copy, child: const Text('Copy')),
        ),
      );
      await tester.pumpWidget(host(true));
      copy.requestFocus();
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(false));
      await tester.pumpAndSettle();
      expect(copy.hasPrimaryFocus, isTrue);
      final area = find.semantics
          .byLabel('Area')
          .evaluate()
          .single
          .getSemanticsData();
      expect(area.flagsCollection.isFocused.toBoolOrNull(), isNull);
      expect(area.hasAction(SemanticsAction.focus), isFalse);
      expect(area.value, '0%, 0%');
      final child = find.semantics.byLabel('Copy').evaluate().single;
      expect(
        child.getSemanticsData().flagsCollection.isFocused.toBoolOrNull(),
        isTrue,
      );
      copy.unfocus();
      await tester.pumpAndSettle();
      expect(copy.hasPrimaryFocus, isFalse);
      child.owner!.performAction(child.id, SemanticsAction.focus);
      await tester.pumpAndSettle();
      expect(copy.hasPrimaryFocus, isTrue);
    });

    for (final allowed in [false, true]) {
      testWidgets(
        'replacing a focus ancestor updates eligibility to $allowed',
        (tester) async {
          final node = FocusNode();
          final before = FocusNode(descendantsAreFocusable: !allowed);
          final after = FocusNode(descendantsAreFocusable: allowed);
          for (final focus in [node, before, after]) {
            addTearDown(focus.dispose);
          }
          final requests = <Offset>[];
          final area = NakedAreaSlider(
            value: const Offset(0.4, 0.8),
            focusNode: node,
            semanticLabel: 'Area',
            onChanged: requests.add,
            child: const SizedBox.expand(),
          );
          Widget host(FocusNode parent) => WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) => Focus.withExternalFocusNode(
              focusNode: parent,
              includeSemantics: false,
              child: area,
            ),
          );
          final finder = find.semantics.byLabel('Area');
          bool canFocus() => finder
              .evaluate()
              .single
              .getSemanticsData()
              .hasAction(SemanticsAction.focus);

          await tester.pumpWidget(host(before));
          expect(canFocus(), !allowed);
          await tester.pumpWidget(host(after));
          await tester.pumpAndSettle();
          expect(node.canRequestFocus, allowed);
          expect(canFocus(), allowed);
          node.requestFocus();
          await tester.pumpAndSettle();
          expect(node.hasPrimaryFocus, allowed);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          expect(requests.map(rounded), [if (allowed) const Offset(0.41, 0.8)]);
          after.descendantsAreFocusable = !allowed;
          await tester.pumpAndSettle();
          expect(canFocus(), !allowed);
        },
      );
    }

    testWidgets('focus actions follow the attached node eligibility', (
      tester,
    ) async {
      final node = FocusNode(canRequestFocus: false);
      addTearDown(node.dispose);
      final parent = FocusNode();
      addTearDown(parent.dispose);
      final requests = <Offset>[];
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: requests,
          focusNode: node,
          autofocus: false,
          wrap: (child) =>
              Focus.withExternalFocusNode(focusNode: parent, child: child),
        ),
      );
      final finder = find.semantics.byLabel('Saturation and brightness');
      final slider = finder.evaluate().single;
      SemanticsData data() => slider.getSemanticsData();

      expect(data().hasAction(SemanticsAction.focus), isFalse);
      expect(data().flagsCollection.isFocused.toBoolOrNull(), isNull);
      expect(data().hasAction(SemanticsAction.increase), isTrue);
      node.canRequestFocus = true;
      await tester.pumpAndSettle();
      expect(data().hasAction(SemanticsAction.focus), isTrue);
      expect(data().flagsCollection.isFocused.toBoolOrNull(), isFalse);
      parent.descendantsAreFocusable = false;
      await tester.pumpAndSettle();
      expect(data().hasAction(SemanticsAction.focus), isFalse);
      parent.descendantsAreFocusable = true;
      await tester.pumpAndSettle();
      expect(data().hasAction(SemanticsAction.focus), isTrue);
      slider.owner!.performAction(slider.id, SemanticsAction.focus);
      await tester.pumpAndSettle();
      expect(node.hasPrimaryFocus, isTrue);
      expect(data().flagsCollection.isFocused.toBoolOrNull(), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(requests.map(rounded), const [Offset(0.41, 0.8)]);

      node.canRequestFocus = false;
      await tester.pumpAndSettle();
      expect(data().hasAction(SemanticsAction.focus), isFalse);
      expect(data().flagsCollection.isFocused.toBoolOrNull(), isNull);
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

    testWidgets('excludeSemantics removes the node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          value: const Offset(0.4, 0.8),
          requests: [],
          excludeSemantics: true,
        ),
      );

      expect(find.semantics.byLabel('Saturation and brightness'), findsNothing);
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
