import 'package:demo/components/avatar.dart';
import 'package:demo/components/button.dart';
import 'package:demo/components/data_table.dart';
import 'package:demo/components/menu.dart';
import 'package:demo/components/segmented_control.dart';
import 'package:demo/components/toggle.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';
import 'package:widgetbook/widgetbook.dart';

Future<void> _pumpStory(WidgetTester tester, WidgetBuilder story) async {
  final state = WidgetbookState(
    root: WidgetbookRoot(children: const []),
    queryParams: {},
  );
  addTearDown(state.dispose);
  await tester.pumpWidget(
    WidgetbookScope(
      state: state,
      child: MaterialApp(
        home: FortalTheme(child: Builder(builder: story)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the segmented control story selects the clicked segment', (
    tester,
  ) async {
    await _pumpStory(tester, buildSegmentedControlUseCase);
    RemixSegmentedControl<String> control() =>
        tester.widget(find.byType(RemixSegmentedControl<String>));
    expect(control().onChanged, isNotNull);
    expect(control().selectedValue, 'week');
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(control().selectedValue, 'month');
  });

  testWidgets('the data table story sorts on a header click', (tester) async {
    await _pumpStory(tester, buildDataTableUseCase);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Ada Lovelace'), lessThan(top('Grace Hopper')));
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    expect(top('Ada Lovelace'), greaterThan(top('Grace Hopper')));
  });

  testWidgets('the menu story trigger shows one chevron', (tester) async {
    await _pumpStory(tester, buildMenuUseCase);
    expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);
  });

  testWidgets('the Bold toggle shows the bold icon', (tester) async {
    await _pumpStory(tester, buildToggleUseCase);
    expect(find.byIcon(RemixIcons.bold), findsOneWidget);
  });

  testWidgets('the avatar story loads no remote photo by default', (
    tester,
  ) async {
    await _pumpStory(tester, buildAvatarUseCase);
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .where((image) => image.image is NetworkImage),
      isEmpty,
    );
  });

  testWidgets('the button story starts without a long-press handler, so its '
      'press shows on pointer down', (tester) async {
    await _pumpStory(tester, buildButtonUseCase);
    expect(
      tester.widget<RemixButton>(find.byType(RemixButton)).onLongPress,
      isNull,
    );
  });
}
