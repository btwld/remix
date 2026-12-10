@TestOn('vm')
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart' show NakedAreaSlider;
import 'package:remix/remix.dart';

import '../../../example/api/color_picker.0.dart' as example;

void main() {
  testWidgets('the example picks a color and focuses the area', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => Overlay.wrap(
          child: const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 200, child: example.ColorPickerExample()),
          ),
        ),
      ),
    );
    final area = find.byType(NakedAreaSlider);
    final input = find.byType(EditableText);
    expect(tester.widget<EditableText>(input).controller.text, '#2E69FF');

    await tester.tapAt(tester.getTopLeft(area) + const Offset(100, 80));
    await tester.pumpAndSettle();

    expect(
      tester.widget<EditableText>(input).controller.text,
      RemixColorPicker.formatHex(
        const HSVColor.fromAHSV(1, 223, 0.5, 0.5).toColor(),
      ),
    );
    expect(
      find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single
          .getSemanticsData()
          .flagsCollection
          .isFocused
          .toBoolOrNull(),
      isTrue,
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
