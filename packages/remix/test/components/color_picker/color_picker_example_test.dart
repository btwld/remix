import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart' show NakedAreaSlider;
import 'package:remix/remix.dart';

// Flutter's web test server serves only files under test/. Run the public
// navigator example on the VM and the custom router example in the browser.
import 'color_picker_router_example.dart'
    if (dart.library.io) '../../../example/api/color_picker.0.dart'
    as example;

void main() {
  const host = kIsWeb ? 'custom router' : 'API';
  testWidgets('the $host example supports field and slider focus', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(example.buildExample());
    await tester.pumpAndSettle();
    final area = find.byType(NakedAreaSlider);
    final input = find.byType(EditableText);
    expect(tester.widget<EditableText>(input).controller.text, '#2E69FF');

    expect(Overlay.maybeOf(tester.element(input)), isNotNull);
    await tester.tap(input);
    await tester.pump();
    expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);

    await tester.tap(area);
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
