import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';

void main() {
  Future<(Rect, Rect)> open(
    WidgetTester tester, {
    OverlayPositionConfig? positioning,
  }) async {
    const trigger = ColoredBox(
      key: ValueKey('trigger'),
      color: Color(0xFF334455),
      child: SizedBox(width: 80, height: 32),
    );
    const panel = SizedBox(key: ValueKey('panel'), width: 200, height: 60);
    await tester.pumpRemixApp(
      positioning == null
          ? const FortalPopover(popoverChild: panel, child: trigger)
          : FortalPopover(
              positioning: positioning,
              popoverChild: panel,
              child: trigger,
            ),
    );
    await tester.tap(find.byKey(const ValueKey('trigger')));
    await tester.pumpAndSettle();
    return (
      tester.getRect(find.byKey(const ValueKey('trigger'))),
      tester.getRect(
        find
            .ancestor(
              of: find.byKey(const ValueKey('panel')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      ),
    );
  }

  testWidgets('the panel opens 6px below its trigger, start-aligned', (
    tester,
  ) async {
    final (trigger, panel) = await open(tester);
    expect(panel.top - trigger.bottom, 6);
    expect(panel.left, trigger.left);
    expect(fortalPopoverPositioning.sideOffset, 6);
    expect(fortalPopoverPositioning.collisionPadding, const EdgeInsets.all(10));
  });

  testWidgets('an explicit positioning replaces the default gap', (
    tester,
  ) async {
    final (trigger, panel) = await open(
      tester,
      positioning: const OverlayPositionConfig(sideOffset: 20),
    );
    expect(panel.top - trigger.bottom, 20);
  });
}
