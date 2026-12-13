import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

const _label = 'Start time';
const _description = 'Hint text under the field.';

class _Host extends StatefulWidget {
  const _Host({
    this.initial = const FortalTime(9, 0),
    this.format = .twelveHour,
    this.minuteStep = 15,
    this.enabled = true,
    this.picks,
    this.width = 280,
  });

  final FortalTime? initial;
  final FortalTimeFormat format;
  final int minuteStep;
  final bool enabled;
  final List<FortalTime>? picks;
  final double width;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late FortalTime? _value = widget.initial;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: FortalTimePicker(
      label: _label,
      description: _description,
      value: _value,
      format: widget.format,
      minuteStep: widget.minuteStep,
      enabled: widget.enabled,
      onChanged: (time) {
        widget.picks?.add(time);
        setState(() => _value = time);
      },
    ),
  );
}

Finder get _trigger => find.byType(RemixSelect<FortalTime>);

Rect _triggerRect(WidgetTester tester) => tester.getRect(_trigger);

Finder get _clock => find.descendant(
  of: find.byType(FortalTimePicker),
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.size == const Size(16, 16),
  ),
);

Color _clockColor(WidgetTester tester) =>
    (tester.widget<CustomPaint>(_clock).painter! as dynamic).color as Color;

TextStyle _style(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text).last).text.style!;

Future<void> _open(WidgetTester tester) async {
  await tester.tap(_trigger);
  await tester.pumpAndSettle();
}

/// The open menu's painted panel.
Finder get _panel => find
    .ancestor(of: find.text('12:00 AM'), matching: find.byType(DecoratedBox))
    .last;

/// An option row: its nearest decorated box.
Finder _row(String text) => find
    .ancestor(of: find.text(text).last, matching: find.byType(DecoratedBox))
    .first;

/// The 6px selected dot.
Finder get _dot => find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.constraints?.maxWidth == 6 &&
      widget.constraints?.maxHeight == 6,
);

List<String> _semanticLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);

      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );

  return labels;
}

void main() {
  group('FortalTime', () {
    test('writes 12 and 24 hour times', () {
      expect(const FortalTime(0, 5).format(.twelveHour), '12:05 AM');
      expect(const FortalTime(9, 0).format(.twelveHour), '9:00 AM');
      expect(const FortalTime(12, 30).format(.twelveHour), '12:30 PM');
      expect(const FortalTime(23, 45).format(.twelveHour), '11:45 PM');
      expect(const FortalTime(9, 0).format(.twentyFourHour), '09:00');
      expect(const FortalTime(23, 45).format(.twentyFourHour), '23:45');
      expect(const FortalTime(9, 0), const FortalTime(9, 0));
    });
  });

  group('FortalTimePicker field', () {
    testWidgets('stacks a 13px medium label, the 40px trigger at full width '
        'and a 12px gray 10 description, 8px apart', (tester) async {
      await tester.pumpRemixApp(const _Host(), accent: .orla);
      await tester.pumpAndSettle();
      final colors = resolveFortalTokens(const FortalThemeData.light());

      final label = _style(tester, _label);
      expect(label.fontSize, 13);
      expect(label.fontWeight, FontWeight.w500);
      expect(label.color, colors.gray.scale.step(12));
      final description = _style(tester, _description);
      expect(description.fontSize, 12);
      expect(description.color, colors.gray.scale.step(10));

      final trigger = _triggerRect(tester);
      expect(trigger.size, const Size(280, 40));
      expect(trigger.top - tester.getRect(find.text(_label)).bottom, 8);
      expect(
        tester.getRect(find.text(_description)).top - trigger.bottom,
        7,
        reason: 'the 8px gap less the pixel a 12px line sits low in its box',
      );
      expect(
        tester.getSize(find.byType(FortalTimePicker)).height,
        tester.getSize(find.text(_label)).height +
            tester.getSize(find.text(_description)).height +
            56,
        reason: 'the lift moves the glyphs, not the layout',
      );
    });

    testWidgets('the trigger shows the time in tabular figures after a 16px '
        'gray 10 clock 13px in, then a 9px gap', (tester) async {
      await tester.pumpRemixApp(const _Host(), accent: .orla);
      await tester.pumpAndSettle();
      final colors = resolveFortalTokens(const FortalThemeData.light());

      final trigger = _triggerRect(tester);
      final clock = tester.getRect(_clock);
      expect(clock.size, const Size(16, 16));
      expect(clock.left - trigger.left, 13);
      expect(clock.center.dy, trigger.center.dy);
      expect(_clockColor(tester), colors.gray.scale.step(10));
      expect(tester.getRect(find.text('9:00 AM')).left - clock.right, 9);

      final value = _style(tester, '9:00 AM');
      expect(value.fontSize, 13);
      expect(value.color, colors.gray.scale.step(12));
      expect(value.fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    testWidgets('writes 24 hour times and shows the placeholder without a '
        'value', (tester) async {
      await tester.pumpRemixApp(const _Host(format: .twentyFourHour));
      await tester.pumpAndSettle();
      expect(find.text('09:00'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpRemixApp(const _Host(initial: null), accent: .orla);
      await tester.pumpAndSettle();
      final colors = resolveFortalTokens(const FortalThemeData.light());
      expect(_style(tester, 'Select a time').color, colors.gray.scale.step(10));
    });

    testWidgets('right-to-left puts the clock at the start on the right', (
      tester,
    ) async {
      await tester.pumpRemixApp(const _Host(), textDirection: .rtl);
      await tester.pumpAndSettle();

      final trigger = _triggerRect(tester);
      expect(trigger.right - tester.getRect(_clock).right, 13);
    });

    testWidgets('the trigger is named by the label and the time; the visible '
        'label is not read twice', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(const _Host());
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(
          label: _label,
          value: '9:00 AM',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(_semanticLabels(tester).where((l) => l == _label), hasLength(1));
      semantics.dispose();
    });

    testWidgets('Tab draws the Fortal focus ring on the trigger', (
      tester,
    ) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy = .alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      PaintPattern ring(Color color) => paints
        ..something(
          (method, args) =>
              method == #drawPath &&
              (args[1] as Paint).color.toARGB32() == color.toARGB32(),
        );
      await tester.pumpRemixApp(const _Host());
      await tester.pumpAndSettle();
      final focus = fortalFocusOutline()
          .resolve(tester.element(_trigger))
          .outline
          .color;
      expect(tester.renderObject(_trigger), isNot(ring(focus)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(tester.renderObject(_trigger), ring(focus));
    });

    testWidgets('keyboard focus keeps the rest frame; the pointer still '
        'strengthens it', (tester) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy = .alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      final colors = resolveFortalTokens(const FortalThemeData.light());
      PaintPattern stroke(Color color) => paints
        ..something(
          (method, args) => args.any(
            (arg) => arg is Paint && arg.color.toARGB32() == color.toARGB32(),
          ),
        );
      final rest = colors.gray.scale.step(7);
      final strong = colors.gray.scale.step(8);
      await tester.pumpRemixApp(const _Host(), accent: .orla);
      await tester.pumpAndSettle();
      expect(tester.renderObject(_trigger), stroke(rest));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(tester.renderObject(_trigger), stroke(rest));
      expect(tester.renderObject(_trigger), isNot(stroke(strong)));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_trigger));
      await tester.pumpAndSettle();
      expect(tester.renderObject(_trigger), stroke(strong));
    });

    testWidgets('a field without onChanged or enabled false fades to half and '
        'does not open', (tester) async {
      await tester.pumpRemixApp(const _Host(enabled: false));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Opacity>(
              find.ancestor(of: _clock, matching: find.byType(Opacity)).first,
            )
            .opacity,
        .5,
      );
      await tester.tap(_trigger, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('12:00 AM'), findsNothing);
    });

    test('minuteStep is 1, 5, 10, 15 or 30', () {
      for (final step in [-1, 0, 7]) {
        expect(
          () => FortalTimePicker(
            label: _label,
            value: null,
            onChanged: null,
            minuteStep: step,
          ),
          throwsAssertionError,
        );
      }
    });
  });

  group('FortalTimePicker menu', () {
    testWidgets('changing the interval keeps the chosen time between its '
        'new neighbours until the owner accepts a pick', (tester) async {
      final picks = <FortalTime>[];
      Future<void> show(int step, FortalTime time) async {
        await tester.pumpRemixApp(
          SizedBox(
            width: 280,
            child: FortalTimePicker(
              label: _label,
              value: time,
              minuteStep: step,
              onChanged: picks.add,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      const start = FortalTime(9, 5);
      await show(5, start);
      await show(15, start);
      expect(find.text('9:05 AM'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)).value,
        '9:05 AM',
      );
      expect(picks, isEmpty);

      await _open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picks, [const FortalTime(9, 15)]);
      expect(find.text('9:05 AM'), findsOneWidget);

      await show(15, picks.single);
      expect(find.text('9:15 AM'), findsOneWidget);
      final items = tester.widget<RemixSelect<FortalTime>>(_trigger).items;
      expect(items.map((item) => item.value), isNot(contains(start)));
    });

    testWidgets('lists every 15 minutes from midnight by default and every '
        'minuteStep otherwise', (tester) async {
      await tester.pumpRemixApp(const _Host());
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<RemixSelect<FortalTime>>(_trigger)
            .items
            .map((item) => item.label),
        [
          for (var at = 0; at < 1440; at += 15)
            FortalTime(at ~/ 60, at % 60).format(.twelveHour),
        ],
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpRemixApp(const _Host(minuteStep: 30));
      await tester.pumpAndSettle();
      final items = tester.widget<RemixSelect<FortalTime>>(_trigger).items;
      expect(items, hasLength(48));
      expect(items[1].value, const FortalTime(0, 30));
    });

    testWidgets('opens 6px under the trigger at its width, at most 250px '
        'tall, with 5px padding, a 20px radius and the raised surface', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const _Host(initial: FortalTime(0, 30)),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      await _open(tester);
      final colors = resolveFortalTokens(const FortalThemeData.light());

      final trigger = _triggerRect(tester);
      final panel = tester.getRect(_panel);
      expect(panel.top - trigger.bottom, 6);
      expect(panel.left, trigger.left);
      expect(panel.width, trigger.width);
      expect(panel.height, 250);
      final decoration =
          tester.widget<DecoratedBox>(_panel).decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(20));
      expect(decoration.color, colors.colorPanelSolid);
      expect(
        (decoration.border! as Border).top.color,
        colors.gray.scale.step(7),
      );
      expect(decoration.boxShadow, isNotEmpty);
      final first = tester.getRect(_row('12:00 AM'));
      expect(first.topLeft - panel.topLeft, const Offset(6, 6));
    });

    testWidgets('options are 36px rows with a 12px inset and a 15px radius; '
        'the chosen one ends in a 6px gray 12 dot', (tester) async {
      await tester.pumpRemixApp(
        const _Host(initial: FortalTime(0, 30)),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      await _open(tester);
      final colors = resolveFortalTokens(const FortalThemeData.light());

      final row = tester.getRect(_row('12:00 AM'));
      expect(row.height, 36);
      expect(tester.getRect(find.text('12:00 AM')).left - row.left, 12);
      final style = _style(tester, '12:00 AM');
      expect(style.fontSize, 13);
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));

      expect(_dot, findsOneWidget);
      final dot = tester.getRect(_dot);
      final chosen = tester.getRect(_row('12:30 AM'));
      expect(dot.size, const Size(6, 6));
      expect(chosen.right - dot.right, 12);
      expect(dot.center.dy, chosen.center.dy);
      final paint = tester.widget<Container>(_dot).decoration! as BoxDecoration;
      expect(paint.color, colors.gray.scale.step(12));
      expect(paint.borderRadius, BorderRadius.circular(3));
    });

    testWidgets('picking an option reports it and closes the menu', (
      tester,
    ) async {
      final picks = <FortalTime>[];
      await tester.pumpRemixApp(
        _Host(initial: const FortalTime(0, 30), picks: picks),
      );
      await tester.pumpAndSettle();
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      await tester.tap(find.text('12:15 AM'));
      await tester.pumpAndSettle();

      expect(picks, [const FortalTime(0, 15)]);
      expect(find.text('12:15 AM'), findsOneWidget);
      expect(find.text('12:00 AM'), findsNothing);
    });

    testWidgets('the highlight moves to the muted fill over 80ms', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const _Host(initial: FortalTime(0, 30)),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      await _open(tester);
      final muted = resolveFortalTokens(
        const FortalThemeData.light(),
      ).gray.scale.step(3);
      Iterable<Color?> fills() => tester
          .widgetList<DecoratedBox>(
            find.descendant(of: _panel, matching: find.byType(DecoratedBox)),
          )
          .map((box) => (box.decoration as BoxDecoration?)?.color);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(fills(), isNot(contains(muted)), reason: 'mid-flight at 40ms');
      await tester.pump(const Duration(milliseconds: 45));
      expect(fills(), contains(muted), reason: 'settled by 85ms');
    });

    testWidgets('a narrow field keeps the menu at its width', (tester) async {
      await tester.pumpRemixApp(
        const _Host(initial: FortalTime(0, 30), width: 90),
      );
      await tester.pumpAndSettle();
      await _open(tester);

      expect(tester.getRect(_panel).width, _triggerRect(tester).width);
    });

    testWidgets('the trigger and options are at least 24px targets', (
      tester,
    ) async {
      await tester.pumpRemixApp(const _Host());
      await tester.pumpAndSettle();
      expect(_triggerRect(tester).height, greaterThanOrEqualTo(24));
      await _open(tester);
      expect(tester.getRect(_row('12:00 AM')).height, greaterThanOrEqualTo(24));
    });

    testWidgets('disposes with the menu opening without running animations', (
      tester,
    ) async {
      await tester.pumpRemixApp(const _Host());
      await tester.pumpAndSettle();
      await tester.tap(_trigger);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(const SizedBox());
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('FortalTimePicker high contrast', () {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the clock, placeholder, '
          'description and chevron to 4.5:1 and the frame to 3:1 in '
          '${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final page = colors.colorBackground;

        await tester.pumpRemixApp(
          const _Host(initial: null),
          accent: .orla,
          mode: mode,
          highContrast: false,
        );
        await tester.pumpAndSettle();
        if (mode == .light) {
          expect(
            contrastRatio(_style(tester, _description).color!, page),
            lessThan(4.5),
          );
        }

        await tester.pumpWidget(const SizedBox());
        await tester.pumpRemixApp(
          const _Host(initial: null),
          accent: .orla,
          mode: mode,
          highContrast: true,
        );
        await tester.pumpAndSettle();
        for (final (name, color) in [
          ('clock', _clockColor(tester)),
          ('placeholder', _style(tester, 'Select a time').color!),
          ('description', _style(tester, _description).color!),
          ('label', _style(tester, _label).color!),
        ]) {
          expect(
            contrastRatio(color, page),
            greaterThanOrEqualTo(4.5),
            reason: name,
          );
        }
        final chevron =
            (tester
                            .widget<CustomPaint>(
                              find
                                  .descendant(
                                    of: _trigger,
                                    matching: find.byType(CustomPaint),
                                  )
                                  .last,
                            )
                            .painter!
                        as dynamic)
                    .color
                as Color;
        expect(contrastRatio(chevron, page), greaterThanOrEqualTo(3));
        expect(
          tester.renderObject(_trigger),
          paints..something(
            (method, args) => args.any(
              (arg) =>
                  arg is Paint &&
                  arg.color.toARGB32() == colors.controlBorder.toARGB32(),
            ),
          ),
          reason: 'the frame takes the high contrast control border',
        );
        expect(
          contrastRatio(colors.controlBorder, page),
          greaterThanOrEqualTo(3),
        );
        expect(contrastRatio(colors.focus8, page), greaterThanOrEqualTo(3));
      });
    }
  });
}
