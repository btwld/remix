import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);
const _boundary = Key('boundary');

/// Ten 32px rows 8px apart (392px) in a 240 x 196 area: the content is twice
/// the viewport, so the 190px track holds a 95px thumb.
Widget _area({
  required ScrollController controller,
  ScrollController? horizontal,
  FortalScrollAreaOrientation orientation = .vertical,
  FortalScrollbars scrollbars = .auto,
  double fade = 28,
  double width = 240,
  double height = 196,
  int rows = 10,
  double rowExtent = 32,
  double gap = 8,
  bool reduceMotion = false,
  String? semanticLabel,
  Duration? hideDelay,
}) {
  Widget row(int index) => Semantics(
    label: 'Row $index',
    child: SizedBox(
      width: orientation == .horizontal ? rowExtent : null,
      height: orientation == .horizontal ? null : rowExtent,
      child: const ColoredBox(color: _black),
    ),
  );
  final Widget scrollable = switch (orientation) {
    .vertical || .horizontal => ListView.separated(
      controller: controller,
      scrollDirection: orientation == .vertical
          ? Axis.vertical
          : Axis.horizontal,
      itemCount: rows,
      separatorBuilder: (_, _) => SizedBox.square(dimension: gap),
      itemBuilder: (_, index) => row(index),
    ),
    .both => SingleChildScrollView(
      controller: controller,
      child: SingleChildScrollView(
        controller: horizontal,
        scrollDirection: Axis.horizontal,
        child: const SizedBox(
          width: 480,
          height: 392,
          child: ColoredBox(color: _black),
        ),
      ),
    ),
  };

  return MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: RepaintBoundary(
      key: _boundary,
      child: ColoredBox(
        color: _white,
        child: SizedBox(
          width: width,
          height: height,
          child: hideDelay == null
              ? FortalScrollArea(
                  controller: controller,
                  horizontalController: horizontal,
                  orientation: orientation,
                  scrollbars: scrollbars,
                  fade: fade,
                  semanticLabel: semanticLabel,
                  child: scrollable,
                )
              : FortalScrollArea(
                  controller: controller,
                  orientation: orientation,
                  hideDelay: hideDelay,
                  child: scrollable,
                ),
        ),
      ),
    ),
  );
}

List<ScrollbarPainter> _painters(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(FortalScrollArea),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((paint) => paint.foregroundPainter)
    .whereType<ScrollbarPainter>()
    .toList();

ScrollbarPainter _painter(WidgetTester tester) => _painters(tester).first;

double _opacity(WidgetTester tester) =>
    _painter(tester).fadeoutOpacityAnimation.value;

Finder get _bar => find.byType(NakedScrollbar).first;

/// The grey level (0 black, 255 white) of the pixels at [x] and each of [ys]
/// inside the area.
Future<List<int>> _greys(WidgetTester tester, double x, List<double> ys) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final bytes = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();

    return (data!, width);
  }))!;

  return [
    for (final y in ys)
      bytes.$1.getUint8((y.toInt() * bytes.$2 + x.toInt()) * 4),
  ];
}

/// The grey a linear fade over [length] px leaves on black content at a
/// pixel whose centre is [distance] px from the faded edge.
int _faded(double distance, double length) =>
    (255 * (1 - distance / length)).round();

void main() {
  late ScrollController controller;
  late ScrollController horizontal;

  setUp(() {
    controller = ScrollController();
    horizontal = ScrollController();
  });

  tearDown(() {
    controller.dispose();
    horizontal.dispose();
  });

  group('FortalScrollArea bar look', () {
    testWidgets('a 5px pill of the foreground at 30%, 4px in, 3px short of '
        'each end, sized to the visible share', (tester) async {
      await tester.pumpRemixApp(
        _area(controller: controller, scrollbars: .always),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      final colors = resolveFortalTokens(const FortalThemeData.light());
      final rest = colors.gray.scale.step(12).withValues(alpha: 0.3);
      final painter = _painter(tester);

      expect(painter.thickness, 5);
      expect(painter.crossAxisMargin, 4);
      expect(painter.mainAxisMargin, 3);
      expect(painter.minLength, 28);
      expect(painter.color, rest);
      expect(
        _bar,
        paints..rrect(
          rrect: RRect.fromLTRBR(231, 3, 236, 98, const Radius.circular(3.5)),
          color: rest,
        ),
      );

      controller.jumpTo(196);
      await tester.pump();
      expect(
        _bar,
        paints..rrect(
          rrect: RRect.fromLTRBR(231, 98, 236, 193, const Radius.circular(3.5)),
          color: rest,
        ),
      );
    });

    testWidgets('the thumb is never shorter than 28px', (tester) async {
      await tester.pumpRemixApp(
        _area(controller: controller, scrollbars: .always, rows: 100),
      );
      await tester.pumpAndSettle();
      expect(
        _bar,
        paints..rrect(
          rrect: RRect.fromLTRBR(231, 3, 236, 31, const Radius.circular(3.5)),
        ),
      );
    });

    testWidgets('over the track the thumb thickens to 7px at 46%', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _area(controller: controller, scrollbars: .always),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      final colors = resolveFortalTokens(const FortalThemeData.light());
      final origin = tester.getTopLeft(find.byType(FortalScrollArea));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: origin + const Offset(120, 150));
      await tester.pump();
      expect(_painter(tester).thickness, 5);

      await mouse.moveTo(origin + const Offset(233, 150));
      await tester.pump();
      final active = colors.gray.scale.step(12).withValues(alpha: 0.46);
      expect(_painter(tester).thickness, 7);
      expect(_painter(tester).color, active);
      expect(
        _bar,
        paints..rrect(
          rrect: RRect.fromLTRBR(229, 3, 236, 98, const Radius.circular(3.5)),
          color: active,
        ),
      );
      await mouse.removePointer();
    });

    testWidgets('dragging the thumb scrolls and holds the thick look', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _area(controller: controller, scrollbars: .always),
      );
      await tester.pumpAndSettle();
      final origin = tester.getTopLeft(find.byType(FortalScrollArea));
      final drag = await tester.startGesture(
        origin + const Offset(233, 40),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await drag.moveBy(const Offset(0, 40));
      await tester.pump();

      // The 95px thumb travels 95px for 196px of scroll.
      expect(controller.offset, closeTo(40 * 196 / 95, 0.01));
      expect(_painter(tester).thickness, 7);
      await drag.up();
      await tester.pump();
      expect(_painter(tester).thickness, 5);
    });

    testWidgets('a touch takes the thumb 24px around its centre; a mouse '
        'takes the 13px strip', (tester) async {
      await tester.pumpRemixApp(
        _area(controller: controller, scrollbars: .always),
      );
      await tester.pumpAndSettle();
      final painter = _painter(tester);
      // The thumb's centre is at (233.5, 50.5).
      for (final dx in [-12.0, 6.0]) {
        expect(
          painter.hitTestOnlyThumbInteractive(
            Offset(233.5 + dx, 50.5),
            PointerDeviceKind.touch,
          ),
          isTrue,
          reason: 'touch $dx',
        );
      }
      expect(
        painter.hitTestInteractive(
          const Offset(227.5, 150),
          PointerDeviceKind.mouse,
        ),
        isTrue,
      );
      expect(
        painter.hitTestInteractive(
          const Offset(226.5, 150),
          PointerDeviceKind.mouse,
        ),
        isFalse,
      );
    });

    testWidgets('bars sit on the right edge in right-to-left text', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _area(controller: controller, scrollbars: .always),
        textDirection: TextDirection.rtl,
      );
      await tester.pumpAndSettle();
      expect(_painter(tester).scrollbarOrientation, ScrollbarOrientation.right);
      expect(
        _bar,
        paints..rrect(
          rrect: RRect.fromLTRBR(231, 3, 236, 98, const Radius.circular(3.5)),
        ),
      );
    });

    testWidgets('with both axes each bar stops 13px short of the corner', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _area(
          controller: controller,
          horizontal: horizontal,
          orientation: .both,
          scrollbars: .always,
        ),
      );
      await tester.pumpAndSettle();
      final painters = _painters(tester);
      expect(painters, hasLength(2));
      expect(painters[0].padding, const EdgeInsets.only(bottom: 10));
      expect(painters[0].scrollbarOrientation, ScrollbarOrientation.right);
      expect(painters[1].padding, const EdgeInsets.only(right: 10));
      expect(painters[1].scrollbarOrientation, ScrollbarOrientation.bottom);

      // Each track runs from 3px to 13px short of its end; the SDK sizes
      // the thumb by the share visible outside the corner gap.
      expect(
        find.byType(NakedScrollbar).first,
        paints
          ..rrect(
            rrect: RRect.fromLTRBR(
              3,
              187,
              3 + 224 * (230 / 470),
              192,
              const Radius.circular(3.5),
            ),
          )
          ..rrect(
            rrect: RRect.fromLTRBR(
              231,
              3,
              236,
              3 + 180 * (186 / 382),
              const Radius.circular(3.5),
            ),
          ),
      );
    });

    testWidgets(
      'the platform draws no scrollbar of its own on desktop',
      (tester) async {
        await tester.pumpRemixApp(_area(controller: controller));
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (widget) => widget.runtimeType == RawScrollbar,
          ),
          findsNothing,
        );
        expect(find.byType(NakedScrollbar), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );

    testWidgets('content that fits draws no bar, even when always', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _area(controller: controller, scrollbars: .always, rows: 2),
      );
      await tester.pumpAndSettle();
      expect(_bar, isNot(paints..rrect()));
    });
  });

  group('FortalScrollArea showing and hiding', () {
    testWidgets('auto bars are hidden at rest', (tester) async {
      await tester.pumpRemixApp(_area(controller: controller));
      await tester.pumpAndSettle();
      expect(_opacity(tester), 0);
      expect(_bar, isNot(paints..rrect()));
    });

    testWidgets('scrolling shows the bars; they stay 900ms after scrolling '
        'stops and fade over 360ms', (tester) async {
      await tester.pumpRemixApp(_area(controller: controller));
      await tester.pumpAndSettle();
      controller.jumpTo(60);
      await tester.pump();
      await tester.pump(FortalMotion.considered);
      expect(_opacity(tester), 1);

      // Two frames, so a fade that began inside the first has moved.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 20));
      expect(_opacity(tester), 1);
      // Past 900ms the fade starts on the next frame.
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pump(const Duration(milliseconds: 180));
      expect(_opacity(tester), inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_opacity(tester), 0);
    });

    testWidgets('hideDelay sets how long the bars stay', (tester) async {
      await tester.pumpRemixApp(
        _area(
          controller: controller,
          hideDelay: const Duration(milliseconds: 200),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -60));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(FortalMotion.considered);

      expect(_opacity(tester), 0);
    });

    testWidgets('the pointer over the area shows the bars and leaving hides '
        'them', (tester) async {
      await tester.pumpRemixApp(_area(controller: controller));
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(FortalScrollArea)),
      );
      await tester.pump();
      await tester.pump(FortalMotion.considered);
      expect(_opacity(tester), 1);
      // Over the content, not the track, the thumb keeps its rest look.
      expect(_painter(tester).thickness, 5);

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(FortalMotion.considered);
      expect(_opacity(tester), 0);
      await mouse.removePointer();
    });

    testWidgets('under reduced motion the bars appear at once', (tester) async {
      await tester.pumpRemixApp(
        _area(controller: controller, reduceMotion: true),
      );
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(FortalScrollArea)),
      );
      await tester.pump();
      await tester.pump();
      expect(_opacity(tester), 1);
      await mouse.removePointer();
    });

    testWidgets('removing the area while the hide timer runs leaves nothing '
        'pending', (tester) async {
      await tester.pumpRemixApp(_area(controller: controller));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -60));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpRemixApp(const SizedBox());

      expect(tester.hasRunningAnimations, isFalse);
      // The binding fails the test if the hide timer outlives the area.
    });

    for (final orientation in [
      FortalScrollAreaOrientation.vertical,
      FortalScrollAreaOrientation.horizontal,
    ]) {
      testWidgets('the ${orientation.name} scrollable keeps its state from '
          'the first frame through scrolling', (tester) async {
        await tester.pumpRemixApp(
          _area(controller: controller, orientation: orientation),
        );
        final first = tester.state(find.byType(Scrollable));
        await tester.pumpAndSettle();
        controller.jumpTo(60);
        await tester.pumpAndSettle();

        expect(tester.state(find.byType(Scrollable)), same(first));
        expect(controller.offset, 60);
      });
    }
  });

  group('FortalScrollArea edge fades', () {
    testWidgets('each edge fades over the hidden distance, up to 28px', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _area(controller: controller, width: 100, height: 100, rows: 12),
      );
      await tester.pumpAndSettle();

      var greys = await _greys(tester, 20, [1, 50, 99]);
      expect(greys[0], 0, reason: 'nothing above the top');
      expect(greys[1], 0);
      expect(greys[2], closeTo(_faded(0.5, 28), 12));

      controller.jumpTo(10);
      await tester.pumpAndSettle();
      greys = await _greys(tester, 20, [5, 50, 70, 86]);
      // 10px hidden above, so the top fades over 10px.
      expect(greys[0], closeTo(_faded(5.5, 10), 12));
      expect(greys[1], 0);
      expect(greys[2], 0);
      expect(greys[3], closeTo(_faded(13.5, 28), 12));
    });

    testWidgets('a fade of 0 draws none', (tester) async {
      await tester.pumpRemixApp(
        _area(controller: controller, width: 100, height: 100, fade: 0),
      );
      await tester.pumpAndSettle();
      expect(
        tester.layerListOf(find.byKey(_boundary)).whereType<ShaderMaskLayer>(),
        isEmpty,
      );
      expect(await _greys(tester, 20, [99]), [0]);
    });

    testWidgets(
      'changing fades, contrast or label keeps the scrollable in place',
      (tester) async {
        final scroll = ScrollController(keepScrollOffset: false);
        addTearDown(scroll.dispose);
        Future<void> pump({
          double fade = 28,
          bool contrast = false,
          String? label,
        }) async {
          await tester.pumpRemixApp(
            _area(controller: scroll, fade: fade, semanticLabel: label),
            highContrast: contrast,
          );
          await tester.pumpAndSettle();
          final layers = tester.layerListOf(find.byKey(_boundary));
          expect(
            layers.whereType<ShaderMaskLayer>(),
            hasLength(contrast || fade == 0 ? 0 : 1),
          );
        }

        await pump();
        scroll.jumpTo(60);
        await tester.pumpAndSettle();
        final initial = tester.state(find.byType(Scrollable));
        void checkPosition() {
          expect(tester.state(find.byType(Scrollable)), same(initial));
          expect(scroll.offset, 60);
        }

        await pump(fade: 0);
        checkPosition();
        await pump();
        checkPosition();
        await pump(contrast: true);
        checkPosition();
        await pump(label: 'Activity');
        checkPosition();
        expect(find.bySemanticsLabel('Activity'), findsOneWidget);
        await pump();
        checkPosition();
        expect(find.bySemanticsLabel('Activity'), findsNothing);
      },
    );

    testWidgets('horizontal fades follow the reading direction', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _area(
          controller: controller,
          orientation: .horizontal,
          width: 100,
          height: 60,
          rows: 12,
        ),
        textDirection: TextDirection.rtl,
      );
      await tester.pumpAndSettle();
      controller.jumpTo(10);
      await tester.pumpAndSettle();

      // Right to left, the start edge is the right one.
      final row = <int>[];
      for (final x in [5.0, 94.0]) {
        row.addAll(await _greys(tester, x, [30]));
      }
      expect(row[0], closeTo(_faded(5.5, 28), 12));
      expect(row[1], closeTo(_faded(5.5, 10), 12));
    });
  });

  group('FortalScrollArea semantics', () {
    for (final reduceMotion in [false, true]) {
      testWidgets('the content and the region name are there on the first '
          'frame${reduceMotion ? ' under reduced motion' : ''}', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpRemixApp(
          _area(
            controller: controller,
            semanticLabel: 'Activity',
            reduceMotion: reduceMotion,
          ),
        );

        expect(find.bySemanticsLabel('Activity'), findsOneWidget);
        expect(find.bySemanticsLabel('Row 0'), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Activity')).label,
          'Activity',
        );
        semantics.dispose();
      });
    }
  });

  group('FortalScrollArea high contrast', () {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the thumb to 3:1 in '
          '${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final page = colors.colorBackground;
        Future<Color> thumb({required bool highContrast}) async {
          await tester.pumpRemixApp(
            _area(controller: controller, scrollbars: .always),
            accent: .orla,
            mode: mode,
            highContrast: highContrast,
          );
          await tester.pumpAndSettle();

          return Color.alphaBlend(_painter(tester).color, page);
        }

        expect(
          contrastRatio(await thumb(highContrast: false), page),
          lessThan(3),
        );
        expect(
          contrastRatio(await thumb(highContrast: true), page),
          greaterThanOrEqualTo(3),
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(
          tester.getTopLeft(find.byType(FortalScrollArea)) +
              const Offset(233, 50),
        );
        await tester.pump();
        expect(
          contrastRatio(Color.alphaBlend(_painter(tester).color, page), page),
          greaterThanOrEqualTo(3),
        );
        expect(_painter(tester).color, isNot(colors.gray.scale.step(10)));
        await mouse.removePointer();
      });
    }
  });
}
