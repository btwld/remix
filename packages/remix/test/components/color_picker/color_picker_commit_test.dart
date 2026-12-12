import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';

void main() {
  for (final submitFirst in [false, true]) {
    testWidgets('commitInput lets a part read the owner’s replacement '
        '(submitted first in the same frame: $submitFirst)', (tester) async {
      const label = ValueKey('current color');
      final log = <String>[];
      var color = const HSVColor.fromAHSV(1, 210, 0.5, 0.8);
      String hex(HSVColor hsv) => RemixColorPicker.formatHex(hsv.toColor());

      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          builder: (context, _) => Overlay.wrap(
            child: Center(
              child: SizedBox(
                width: 280,
                child: StatefulBuilder(
                  builder: (context, update) => RemixColorPicker(
                    value: color,
                    onChanged: (next) {
                      log.add('changed ${hex(next)}');
                      update(() => color = next.withHue(120));
                    },
                    details: (context, value) => Text(hex(value), key: label),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '#FF0000');
      await tester.pump();
      if (submitFirst) {
        await tester.testTextInput.receiveAction(TextInputAction.done);
      }
      final part = find.byKey(label);
      void save() => RemixColorPicker.commitInput(
        tester.element(part),
        onCommitted: () => log.add('saved ${tester.widget<Text>(part).data}'),
      );
      save();
      expect(log, ['changed #FF0000']);
      await tester.pumpAndSettle();
      expect(log, ['changed #FF0000', 'saved #00FF00']);

      // With no request pending the action runs immediately.
      save();
      expect(log, ['changed #FF0000', 'saved #00FF00', 'saved #00FF00']);
    });
  }
}
