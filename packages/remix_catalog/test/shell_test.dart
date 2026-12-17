import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix_catalog/remix_catalog.dart';

final _stories = [
  CatalogStory(
    id: 'colors',
    name: 'Colors',
    group: 'Foundations',
    build: (_, _) => const Text('colors page'),
  ),
  CatalogStory(
    id: 'button',
    name: 'Button',
    build: (_, knobs) => Text('button ${knobs.toggle('loading')}'),
  ),
  CatalogStory(
    id: 'checkbox',
    name: 'Checkbox',
    build: (_, _) => const Text('checkbox'),
  ),
];

Future<void> _pump(WidgetTester tester, {String? at}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CatalogApp(stories: _stories, initialLocation: at));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the tree lists stories under their groups', (tester) async {
    await _pump(tester);

    expect(find.text('Foundations'), findsOneWidget);
    expect(find.text('Components'), findsOneWidget);
    final foundations = tester.getTopLeft(find.text('Foundations')).dy;
    final components = tester.getTopLeft(find.text('Components')).dy;
    expect(tester.getTopLeft(find.text('Colors')).dy, greaterThan(foundations));
    expect(tester.getTopLeft(find.text('Button')).dy, greaterThan(components));
  });

  testWidgets('search filters the tree and survives navigation', (
    tester,
  ) async {
    await _pump(tester);

    await tester.enterText(find.byType(EditableText).first, 'butt');
    await tester.pumpAndSettle();

    expect(find.text('Button'), findsOneWidget);
    expect(find.text('Checkbox'), findsNothing);
    expect(find.text('Foundations'), findsNothing);

    await tester.tap(find.text('Button'));
    await tester.pumpAndSettle();

    expect(find.text('Checkbox'), findsNothing, reason: 'search text kept');
  });

  testWidgets('search with no match says so', (tester) async {
    await _pump(tester);

    await tester.enterText(find.byType(EditableText).first, 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('No match for "zzz".'), findsOneWidget);
  });

  testWidgets('Cmd+K focuses search', (tester) async {
    await _pump(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(find.byType(EditableText).first);
    expect(field.focusNode.hasFocus, isTrue);
  });

  testWidgets('a story without knobs says so', (tester) async {
    await _pump(tester, at: '/checkbox');

    expect(find.text('This story has no knobs.'), findsOneWidget);
    expect(find.text('PREVIEW'), findsOneWidget);
  });
}
