import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:remix_catalog/remix_catalog.dart';
import 'package:remix_catalog/src/ui/features/shell/views/catalog_shell.dart';

enum Variant { primary, secondary, destructive }

final _button = CatalogStory(
  id: 'button',
  name: 'Button',
  build: (context, knobs) {
    final label = knobs.text('label');
    final variant = knobs.choice('variant', Variant.values);
    final loading = knobs.toggle('loading');

    return Text('$label ${variant.name} ${loading ? 'loading' : 'idle'}');
  },
);

final _chip = CatalogStory(
  id: 'chip',
  name: 'Chip',
  build: (context, knobs) => Text('chip ${knobs.toggle('selected')}'),
);

Future<void> _pump(WidgetTester tester, {String? at}) async {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CatalogApp(stories: [_button, _chip], initialLocation: at),
  );
  await tester.pumpAndSettle();
}

String _location(WidgetTester tester) => GoRouter.of(
  tester.element(find.byType(CatalogShell)),
).routerDelegate.currentConfiguration.uri.toString();

Finder _inKnob(String name, String text) => find.descendant(
  of: find.byKey(ValueKey('knob:$name')),
  matching: find.text(text),
);

void main() {
  testWidgets('a knob change goes into the URL', (tester) async {
    await _pump(tester);

    await tester.tap(_inKnob('variant', 'destructive'));
    await tester.pumpAndSettle();

    expect(_location(tester), '/button?variant=destructive');
    expect(find.text('Label destructive idle'), findsOneWidget);
  });

  testWidgets('a knob change keeps the preview settings in the URL', (
    tester,
  ) async {
    await _pump(tester, at: '/button?theme=light&dir=rtl');

    await tester.tap(_inKnob('variant', 'destructive'));
    await tester.pumpAndSettle();

    expect(
      _location(tester),
      '/button?variant=destructive&theme=light&dir=rtl',
    );
  });

  testWidgets('a preview change keeps the knobs in the URL', (tester) async {
    await _pump(tester, at: '/button?variant=destructive');

    await tester.tap(find.text('RTL'));
    await tester.pumpAndSettle();

    expect(_location(tester), '/button?variant=destructive&dir=rtl');
  });

  testWidgets('back to the initial value drops it from the URL', (
    tester,
  ) async {
    await _pump(tester, at: '/button?variant=destructive');

    await tester.tap(_inKnob('variant', 'primary'));
    await tester.pumpAndSettle();

    expect(_location(tester), '/button');
  });

  testWidgets('a link restores the knobs', (tester) async {
    await _pump(tester, at: '/button?variant=secondary&loading=true&label=Go');

    expect(find.text('Go secondary loading'), findsOneWidget);
  });

  testWidgets('a bad value in a link reads as the initial', (tester) async {
    await _pump(tester, at: '/button?variant=nope&loading=maybe');

    expect(find.text('Label primary idle'), findsOneWidget);
  });

  testWidgets('typing keeps focus while the URL follows', (tester) async {
    await _pump(tester);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('knob:label')),
        matching: find.byType(EditableText),
      ),
      'Save now',
    );
    await tester.pumpAndSettle();

    expect(_location(tester), '/button?label=Save+now');
    expect(find.text('Save now primary idle'), findsOneWidget);
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('knob:label')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
  });

  testWidgets('the tree reopens a story as it was left', (tester) async {
    await _pump(tester);

    await tester.tap(_inKnob('variant', 'secondary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chip'));
    await tester.pumpAndSettle();
    expect(_location(tester), '/chip');

    await tester.tap(find.text('Button'));
    await tester.pumpAndSettle();

    expect(_location(tester), '/button?variant=secondary');
    expect(find.text('Label secondary idle'), findsOneWidget);
  });
}
