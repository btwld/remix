import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import 'calendar_polish_test.dart' show fixture, host;

/// Opens the [family] picker (`picker` or `range-picker`) centred in a
/// 1000 x [height] view at [scale] text, and returns its calendar. [picker]
/// replaces the family's fixture.
Future<Finder> _open(
  WidgetTester t,
  String family, {
  required double scale,
  double height = 1200,
  Widget? picker,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(1000, height);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(Center(child: picker ?? fixture(family)), scale: scale),
  );
  await t.tap(find.byType(RemixButton));
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);

  return family == 'picker'
      ? find.byType(RemixCalendar)
      : find.byType(RemixRangeCalendar);
}

Rect _panel(WidgetTester t, Finder calendar) => t.getRect(
  find
      .ancestor(
        of: calendar,
        matching: find.byType(StyleSpecProvider<PopoverSpec>),
      )
      .first,
);

ScrollableState _scroller(WidgetTester t, Finder calendar, Axis axis) => t
    .stateList<ScrollableState>(
      find.descendant(of: calendar, matching: find.byType(Scrollable)),
    )
    .singleWhere((s) => axisDirectionToAxis(s.widget.axisDirection) == axis);

/// The always-visible scrollbars under [calendar], each with the scroll
/// view that built it: the nearest scrollable above the bar.
Map<Element, ScrollableState> _alwaysVisibleBars(
  WidgetTester t,
  Finder calendar,
) => {
  for (final bar
      in find
          .descendant(
            of: calendar,
            matching: find.byWidgetPredicate(
              (w) => w is RawScrollbar && w.thumbVisibility == true,
            ),
          )
          .evaluate())
    bar: t
        .stateList<ScrollableState>(
          find.ancestor(
            of: find.byElementPredicate((e) => e == bar),
            matching: find.byType(Scrollable),
          ),
        )
        .first,
};

/// A host app's scroll behavior that lets a mouse drag scroll, as the
/// dashboard's does.
class _MouseDragBehavior extends ScrollBehavior {
  const _MouseDragBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };
}

void main() {
  // Measured on the unfixed recipes: the large-text fixes must not move them.
  for (final (family, size) in [
    ('picker', const Size(320, 402.857)),
    ('range-picker', const Size(274, 360)),
  ]) {
    testWidgets('at 1x the $family popup keeps its $size panel and shows no '
        'scrollbar', (t) async {
      final calendar = await _open(t, family, scale: 1);
      final panel = _panel(t, calendar);
      expect(panel.width, moreOrLessEquals(size.width, epsilon: 0.01));
      expect(panel.height, moreOrLessEquals(size.height, epsilon: 0.01));
      for (final scroller in _alwaysVisibleBars(t, calendar).values) {
        expect(scroller.position.maxScrollExtent, 0);
      }
    });
  }

  for (final family in ['picker', 'range-picker']) {
    testWidgets('at 2x in a 1200px view the $family popup that cannot fit '
        'shows a scrollbar thumb', (t) async {
      final calendar = await _open(t, family, scale: 2);
      final scroller = _scroller(t, calendar, Axis.vertical);
      expect(scroller.position.maxScrollExtent, greaterThan(0));

      final bars = _alwaysVisibleBars(t, calendar).entries
          .where((entry) => entry.value == scroller)
          .map((entry) => entry.key);
      expect(bars, hasLength(1));
      final painter = find.descendant(
        of: find.byElementPredicate((e) => e == bars.single),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.foregroundPainter is ScrollbarPainter,
        ),
      );
      final thumb = FortalTokens.gray9.resolve(t.element(calendar));
      expect(
        t.renderObject(painter.first),
        paints..something(
          (method, arguments) =>
              method == #drawRect &&
              (arguments[1] as Paint).color.toARGB32() == thumb.toARGB32(),
        ),
      );
    });
  }

  testWidgets('at 2x the range picker popup holds the whole calendar width', (
    t,
  ) async {
    final calendar = await _open(t, 'range-picker', scale: 2, height: 1500);
    final calendarWidth = 2 * 252.0;
    expect(_panel(t, calendar).width, greaterThanOrEqualTo(calendarWidth));

    final across = _scroller(t, calendar, Axis.horizontal);
    expect(across.position.maxScrollExtent, 0);
    final viewport = t.getRect(find.byWidget(across.widget));
    final days = find.descendant(
      of: calendar,
      matching: find.byType(StyleSpecProvider<CalendarDaySpec>),
    );
    expect(days, findsWidgets);
    for (final day in days.evaluate()) {
      final rect = t.getRect(find.byElementPredicate((e) => e == day));
      expect(
        rect.left >= viewport.left - 0.01 &&
            rect.right <= viewport.right + 0.01,
        isTrue,
        reason: 'day $rect is clipped by $viewport',
      );
    }
  });

  // The popup's own 192px minimum and a caller's minimum both outrank a cap
  // that shrinks with the text.
  for (final (name, scale, style, width) in [
    ('at 0.5x', 0.5, null, 192.0),
    ('with a 320px caller minimum at 0.85x', 0.85, 320.0, 320.0),
  ]) {
    testWidgets('$name the range picker popup opens at its ${width}px '
        'minimum', (t) async {
      final calendar = await _open(
        t,
        'range-picker',
        scale: scale,
        picker: FortalDateRangePicker(
          value: null,
          firstDate: DateTime(2025),
          lastDate: DateTime(2028, 12, 31),
          currentDate: DateTime(2026, 11, 6),
          onChanged: (_) {},
          popoverStyle: style == null
              ? const PopoverStyler.create()
              : PopoverStyler().minWidth(style),
        ),
      );
      expect(_panel(t, calendar).width, moreOrLessEquals(width, epsilon: 0.01));
    });
  }

  for (final family in ['picker', 'range-picker']) {
    testWidgets('a mouse drag scrolls the cut-short $family popup when the '
        'host app lets a mouse drag scroll', (t) async {
      final calendar = await _open(
        t,
        family,
        scale: 1,
        height: 500,
        picker: ScrollConfiguration(
          behavior: const _MouseDragBehavior(),
          child: fixture(family),
        ),
      );
      final scroller = _scroller(t, calendar, Axis.vertical);
      expect(scroller.position.maxScrollExtent, greaterThan(0));

      final before = scroller.position.pixels;
      await t.drag(
        calendar,
        const Offset(0, -100),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(scroller.position.pixels, greaterThan(before));
    });
  }
}
