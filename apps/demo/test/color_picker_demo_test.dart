import 'package:demo/components/color_picker.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  testWidgets('inline Save uses the installed picker’s updated builder value', (
    tester,
  ) async {
    final events = <String>[];
    String hex(HSVColor value) => RemixColorPicker.formatHex(value.toColor());

    await tester.pumpWidget(
      MaterialApp(
        home: FortalTheme(
          child: Center(
            child: FortalColorPicker(
              initialValue: const HSVColor.fromAHSV(1, 210, .5, .8),
              onChanged: (value) => events.add('changed ${hex(value)}'),
              swatchesLeading: (context, value) => FortalColorPickerAddSwatch(
                onPressed: () => events.add('saved ${hex(value)}'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), '#FF0000');
    await tester.pump();
    expect(events, isEmpty);

    tester.semantics.tap(find.semantics.byLabel('Save color'));
    await tester.pumpAndSettle();
    expect(events, ['changed #FF0000', 'saved #FF0000']);
  });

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
