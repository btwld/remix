import 'package:demo/components/color_picker.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  testWidgets('a disabled popover story offers no Save color', (tester) async {
    final state = WidgetbookState(
      root: WidgetbookRoot(children: const []),
      queryParams: {
        'knobs': FieldCodec.encodeQueryGroup({
          'Open from a trigger': 'true',
          'enabled': 'false',
        }),
      },
    );
    addTearDown(state.dispose);
    await tester.pumpWidget(
      WidgetbookScope(
        state: state,
        child: const MaterialApp(
          home: FortalTheme(child: Builder(builder: buildColorPickerUseCase)),
        ),
      ),
    );

    await tester.tap(find.byType(FortalColorPickerPopover));
    await tester.pumpAndSettle();
    expect(find.byType(FortalColorPicker), findsOne);
    expect(find.bySemanticsLabel('Save color'), findsNothing);
  });
}
