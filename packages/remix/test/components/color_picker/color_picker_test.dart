import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart'
    show NakedAreaSlider, NakedRadio, NakedSlider;
import 'package:remix/remix.dart';

const _blue = HSVColor.fromAHSV(1, 210, 0.5, 0.8);
const _swatches = [Color(0xFFFF0000), Color(0xFF808080), Color(0x8000FF00)];

final _style = ColorPickerStyler(
  area: BoxStyler(
    constraints: BoxConstraintsMix(minHeight: 100, maxHeight: 100),
  ),
);

void main() {
  var boundaryKey = GlobalKey();

  Widget host(Widget child, {TextDirection direction = TextDirection.ltr}) {
    boundaryKey = GlobalKey();

    return WidgetsApp(
      color: const Color(0xFF000000),
      builder: (context, _) => Directionality(
        textDirection: direction,
        child: Overlay(
          key: ValueKey(boundaryKey),
          initialEntries: [
            OverlayEntry(
              builder: (context) => Align(
                alignment: Alignment.topLeft,
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: SizedBox(width: 200, child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A picker whose owner accepts every request, or declines when told to.
  Widget controlled({
    HSVColor value = _blue,
    List<HSVColor>? requests,
    bool accept = true,
    bool enabled = true,
    bool showAlpha = true,
    List<Color> swatches = _swatches,
    ColorPickerStyler? style,
    TextDirection direction = TextDirection.ltr,
  }) {
    var current = value;

    return host(
      direction: direction,
      StatefulBuilder(
        builder: (context, setState) => RemixColorPicker(
          value: current,
          enabled: enabled,
          showAlpha: showAlpha,
          swatches: swatches,
          semanticLabel: 'Accent color',
          style: style ?? _style,
          onChanged: (next) {
            requests?.add(next);
            if (accept) setState(() => current = next);
          },
        ),
      ),
    );
  }

  final area = find.byType(NakedAreaSlider);
  final bars = find.byType(NakedSlider);
  final input = find.byType(EditableText);
  Finder thumbOf(Finder control) =>
      find.descendant(of: control, matching: find.byType(IgnorePointer)).first;

  Future<Color> pixel(WidgetTester tester, Offset position) async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    late Color color;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!;
      final offset =
          (position.dy.floor() * image.width + position.dx.floor()) * 4;
      color = Color.fromARGB(
        bytes.getUint8(offset + 3),
        bytes.getUint8(offset),
        bytes.getUint8(offset + 1),
        bytes.getUint8(offset + 2),
      );
      image.dispose();
    });

    return color;
  }

  Future<void> enter(WidgetTester tester, String text) async {
    await tester.tap(input);
    await tester.pump();
    await tester.enterText(input, text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump();
  }

  group('area', () {
    testWidgets('a drag requests saturation and brightness only', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));

      await tester.tapAt(tester.getTopLeft(area) + const Offset(150, 25));
      await tester.pump();

      expect(requests.single.saturation, closeTo(0.75, 1e-9));
      expect(requests.single.value, closeTo(0.75, 1e-9));
      expect(requests.single.hue, 210);
      expect(requests.single.alpha, 1);
    });

    testWidgets('the thumb is centered on the value and may overhang', (
      tester,
    ) async {
      await tester.pumpWidget(controlled());
      final origin = tester.getTopLeft(area);
      expect(
        tester.getCenter(thumbOf(area)),
        offsetMoreOrLessEquals(origin + const Offset(100, 20)),
      );

      await tester.pumpWidget(
        controlled(value: const HSVColor.fromAHSV(1, 210, 0, 1)),
      );
      expect(tester.getCenter(thumbOf(area)), offsetMoreOrLessEquals(origin));
    });

    testWidgets('a margin and padding on the area do not skew the pointer', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        controlled(
          requests: requests,
          style: ColorPickerStyler(
            area: BoxStyler(
              constraints: BoxConstraintsMix(minHeight: 100, maxHeight: 100),
              margin: EdgeInsetsMix.all(10),
              padding: EdgeInsetsMix.all(10),
            ),
          ),
        ),
      );
      final origin = tester.getTopLeft(area);
      expect(tester.getSize(area), const Size(200, 120));

      await tester.tapAt(origin + const Offset(20 + 40, 20 + 20));
      await tester.pump();
      expect(requests.last.saturation, closeTo(0.25, 1e-9));
      expect(requests.last.value, closeTo(0.75, 1e-9));
      expect(
        tester.getCenter(thumbOf(area)),
        offsetMoreOrLessEquals(origin + const Offset(60, 40)),
      );
    });

    testWidgets('the thumb follows asymmetric padding in either direction '
        'and may outgrow the area', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          controlled(
            value: const HSVColor.fromAHSV(1, 210, 0.25, 0.8),
            direction: direction,
            style: ColorPickerStyler(
              area: BoxStyler()
                  .height(100)
                  .padding(.only(left: 10, top: 4, right: 30, bottom: 16)),
              thumb: BoxStyler().size(120, 120),
            ),
          ),
        );
        final rtl = direction == TextDirection.rtl;

        expect(
          tester.getCenter(thumbOf(area)),
          offsetMoreOrLessEquals(
            tester.getTopLeft(area) + Offset(rtl ? 130 : 50, 20),
          ),
          reason: '$direction',
        );
        expect(tester.getSize(thumbOf(area)), const Size.square(120));
      }
    });

    testWidgets('right-to-left starts saturation on the right', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        controlled(requests: requests, direction: TextDirection.rtl),
      );
      final origin = tester.getTopLeft(area);
      expect(
        tester.getCenter(thumbOf(area)),
        offsetMoreOrLessEquals(origin + const Offset(100, 20)),
      );

      await tester.tapAt(origin + const Offset(150, 25));
      expect(requests.single.saturation, closeTo(0.25, 1e-9));
      final start = await pixel(tester, const Offset(198, 1));
      expect(start.g, greaterThan(0.97));
      expect(start.b, greaterThan(0.97));
    });

    testWidgets('paints white, the pure hue, and black at its corners', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(value: const HSVColor.fromAHSV(1, 120, 0.5, 0.5)),
      );

      final topLeft = await pixel(tester, const Offset(1, 1));
      final topRight = await pixel(tester, const Offset(198, 1));
      final bottom = await pixel(tester, const Offset(100, 99));
      expect(topLeft.r, greaterThan(0.97));
      expect(topLeft.b, greaterThan(0.97));
      expect(topRight.g, greaterThan(0.97));
      expect(topRight.r, lessThan(0.03));
      expect(bottom.g, lessThan(0.03));
    });
  });

  group('bars', () {
    testWidgets('hue keys step one degree, ten with Shift', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      await tester.tap(bars.first);
      await tester.pump();
      requests.clear();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      final first = requests.last.hue;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();

      expect(requests.last.hue - first, closeTo(10, 1e-6));
      expect(requests.last.saturation, 0.5);
      expect(requests.last.value, 0.8);
    });

    testWidgets('the opacity bar requests alpha', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      final box = tester.getRect(bars.at(1));
      await tester.tapAt(box.center);
      await tester.pump();

      expect(requests.last.alpha, closeTo(0.5, 0.01));
      expect(requests.last.hue, 210);
    });

    testWidgets('a thin bar still offers a 24 pixel target', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      final box = tester.getRect(bars.first);
      expect(box.height, 24);

      await tester.tapAt(box.topCenter + const Offset(0, 1));
      expect(requests, hasLength(1));
    });

    testWidgets('the gradient ends sit where the thumb center can reach', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(value: const HSVColor.fromAHSV(1, 0, 1, 1)),
      );
      final hue = tester.getRect(bars.first);
      expect(tester.getCenter(thumbOf(bars.first)).dx, hue.left + 10);

      await tester.pumpWidget(
        controlled(value: const HSVColor.fromAHSV(1, 360, 1, 1)),
      );
      expect(tester.getCenter(thumbOf(bars.first)).dx, hue.right - 10);
      final yellow = await pixel(
        tester,
        Offset(10 + 180 / 6, hue.center.dy - 3),
      );
      expect(yellow.r, greaterThan(0.97));
      expect(yellow.g, greaterThan(0.97));
      expect(yellow.b, lessThan(0.03));
    });

    testWidgets('a press maps the thumb travel, not the full bar, to hue', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      final hue = tester.getRect(bars.first);

      await tester.tapAt(Offset(hue.left + 10 + 45, hue.center.dy));
      expect(requests.last.hue, closeTo(90, 1e-6));
      await tester.tapAt(Offset(hue.left + 4, hue.center.dy));
      expect(requests.last.hue, 0);
    });

    testWidgets('a track margin moves the bar, its travel and its pointer '
        'map together', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        controlled(
          value: const HSVColor.fromAHSV(1, 0, 1, 1),
          requests: requests,
          style: _style.track(BoxStyler().margin(.only(left: 8, right: 12))),
        ),
      );
      final hue = tester.getRect(bars.first);
      expect(hue.width, 200);
      expect(tester.getCenter(thumbOf(bars.first)).dx, hue.left + 8 + 10);
      // The bar is painted from 8 to 188; nothing of it shows in the margin.
      expect((await pixel(tester, Offset(4, hue.center.dy))).a, 0);
      expect((await pixel(tester, Offset(192, hue.center.dy))).a, 0);
      expect((await pixel(tester, Offset(12, hue.center.dy))).r, 1);

      // Travel is 200 - 20 margin - 20 thumb = 160px for 360 degrees.
      await tester.tapAt(Offset(hue.left + 8 + 10 + 40, hue.center.dy));
      expect(requests.last.hue, closeTo(90, 1e-6));
      await tester.pump();
      expect(tester.getCenter(thumbOf(bars.first)).dx, hue.left + 18 + 40);
    });

    testWidgets('a narrow, padded track keeps the pointer and thumb on its '
        'painted rail', (tester) async {
      for (final direction in TextDirection.values) {
        final requests = <HSVColor>[];
        await tester.pumpWidget(
          controlled(
            value: const HSVColor.fromAHSV(1, 0, 1, 1),
            requests: requests,
            direction: direction,
            style: _style.track(
              BoxStyler().width(100).padding(.only(left: 6, right: 14)),
            ),
          ),
        );
        final rtl = direction == TextDirection.rtl;
        // The rail paints from 56 to 136; the thumb center travels 66 to 126.
        final start = rtl ? 126.0 : 66.0;
        final y = tester.getRect(bars.first).center.dy;
        expect(tester.getCenter(thumbOf(bars.first)).dx, start);

        await tester.tapAt(Offset(start + (rtl ? -15 : 15), y));
        await tester.pump();
        expect(requests.last.hue, closeTo(90, 1e-6), reason: '$direction');
        expect(
          tester.getCenter(thumbOf(bars.first)).dx,
          start + (rtl ? -15 : 15),
        );

        await tester.tapAt(Offset(start, y));
        expect(requests.last.hue, closeTo(0, 1e-6), reason: '$direction');
      }
    });

    testWidgets('a translated track paints and selects the same hue in '
        'either direction', (tester) async {
      for (final direction in TextDirection.values) {
        final requests = <HSVColor>[];
        await tester.pumpWidget(
          controlled(
            value: const HSVColor.fromAHSV(1, 0, 1, 1),
            requests: requests,
            direction: direction,
            style: _style.track(
              BoxStyler()
                  .width(144)
                  .padding(.horizontal(2))
                  .translate(16, 0, 0),
            ),
          ),
        );
        final hue = tester.getRect(bars.first);
        // Centered at 100 + 16, with 120px of thumb travel.
        final green = Offset(
          direction == TextDirection.ltr ? 96 : 136,
          hue.center.dy,
        );
        final color = await pixel(tester, green);
        expect(color.r, lessThan(0.05));
        expect(color.g, greaterThan(0.95));
        expect(color.b, lessThan(0.05));

        await tester.tapAt(green);
        await tester.pump();
        expect(requests, const [HSVColor.fromAHSV(1, 120, 1, 1)]);
        expect(tester.getCenter(thumbOf(bars.first)), green);
      }
    });

    testWidgets('clipping a rounded rail leaves the thumb overhang visible', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(
          value: const HSVColor.fromAHSV(1, 0, 1, 1),
          style: _style.track(
            BoxStyler()
                .height(12)
                .borderRadius(.circular(6))
                .clipBehavior(.antiAlias),
          ),
        ),
      );
      final center = tester.getCenter(thumbOf(bars.first));
      // Eight pixels from center is outside the 12px rail, inside the 20px thumb.
      expect(
        await pixel(tester, center + const Offset(0, 8)),
        const Color(0xFFFF0000),
      );
    });

    testWidgets('the thumb paints over the track foreground', (tester) async {
      await tester.pumpWidget(
        controlled(
          value: const HSVColor.fromAHSV(1, 0, 1, 1),
          showAlpha: false,
          style: _style.track(
            BoxStyler().foregroundDecoration(
              BoxDecorationMix(color: const Color(0xFF00FF00)),
            ),
          ),
        ),
      );

      final center = tester.getCenter(thumbOf(bars.first));
      expect(await pixel(tester, center), const Color(0xFFFF0000));
    });

    testWidgets('showAlpha false removes the opacity bar', (tester) async {
      await tester.pumpWidget(controlled(showAlpha: false));

      expect(bars, findsOneWidget);
    });
  });

  group('one model', () {
    testWidgets('hue survives zero saturation and a gray swatch', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      final hueThumb = tester.getCenter(thumbOf(bars.first));

      await tester.tapAt(tester.getTopLeft(area) + const Offset(0, 20));
      await tester.pump();
      expect(requests.last.saturation, 0);
      expect(requests.last.hue, 210);
      expect(tester.getCenter(thumbOf(bars.first)), hueThumb);

      await tester.tap(find.bySemanticsLabel('#808080'));
      await tester.pump();
      expect(requests.last.hue, 210);
      expect(requests.last.saturation, 0);
      expect(requests.last.value, closeTo(0.5, 0.01));
    });

    testWidgets('black keeps hue and saturation', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));

      await enter(tester, '#000000');

      expect(requests.last.value, 0);
      expect(requests.last.hue, 210);
      expect(requests.last.saturation, 0.5);
    });

    testWidgets('a declined request leaves every control on the old color', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests, accept: false));
      final before = tester.getCenter(thumbOf(area));

      await tester.tapAt(tester.getTopLeft(area) + const Offset(150, 25));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('#FF0000'));
      await tester.pump();

      expect(requests, hasLength(2));
      expect(tester.getCenter(thumbOf(area)), before);
      expect(tester.widget<EditableText>(input).controller.text, '#6699CC');
    });

    testWidgets('without a value the picker keeps its own and reports it', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            initialValue: _blue,
            style: _style,
            onChanged: requests.add,
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getTopLeft(area) + const Offset(150, 10),
      );
      await gesture.moveTo(tester.getTopLeft(area) + const Offset(260, -30));
      await gesture.up();
      await tester.pump();

      expect(requests.last, const HSVColor.fromAHSV(1, 210, 1, 1));
      expect(tester.widget<EditableText>(input).controller.text, '#0080FF');
      expect(
        tester.getCenter(thumbOf(area)),
        offsetMoreOrLessEquals(tester.getTopLeft(area) + const Offset(200, 0)),
      );
    });

    testWidgets('two presses in one frame both reach the color', (
      tester,
    ) async {
      for (final owned in [true, false]) {
        final requests = <HSVColor>[];
        await tester.pumpWidget(
          owned
              ? controlled(requests: requests)
              : host(
                  RemixColorPicker(
                    initialValue: _blue,
                    style: _style,
                    onChanged: requests.add,
                  ),
                ),
        );
        final hue = tester.getRect(bars.first);
        await tester.tapAt(Offset(hue.left + 10 + 90, hue.center.dy));
        await tester.tapAt(tester.getRect(bars.at(1)).center);
        await tester.pump();

        expect(requests, [
          _blue.withHue(180),
          _blue.withHue(180).withAlpha(0.5),
        ], reason: owned ? 'controlled' : 'uncontrolled');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a value without onChanged is read-only', (tester) async {
      await tester.pumpWidget(
        host(RemixColorPicker(value: _blue, style: _style)),
      );
      final handle = tester.ensureSemantics();
      final data = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single
          .getSemanticsData();

      expect(data.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
      handle.dispose();
    });
  });

  group('consecutive edits', () {
    const areaLabel = 'Saturation and brightness';
    const red = HSVColor.fromAHSV(1, 0, 1, 1);

    void perform(String label, ui.SemanticsAction action) {
      final node = find.semantics.byLabel(label).evaluate().single;
      node.owner!.performAction(node.id, action);
      if (action == ui.SemanticsAction.focus) {
        FocusManager.instance.applyFocusChangesIfNeeded();
      }
    }

    for (final owned in [true, false]) {
      Widget picker(List<HSVColor> requests, {HSVColor value = _blue}) => owned
          ? controlled(value: value, requests: requests)
          : host(
              RemixColorPicker(
                initialValue: value,
                style: _style,
                onChanged: requests.add,
              ),
            );

      for (final frame in [false, true]) {
        final mode = '${owned ? "controlled" : "uncontrolled"}, frame=$frame';

        for (final (action, key, saturation) in [
          ('Left', LogicalKeyboardKey.arrowLeft, 0.99),
          ('Home', LogicalKeyboardKey.home, 0.0),
          ('semantic decrease', null, 0.99),
        ]) {
          testWidgets('red then $action ($mode)', (tester) async {
            final requests = <HSVColor>[];
            await tester.pumpWidget(
              picker(requests, value: _blue.withSaturation(0.01)),
            );
            await tester.enterText(input, '#FF0000');
            await tester.pump();
            await tester.testTextInput.receiveAction(TextInputAction.done);
            expect(requests, [red]);
            if (frame) await tester.pump();
            if (key == null) {
              perform(areaLabel, ui.SemanticsAction.decrease);
            } else {
              perform(areaLabel, ui.SemanticsAction.focus);
              await tester.sendKeyEvent(key);
            }
            await tester.pump();
            expect(requests, [red, red.withSaturation(saturation)]);
          });
        }

        testWidgets('Right then Up keeps both axes ($mode)', (tester) async {
          final requests = <HSVColor>[];
          await tester.pumpWidget(picker(requests));
          perform(areaLabel, ui.SemanticsAction.focus);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          if (frame) await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await tester.pump();
          final right = _blue.withSaturation(0.51);
          expect(requests, [right, right.withValue(0.81)]);
        });

        testWidgets('keys and semantic steps on both bars ($mode)', (
          tester,
        ) async {
          final initial = _blue.withHue(1);
          final requests = <HSVColor>[];
          await tester.pumpWidget(picker(requests, value: initial));
          perform('Hue', ui.SemanticsAction.focus);
          await tester.sendKeyEvent(LogicalKeyboardKey.end);
          if (frame) await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          if (frame) await tester.pump();
          perform('Hue', ui.SemanticsAction.decrease);
          if (frame) await tester.pump();
          perform('Opacity', ui.SemanticsAction.decrease);
          if (frame) await tester.pump();
          perform('Opacity', ui.SemanticsAction.decrease);
          await tester.pump();
          final hue = initial.withHue(358);
          expect(requests, [
            initial.withHue(360),
            initial.withHue(359),
            hue,
            hue.withAlpha(0.99),
            hue.withAlpha(0.98),
          ]);
        });

        testWidgets('a press can return to either painted thumb ($mode)', (
          tester,
        ) async {
          final requests = <HSVColor>[];
          await tester.pumpWidget(picker(requests));
          for (final bar in [bars.first, bars.last]) {
            final original = tester.getCenter(thumbOf(bar));
            await tester.tapAt(tester.getCenter(bar));
            if (frame) await tester.pump();
            await tester.tapAt(original);
            await tester.pump();
          }
          expect(requests, [
            _blue.withHue(180),
            _blue,
            _blue.withAlpha(0.5),
            _blue,
          ]);
        });

        testWidgets('a drag keeps tracking after a semantic edit ($mode)', (
          tester,
        ) async {
          final requests = <HSVColor>[];
          await tester.pumpWidget(picker(requests));
          final center = tester.getCenter(bars.first);
          final gesture = await tester.startGesture(center);
          await gesture.moveBy(const Offset(45, 0));
          if (frame) await tester.pump();
          perform('Hue', ui.SemanticsAction.increase);
          if (frame) await tester.pump();
          // Move less than a degree, back to the last pointer value.
          await gesture.moveBy(const Offset(0.1, 0));
          await gesture.moveTo(center);
          await gesture.up();
          await tester.pump();
          expect(requests, [
            _blue.withHue(180),
            _blue.withHue(270),
            _blue.withHue(271),
            _blue.withHue(270),
            _blue.withHue(180),
          ]);
        });

        testWidgets('owner replacement ends pending edits ($mode)', (
          tester,
        ) async {
          final requests = <HSVColor>[];
          HSVColor? value = owned ? _blue : null;
          late StateSetter replace;
          await tester.pumpWidget(
            host(
              StatefulBuilder(
                builder: (context, setState) {
                  replace = setState;
                  return RemixColorPicker(
                    value: value,
                    initialValue: _blue,
                    onChanged: requests.add,
                  );
                },
              ),
            ),
          );
          perform('Hue', ui.SemanticsAction.increase);
          replace(() => value = red);
          if (frame) await tester.pump();
          perform('Hue', ui.SemanticsAction.increase);
          await tester.pump();
          perform('Hue', ui.SemanticsAction.increase);
          await tester.pump();
          expect(requests, [
            _blue.withHue(211),
            frame ? red.withHue(1) : _blue.withHue(212),
            red.withHue(1),
          ]);
          final hue = find.semantics
              .byLabel('Hue')
              .evaluate()
              .single
              .getSemanticsData();
          expect(hue.value, '0 degrees');
          expect(hue.hasAction(ui.SemanticsAction.decrease), isFalse);
          expect(tester.widget<EditableText>(input).controller.text, '#FF0000');
        });
      }

      testWidgets('a semantic step consumes a draft once (controlled=$owned)', (
        tester,
      ) async {
        final requests = <HSVColor>[];
        await tester.pumpWidget(picker(requests));
        await tester.enterText(input, '#FF0000');
        await tester.pump();
        expect(requests, isEmpty);
        perform(areaLabel, ui.SemanticsAction.decrease);
        perform('Hue', ui.SemanticsAction.increase);
        perform('Hue', ui.SemanticsAction.focus);
        await tester.pump();
        final next = red.withSaturation(0.99);
        expect(requests, [red, next, next.withHue(1)]);
      });
    }

    testWidgets('declined edits expire even if the owner never rebuilds', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests, accept: false));
      final original = tester.getCenter(thumbOf(bars.first));
      perform('Hue', ui.SemanticsAction.increase);
      perform('Hue', ui.SemanticsAction.increase);
      await tester.pump();
      perform('Hue', ui.SemanticsAction.increase);
      await tester.pump();
      expect(requests, [
        _blue.withHue(211),
        _blue.withHue(212),
        _blue.withHue(211),
      ]);
      expect(tester.getCenter(thumbOf(bars.first)), original);
      expect(
        find.semantics
            .byLabel('Hue')
            .evaluate()
            .single
            .getSemanticsData()
            .value,
        '210 degrees',
      );
    });
  });

  group('hex input', () {
    testWidgets('shows the color and follows the other controls', (
      tester,
    ) async {
      await tester.pumpWidget(controlled());
      expect(tester.widget<EditableText>(input).controller.text, '#6699CC');

      await tester.tapAt(tester.getRect(bars.at(1)).center);
      await tester.pump();
      expect(tester.widget<EditableText>(input).controller.text, '#6699CC80');
    });

    testWidgets('Enter applies 3, 6 and 8 digit text', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));

      await enter(tester, '0f0');
      expect(requests.last, const HSVColor.fromAHSV(1, 120, 1, 1));
      expect(tester.widget<EditableText>(input).controller.text, '#00FF00');

      await enter(tester, '#3366cc');
      expect(requests.last.hue, 220);
      expect(requests.last.saturation, closeTo(0.75, 1e-9));
      expect(requests.last.value, closeTo(0.8, 1e-9));
      expect(tester.widget<EditableText>(input).controller.text, '#3366CC');

      await enter(tester, '#ff000080');
      expect(requests.last.hue, 0);
      expect(requests.last.alpha, closeTo(0.5, 0.01));
    });

    testWidgets('Enter on text that is not a color marks the error and '
        'requests nothing; Escape restores the text', (tester) async {
      final handle = tester.ensureSemantics();
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));

      await enter(tester, '#12');
      expect(requests, isEmpty);
      String hint() => find.semantics
          .byLabel('Hex color')
          .evaluate()
          .single
          .getSemanticsData()
          .hint;
      expect(hint(), 'Enter a hex color');

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(tester.widget<EditableText>(input).controller.text, '#6699CC');
      expect(hint(), isEmpty);
      handle.dispose();
    });

    Offset hueAt(WidgetTester tester, double degrees) {
      final hue = tester.getRect(bars.first);

      return Offset(hue.left + 10 + degrees / 2, hue.center.dy);
    }

    testWidgets('a typed color commits before a hue press, which then '
        'changes the typed color', (tester) async {
      for (final owned in [true, false]) {
        final requests = <HSVColor>[];
        await tester.pumpWidget(
          owned
              ? controlled(requests: requests)
              : host(
                  RemixColorPicker(
                    initialValue: _blue,
                    style: _style,
                    onChanged: requests.add,
                  ),
                ),
        );
        await tester.tap(input);
        await tester.enterText(input, '#ff0000');
        await tester.tapAt(hueAt(tester, 180));
        await tester.pump();
        await tester.pump();

        expect(requests, const [
          HSVColor.fromAHSV(1, 0, 1, 1),
          HSVColor.fromAHSV(1, 180, 1, 1),
        ], reason: owned ? 'controlled' : 'uncontrolled');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a focused field without an edit requests nothing when the '
        'hue bar takes focus', (tester) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            initialValue: _blue,
            style: _style,
            onChanged: requests.add,
          ),
        ),
      );
      await tester.tap(input);
      await tester.pump();
      await tester.tapAt(hueAt(tester, 180));
      await tester.pump();
      await tester.pump();

      expect(requests, [_blue.withHue(180)]);
      expect(tester.widget<EditableText>(input).controller.text, '#66CCCC');
    });

    testWidgets('a focused field follows the owner and Tab requests nothing', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      final value = ValueNotifier(_blue);
      addTearDown(value.dispose);
      await tester.pumpWidget(
        host(
          ValueListenableBuilder(
            valueListenable: value,
            builder: (context, value, _) => RemixColorPicker(
              value: value,
              style: _style,
              onChanged: requests.add,
            ),
          ),
        ),
      );
      await tester.tap(input);
      await tester.pump();

      value.value = const HSVColor.fromAHSV(1, 120, 1, 1);
      await tester.pump();
      expect(tester.widget<EditableText>(input).controller.text, '#00FF00');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();

      expect(requests, isEmpty);
    });

    testWidgets('disabling a focused field drops its draft', (tester) async {
      final requests = <HSVColor>[];
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      await tester.pumpWidget(
        host(
          ValueListenableBuilder(
            valueListenable: enabled,
            builder: (context, enabled, _) => RemixColorPicker(
              value: _blue,
              enabled: enabled,
              style: _style,
              onChanged: requests.add,
            ),
          ),
        ),
      );
      await tester.tap(input);
      await tester.enterText(input, '#ff0000');
      await tester.pump();

      enabled.value = false;
      await tester.pump();
      await tester.pump();

      expect(requests, isEmpty);
      expect(tester.widget<EditableText>(input).controller.text, '#6699CC');
    });

    for (final hide in [true, false]) {
      testWidgets('${hide ? 'Hiding the field' : 'Escape on equal text'} '
          'discards the draft before the owner changes', (tester) async {
        final requests = <HSVColor>[];
        var color = _blue;
        var visible = true;
        late StateSetter update;
        await tester.pumpWidget(
          host(
            StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return RemixColorPicker(
                  value: color,
                  showInput: visible,
                  onChanged: requests.add,
                  style: _style
                      .inputText(TextStyler().color(const Color(0xFF000000)))
                      .onFocused(
                        ColorPickerStyler().inputText(
                          TextStyler().color(const Color(0xFFFF0000)),
                        ),
                      ),
                );
              },
            ),
          ),
        );
        await tester.enterText(input, '#FF0000');
        await tester.pump();
        if (hide) {
          update(() => visible = false);
          await tester.pump();
          expect(input, findsNothing);
        } else {
          await tester.enterText(input, '#6699CC');
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pump();
          expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);
        }
        update(() {
          color = const HSVColor.fromAHSV(1, 120, 1, 1);
          visible = true;
        });
        await tester.pump();
        final field = tester.widget<EditableText>(input);
        expect(field.controller.text, '#00FF00');
        expect(field.focusNode.hasFocus, !hide);
        expect(
          field.style.color,
          hide ? const Color(0xFF000000) : const Color(0xFFFF0000),
        );
        await tester.tap(input);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(requests, isEmpty);
      });
    }

    testWidgets('an owner that moves focus on submit gets the edit once', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      var color = _blue;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => RemixColorPicker(
              value: color,
              style: _style,
              onChanged: (next) {
                requests.add(next);
                setState(() => color = next);
                FocusManager.instance.primaryFocus?.nextFocus();
              },
            ),
          ),
        ),
      );

      await enter(tester, '#ff0000');

      expect(requests, const [HSVColor.fromAHSV(1, 0, 1, 1)]);
    });

    testWidgets('a declined submission shows the owner color again', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests, accept: false));

      await enter(tester, '#ff0000');

      expect(requests, const [HSVColor.fromAHSV(1, 0, 1, 1)]);
      expect(tester.widget<EditableText>(input).controller.text, '#6699CC');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(requests, hasLength(1));
    });

    testWidgets('a touch outside the field commits its edit before the '
        "touched button's callback", (tester) async {
      final requests = <HSVColor>[];
      final seen = <HSVColor?>[];
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RemixColorPicker(
                initialValue: _blue,
                style: _style,
                onChanged: requests.add,
              ),
              GestureDetector(
                key: const ValueKey('done'),
                behavior: HitTestBehavior.opaque,
                onTap: () => seen.add(requests.lastOrNull),
                child: const SizedBox(width: 200, height: 40),
              ),
            ],
          ),
        ),
      );
      await tester.tap(input);
      await tester.enterText(input, '#ff0000');

      await tester.tap(find.byKey(const ValueKey('done')));
      await tester.pump();
      await tester.pump();

      const red = HSVColor.fromAHSV(1, 0, 1, 1);
      expect(requests, const [red]);
      expect(seen, const [red]);
    });

    testWidgets('a press outside the field keeps the platform focus rule: '
        'a mouse unfocuses, a touch only on the web', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RemixColorPicker(initialValue: _blue, style: _style),
              GestureDetector(
                key: const ValueKey('outside'),
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: const SizedBox(width: 200, height: 40),
              ),
            ],
          ),
        ),
      );
      final focus = tester.widget<EditableText>(input).focusNode;
      final outside = find.byKey(const ValueKey('outside'));

      await tester.tap(input);
      await tester.pump();
      await tester.tap(outside);
      await tester.pump();
      expect(focus.hasFocus, !kIsWeb);

      await tester.tap(input);
      await tester.pump();

      await tester.tap(outside, kind: ui.PointerDeviceKind.mouse);
      await tester.pump();
      expect(focus.hasFocus, isFalse);
    });

    testWidgets('a field fragment is dropped when the field loses focus', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      await tester.tap(input);
      await tester.enterText(input, '#ff');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();
      expect(requests, isEmpty);
      expect(
        RemixColorPicker.tryParseHex(
          tester.widget<EditableText>(input).controller.text,
        ),
        isNotNull,
      );
    });

    testWidgets('without alpha, typed alpha digits are ignored', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        controlled(
          value: _blue.withAlpha(0.4),
          requests: requests,
          showAlpha: false,
        ),
      );
      expect(tester.widget<EditableText>(input).controller.text, '#6699CC');

      await enter(tester, '#ff000080');
      expect(requests.last.alpha, 0.4);
      expect(requests.last.hue, 0);
    });

    testWidgets('pasted text that is not a whole hex color changes nothing', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));

      for (final text in ['rgb(255, 0, 0)', '#0000FF800']) {
        await enter(tester, text);
        expect(requests, isEmpty, reason: text);
        expect(
          tester.widget<EditableText>(input).controller.text,
          '#6699CC',
          reason: text,
        );
      }
    });

    testWidgets('a full hex edit stays on one line at 200% text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.letterSpacingOverrideTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearLetterSpacingOverrideTestValue,
      );
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        controlled(
          requests: requests,
          style: _style
              .input(
                BoxStyler()
                    .height(36)
                    .padding(.horizontal(10))
                    .alignment(.centerLeft),
              )
              .inputText(TextStyler().fontSize(13)),
        ),
      );
      const text = '#FF000080';
      await tester.enterText(input, text);
      await tester.pumpAndSettle();
      final editor = tester.state<EditableTextState>(input).renderEditable;
      Offset caret(int offset) => editor.localToGlobal(
        editor.getLocalRectForCaret(TextPosition(offset: offset)).center,
      );
      expect(caret(0).dy, caret(text.length).dy);
      expect(
        caret(text.length).dx,
        lessThanOrEqualTo(tester.getRect(area).right),
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(requests.single.toColor().toARGB32(), 0x80FF0000);
      expect(tester.widget<EditableText>(input).controller.text, text);
    });

    testWidgets('paste rejects an embedded newline before filtering it', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      await tester.showKeyboard(input);
      final editable = tester.state<EditableTextState>(input);
      expect(
        editable.widget.keyboardType,
        kIsWeb ? TextInputType.multiline : TextInputType.text,
      );
      expect(editable.widget.textInputAction, TextInputAction.done);
      editable.selectAll(SelectionChangedCause.keyboard);
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') return {'text': '#FF\n0000'};
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await editable.pasteText(SelectionChangedCause.keyboard);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(requests, isEmpty);
      expect(editable.widget.controller.text, '#6699CC');
      expect(editable.widget.focusNode.hasFocus, isTrue);
    });

    testWidgets(
      'outer spaces are allowed but a long invalid paste is rejected',
      (tester) async {
        final requests = <HSVColor>[];
        await tester.pumpWidget(controlled(requests: requests));
        await enter(tester, '${' ' * 20000}!');
        expect(requests, isEmpty);
        await enter(tester, '  #0f0  ');
        expect(requests, const [HSVColor.fromAHSV(1, 120, 1, 1)]);
      },
    );

    test('formatHex and tryParseHex round-trip', () {
      expect(RemixColorPicker.formatHex(const Color(0xFF2F6BFF)), '#2F6BFF');
      expect(RemixColorPicker.formatHex(const Color(0x802F6BFF)), '#2F6BFF80');
      expect(
        RemixColorPicker.tryParseHex('#2f6bff80'),
        const Color(0x802F6BFF),
      );
      expect(RemixColorPicker.tryParseHex('abc'), const Color(0xFFAABBCC));
      expect(RemixColorPicker.tryParseHex('#abcd'), const Color(0xDDAABBCC));
      for (final bad in ['', '#', '#12', '#12345', '#1234567', 'red', '#ggg']) {
        expect(RemixColorPicker.tryParseHex(bad), isNull, reason: bad);
      }
    });
  });

  group('swatches', () {
    testWidgets('a tap requests the swatch; the matching one is checked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests));
      bool checked(String label) =>
          find.semantics
              .byLabel(label)
              .evaluate()
              .single
              .getSemanticsData()
              .flagsCollection
              .isChecked ==
          ui.CheckedState.isTrue;
      expect(checked('#FF0000'), isFalse);

      await tester.tap(find.bySemanticsLabel('#00FF0080'));
      await tester.pump();
      expect(requests.last.hue, 120);
      expect(requests.last.alpha, closeTo(0.5, 0.01));
      expect(checked('#00FF0080'), isTrue);
      expect(checked('#FF0000'), isFalse);
      handle.dispose();
    });

    testWidgets('a leading part shares the row, outside the swatch group', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            initialValue: _blue,
            swatches: _swatches,
            onChanged: requests.add,
            style: _style.swatches(FlexBoxStyler().spacing(6)),
            swatchesLeading: (context, value) => Semantics(
              container: true,
              label: 'Save ${RemixColorPicker.formatHex(value.toColor())}',
              child: const SizedBox.square(dimension: 28),
            ),
          ),
        ),
      );
      final leading = tester.getRect(find.bySemanticsLabel('Save #6699CC'));
      final first = tester.getRect(find.bySemanticsLabel('#FF0000'));
      final second = tester.getRect(find.bySemanticsLabel('#808080'));
      expect(first.left, leading.right + 6);
      expect(second.left, first.right + 6);
      expect(first.center.dy, leading.center.dy);

      final group = find.semantics.byLabel('Swatches');
      expect(
        find.semantics.descendant(
          of: group,
          matching: find.semantics.byLabel('#FF0000'),
        ),
        findsOne,
      );
      expect(
        find.semantics.descendant(
          of: group,
          matching: find.semantics.byLabel('Save #6699CC'),
        ),
        findsNothing,
      );

      // The part follows the picker's own color.
      await tester.tap(find.bySemanticsLabel('#FF0000'));
      await tester.pump();
      expect(find.bySemanticsLabel('Save #FF0000'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a leading part alone still shows the row', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            value: _blue,
            style: _style,
            swatchesLeading: (context, value) => const Text('add'),
          ),
        ),
      );

      expect(find.text('add'), findsOneWidget);
      expect(find.semantics.byLabel('Swatches'), findsNothing);
      handle.dispose();
    });

    testWidgets('a header sits above the area, details under the input', (
      tester,
    ) async {
      final seen = <String, HSVColor>{};
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            initialValue: _blue,
            swatches: _swatches,
            style: _style,
            header: (context, value) {
              seen['header'] = value;

              return const SizedBox(key: ValueKey('header'), height: 30);
            },
            details: (context, value) {
              seen['details'] = value;

              return const SizedBox(key: ValueKey('details'), height: 20);
            },
          ),
        ),
      );
      final header = tester.getRect(find.byKey(const ValueKey('header')));
      final details = tester.getRect(find.byKey(const ValueKey('details')));
      expect(header.top, 0);
      expect(header.width, 200);
      expect(tester.getRect(area).top, header.bottom);
      expect(details.top, tester.getRect(input).bottom);
      expect(
        tester.getRect(find.bySemanticsLabel('#FF0000')).top,
        greaterThanOrEqualTo(details.bottom),
      );
      expect(seen, {'header': _blue, 'details': _blue});

      await tester.tap(find.bySemanticsLabel('#FF0000'));
      await tester.pump();
      expect(seen['header'], const HSVColor.fromAHSV(1, 0, 1, 1));
      expect(seen['details'], seen['header']);
    });

    testWidgets('arrow keys scroll a hidden swatch into view', (tester) async {
      final swatches = [
        for (var hue = 0; hue < 360; hue += 30)
          HSVColor.fromAHSV(1, hue.toDouble(), 1, 1).toColor(),
      ];
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            value: _blue,
            onChanged: (_) {},
            showAlpha: false,
            showInput: false,
            swatches: swatches,
            style: _style.swatches(
              FlexBoxStyler().wrap(
                WidgetModifierConfig.scrollView(scrollDirection: .horizontal),
              ),
            ),
          ),
        ),
      );
      final viewport = tester.getRect(find.byType(Scrollable));
      final last = find.byType(NakedRadio<int>).last;
      expect(viewport.contains(tester.getRect(last).centerRight), isFalse);

      await tester.tapAt(tester.getCenter(area));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var i = 1; i < swatches.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      }
      await tester.pumpAndSettle();

      final lastRect = tester.getRect(last);
      expect(viewport.contains(lastRect.centerLeft), isTrue);
      expect(lastRect.right, lessThanOrEqualTo(viewport.right + 0.01));
    });

    testWidgets('focus stays on a swatch when the list reorders', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const red = Color(0xFFFF0000);
      const blue = Color(0xFF0000FF);
      final swatches = ValueNotifier(const [red, blue, red]);
      addTearDown(swatches.dispose);
      await tester.pumpWidget(
        host(
          ValueListenableBuilder(
            valueListenable: swatches,
            builder: (context, swatches, _) => RemixColorPicker(
              value: _blue,
              onChanged: (_) {},
              showAlpha: false,
              showInput: false,
              swatches: swatches,
              style: _style,
            ),
          ),
        ),
      );
      String focused() => find.semantics
          .byPredicate(
            (node) =>
                node
                    .getSemanticsData()
                    .flagsCollection
                    .isFocused
                    .toBoolOrNull() ==
                true,
          )
          .evaluate()
          .map((node) => node.getSemanticsData().label)
          .firstWhere((label) => label.isNotEmpty);
      await tester.tapAt(tester.getCenter(area));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(focused(), '#0000FF');

      swatches.value = const [blue, red, red];
      await tester.pump();
      expect(focused(), '#0000FF');
      handle.dispose();
    });

    testWidgets('a scrollable swatch row accepts a leading part and max size', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            initialValue: _blue,
            swatchesLeading: (_, _) => const Text('Add'),
            swatches: _swatches,
            style: _style.swatches(
              FlexBoxStyler()
                  .mainAxisSize(.max)
                  .wrap(
                    WidgetModifierConfig.scrollView(
                      scrollDirection: .horizontal,
                    ),
                  ),
            ),
            onChanged: requests.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Add'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('#FF0000'));
      expect(requests, const [HSVColor.fromAHSV(1, 0, 1, 1)]);
    });

    for (final pointer in [true, false]) {
      testWidgets('a swatch survives the draft callback clearing its list '
          'on ${pointer ? 'tap' : 'semantic activation'}', (tester) async {
        final swatches = [const Color(0xFF00FF00)];
        final requests = <HSVColor>[];
        await tester.pumpWidget(
          host(
            RemixColorPicker(
              initialValue: _blue,
              swatches: swatches,
              onChanged: (value) {
                requests.add(value);
                swatches.clear();
              },
            ),
          ),
        );
        await tester.enterText(input, '#FF0000');
        await tester.pump();
        if (pointer) {
          await tester.tap(find.byType(NakedRadio<int>));
        } else {
          final node = find.semantics.byLabel('#00FF00').evaluate().single;
          node.owner!.performAction(node.id, ui.SemanticsAction.tap);
        }
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(requests, const [
          HSVColor.fromAHSV(1, 0, 1, 1),
          HSVColor.fromAHSV(1, 120, 1, 1),
        ]);
      });
    }

    testWidgets('a leading part keeps the swatch row direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          RemixColorPicker(
            value: _blue,
            swatches: _swatches,
            style: _style.swatches(FlexBoxStyler().textDirection(.rtl)),
            swatchesLeading: (context, value) =>
                const SizedBox.square(dimension: 28),
          ),
        ),
      );

      expect(
        tester.getRect(find.bySemanticsLabel('#FF0000')).left,
        greaterThan(tester.getRect(find.bySemanticsLabel('#808080')).left),
      );
    });

    testWidgets('no swatches, no group', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(controlled(swatches: const []));

      expect(find.semantics.byLabel('Swatches'), findsNothing);
      handle.dispose();
    });
  });

  group('focus and semantics', () {
    testWidgets('Tab visits area, hue, opacity, input, then the swatches', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final requests = <HSVColor>[];
      await tester.pumpWidget(
        controlled(
          value: const HSVColor.fromAHSV(1, 0, 1, 1),
          requests: requests,
          accept: false,
        ),
      );
      await tester.tapAt(tester.getCenter(area));
      await tester.pump();
      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        order.add(
          find.semantics
              .byPredicate(
                (node) =>
                    node
                        .getSemanticsData()
                        .flagsCollection
                        .isFocused
                        .toBoolOrNull() ==
                    true,
              )
              .evaluate()
              .map((node) => node.getSemanticsData().label)
              .firstWhere((label) => label.isNotEmpty),
        );
      }

      expect(order, ['Hue', 'Opacity', 'Hex color', '#FF0000']);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(requests.last.saturation, 0);
      expect(requests.last.hue, 0);
      handle.dispose();
    });

    testWidgets('each control names itself and speaks its value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(controlled());
      SemanticsData data(String label) =>
          find.semantics.byLabel(label).evaluate().single.getSemanticsData();

      expect(find.semantics.byLabel('Accent color'), findsOne);
      expect(
        data('Saturation and brightness').value,
        'Saturation 50%, brightness 80%',
      );
      expect(
        data('Saturation and brightness').flagsCollection.isSlider,
        isTrue,
      );
      expect(find.semantics.byLabel('Brightness'), findsNothing);
      expect(data('Hue').value, '210 degrees');
      expect(data('Hue').flagsCollection.isSlider, isTrue);
      expect(data('Opacity').value, '100%');
      expect(data('Hex color').flagsCollection.isTextField, isTrue);
      expect(data('Hex color').value, '#6699CC');
      expect(find.semantics.byLabel('Swatches'), findsOne);

      final node = find.semantics.byLabel('Hue').evaluate().single;
      node.owner!.performAction(node.id, ui.SemanticsAction.increase);
      await tester.pump();
      expect(data('Hue').value, '211 degrees');

      final areaNode = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single;
      areaNode.owner!.performAction(
        areaNode.id,
        ui.SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Decrease brightness'),
        ),
      );
      await tester.pump();
      expect(
        data('Saturation and brightness').value,
        'Saturation 50%, brightness 79%',
      );
      handle.dispose();
    });

    testWidgets('a disabled picker takes no focus and requests nothing', (
      tester,
    ) async {
      final requests = <HSVColor>[];
      await tester.pumpWidget(controlled(requests: requests, enabled: false));
      await tester.tapAt(tester.getCenter(area));
      await tester.tapAt(tester.getRect(bars.first).center);
      await tester.tap(find.bySemanticsLabel('#FF0000'), warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(requests, isEmpty);
      expect(
        FocusManager.instance.primaryFocus?.context?.widget,
        isNot(isA<Focus>().having((f) => f.onKeyEvent, 'keys', isNotNull)),
      );
    });
  });

  group('style', () {
    testWidgets('inputText applies its Mix modifier around the editable', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(
          style: _style.inputText(
            TextStyler().wrap(WidgetModifierConfig.opacity(0.45)),
          ),
        ),
      );
      expect(
        find.ancestor(
          of: input,
          matching: find.byWidgetPredicate(
            (widget) => widget is Opacity && widget.opacity == 0.45,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('spec sizes reach the area, bar, thumb and swatch', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(
          style: ColorPickerStyler(
            area: BoxStyler(
              constraints: BoxConstraintsMix(minHeight: 80, maxHeight: 80),
            ),
            track: BoxStyler(
              constraints: BoxConstraintsMix(minHeight: 30, maxHeight: 30),
            ),
            thumb: BoxStyler(
              constraints: BoxConstraintsMix.size(const Size.square(26)),
            ),
            swatch: BoxStyler(
              constraints: BoxConstraintsMix.size(const Size.square(36)),
            ),
          ).spacing(7),
        ),
      );

      expect(tester.getSize(area).height, 80);
      expect(tester.getSize(bars.first).height, 30);
      expect(tester.getSize(thumbOf(bars.first)), const Size.square(26));
      expect(tester.getSize(thumbOf(area)), const Size.square(26));
      expect(tester.getTopLeft(bars.first).dy, 87);
      expect(
        tester.getSize(find.bySemanticsLabel('#FF0000')),
        const Size.square(36),
      );
    });

    testWidgets('a bare resolved spec lays out with the default sizes', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const RemixColorPicker(
            styleSpec: ColorPickerSpec(),
            swatches: _swatches,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(area), const Size(200, 160));
      expect(tester.getSize(bars.first), const Size(200, 24));
      expect(tester.getSize(thumbOf(area)), const Size.square(20));
      expect(tester.getSize(thumbOf(bars.first)), const Size.square(20));
      expect(
        tester.getSize(find.bySemanticsLabel('#FF0000')),
        const Size.square(28),
      );
    });

    testWidgets('an inherited style overrides the defaults and yields to the '
        'local style', (tester) async {
      Widget picker(ColorPickerStyler local) => host(
        StyleProvider<ColorPickerSpec>(
          style: ColorPickerStyler(area: BoxStyler().height(80)),
          child: RemixColorPicker(style: local),
        ),
      );

      await tester.pumpWidget(picker(ColorPickerStyler()));
      expect(tester.getSize(area).height, 80);

      await tester.pumpWidget(
        picker(ColorPickerStyler(area: BoxStyler().height(60))),
      );
      expect(tester.getSize(area).height, 60);
    });

    testWidgets('a focus variant reaches the input text and cursor', (
      tester,
    ) async {
      const idle = Color(0xFF000000);
      const focused = Color(0xFFFF0000);
      await tester.pumpWidget(
        controlled(
          style: _style
              .inputText(TextStyler().color(idle))
              .onFocused(
                ColorPickerStyler(inputText: TextStyler().color(focused)),
              ),
        ),
      );
      expect(tester.widget<EditableText>(input).style.color, idle);

      await tester.tap(input);
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(input).style.color, focused);
      expect(tester.widget<EditableText>(input).cursorColor, focused);
    });

    testWidgets('a focus variant styles only the focused control', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(
          style: _style.onFocused(
            ColorPickerStyler(
              thumb: BoxStyler(
                constraints: BoxConstraintsMix.size(const Size.square(30)),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(thumbOf(area)), const Size.square(20));

      await tester.tap(bars.first);
      await tester.pumpAndSettle();

      expect(tester.getSize(thumbOf(bars.first)), const Size.square(30));
      expect(tester.getSize(thumbOf(area)), const Size.square(20));
      expect(tester.getSize(thumbOf(bars.at(1))), const Size.square(20));
    });

    testWidgets('a selected variant styles only the matching swatch', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(
          value: const HSVColor.fromAHSV(1, 0, 1, 1),
          style: _style.onSelected(
            ColorPickerStyler(
              swatchChip: BoxStyler(
                constraints: BoxConstraintsMix.size(const Size.square(10)),
              ),
            ),
          ),
        ),
      );
      Size chip(String label) => tester.getSize(
        find
            .descendant(
              of: find.bySemanticsLabel(label),
              matching: find.byType(CustomPaint),
            )
            .first,
      );

      expect(chip('#FF0000'), const Size.square(10));
      expect(chip('#808080'), const Size.square(24));
    });

    testWidgets('a transparent color shows the checker in the opacity thumb', (
      tester,
    ) async {
      await tester.pumpWidget(
        controlled(
          value: const HSVColor.fromAHSV(0, 0, 1, 1),
          style: _style.merge(
            ColorPickerStyler(
              checkerColor: const Color(0xFF0000FF),
              checkerBackground: const Color(0xFF00FF00),
              checkerSize: 4,
            ),
          ),
        ),
      );
      final alpha = tester.getRect(bars.at(1));

      expect(
        await pixel(tester, Offset(alpha.left + 10, alpha.center.dy - 8)),
        const Color(0xFF00FF00),
      );
      expect(
        await pixel(tester, Offset(alpha.left + 10, alpha.center.dy - 4)),
        const Color(0xFF0000FF),
      );
    });
  });
}
