import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';

import '../helpers/test_helpers.dart';

void main() {
  testWidgets('the focus ring boxes the 40px touch target, not the track', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      Center(
        child: FortalSwitch(
          selected: false,
          onChanged: (_) {},
          semanticLabel: 'Notifications',
        ),
      ),
    );
    final ring = find.descendant(
      of: find.byType(FortalSwitch),
      matching: find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.foregroundPainter != null,
      ),
    );
    final idle = tester.getSize(find.byType(FortalSwitch));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(tester.getSize(ring), const Size(42, 40));
    expect(tester.getSize(find.byType(FortalSwitch)), idle);
  });
}
