import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/test_helpers.dart';

FortalDatePicker _picker({String placeholder = 'Select a date'}) =>
    FortalDatePicker(
      value: null,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028, 12, 31),
      semanticLabel: 'Appointment date',
      placeholder: placeholder,
      onChanged: (_) {},
    );

void main() {
  testWidgets('under loose constraints a short value keeps the 200px floor '
      'instead of taking the width it is offered', (tester) async {
    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpRemixApp(_picker(placeholder: 'Pick'));
    expect(tester.getSize(find.byType(RemixButton)).width, 200);
  });

  testWidgets('a long value widens the trigger past its floor, to its text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpRemixApp(
      _picker(placeholder: 'Choose the first day of the appointment window'),
    );
    final width = tester.getSize(find.byType(RemixButton)).width;
    expect(width, greaterThan(200));
    expect(width, lessThan(1000));
  });

  testWidgets('a tight width still stretches the trigger', (tester) async {
    await tester.pumpRemixApp(SizedBox(width: 480, child: _picker()));
    expect(tester.getSize(find.byType(RemixButton)).width, 480);
  });

  testWidgets('the chevron sits at the trigger end', (tester) async {
    await tester.pumpRemixApp(_picker());
    final trigger = tester.getRect(find.byType(RemixButton));
    final chevron = tester.getRect(find.byIcon(RemixIcons.chevronDown));
    expect(trigger.right - chevron.right, lessThanOrEqualTo(16));
  });
}
