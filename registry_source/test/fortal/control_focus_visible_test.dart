import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

const _frame = Key('frame');

/// The controls whose keyboard focus must paint a ring, each the first stop
/// in tab order, with a finder for the focused control.
final _subjects = <String, (Widget, Finder)>{
  'date picker trigger': (
    FortalDatePicker(
      value: null,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028, 12, 31),
      semanticLabel: 'Appointment date',
      onChanged: (_) {},
    ),
    find.byType(RemixButton),
  ),
  'date range picker trigger': (
    FortalDateRangePicker(
      value: null,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028, 12, 31),
      semanticLabel: 'Reporting period',
      onChanged: (_) {},
    ),
    find.byType(RemixButton),
  ),
  'toast close button': (
    FortalToast(
      title: 'Conversation archived',
      icon: RemixIcons.check,
      onDismiss: () {},
      dismissLabel: 'Dismiss notification',
    ),
    find.byType(RemixIconButton),
  ),
};

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  double scale, {
  NavigationMode navigationMode = .traditional,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(900, 500);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    FortalTheme(
      child: WidgetsApp(
        color: const Color(0xFFFFFFFF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, navigator) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            navigationMode: navigationMode,
          ),
          child: navigator!,
        ),
        home: Center(
          child: RepaintBoundary(
            key: _frame,
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: 420 * scale,
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<Uint32List> _capture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      return (await image.toByteData())!.buffer.asUint32List();
    } finally {
      image.dispose();
    }
  }))!;
}

void main() {
  for (final scale in [1.0, 2.0]) {
    for (final MapEntry(key: name, value: (subject, control))
        in _subjects.entries) {
      testWidgets('keyboard focus rings the $name at ${scale}x text', (
        tester,
      ) async {
        await _pump(tester, subject, scale);
        final resting = await _capture(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final rect = tester.getRect(control);
        expect(
          rect.contains(FocusManager.instance.primaryFocus!.rect.center),
          isTrue,
          reason: 'Tab focuses the $name',
        );
        final focused = await _capture(tester);

        final origin = tester.getTopLeft(find.byKey(_frame));
        final width = tester.getSize(find.byKey(_frame)).width.round();
        var changed = 0;
        var bounds = Rect.zero;
        for (var i = 0; i < resting.length; i++) {
          if (resting[i] == focused[i]) continue;
          final pixel = Rect.fromLTWH(
            (i % width).toDouble(),
            (i ~/ width).toDouble(),
            1,
            1,
          ).shift(origin);
          bounds = changed++ == 0 ? pixel : bounds.expandToInclude(pixel);
        }

        expect(
          changed,
          greaterThanOrEqualTo(2 * (rect.width + rect.height)),
          reason: 'focus repaints at least one ring of pixels',
        );
        expect(
          bounds.contains(rect.topLeft) &&
              bounds.contains(rect.bottomRight - const Offset(1, 1)),
          isTrue,
          reason: 'the repaint $bounds surrounds the control $rect',
        );
      });
    }
  }

  // Directional navigation keeps a disabled control focusable.
  for (final (name, picker) in [
    (
      'date picker trigger',
      FortalDatePicker(
        value: null,
        firstDate: DateTime(2025),
        lastDate: DateTime(2028, 12, 31),
        semanticLabel: 'Appointment date',
        enabled: false,
        onChanged: (_) {},
      ),
    ),
    (
      'date range picker trigger',
      FortalDateRangePicker(
        value: null,
        firstDate: DateTime(2025),
        lastDate: DateTime(2028, 12, 31),
        semanticLabel: 'Reporting period',
        enabled: false,
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets('keyboard focus under directional navigation paints nothing '
        'on the disabled $name', (tester) async {
      await _pump(tester, picker, 1, navigationMode: .directional);
      final resting = await _capture(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester
            .getRect(find.byType(RemixButton))
            .contains(FocusManager.instance.primaryFocus!.rect.center),
        isTrue,
        reason: 'Tab focuses the disabled $name',
      );
      final focused = await _capture(tester);

      var changed = 0;
      for (var i = 0; i < resting.length; i++) {
        if (resting[i] != focused[i]) changed++;
      }
      expect(changed, 0, reason: 'a disabled control does not ring');
    });
  }
}
